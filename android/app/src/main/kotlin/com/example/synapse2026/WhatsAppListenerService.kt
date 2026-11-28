package com.example.synapse2026

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import androidx.core.app.NotificationCompat

private val WA_PACKAGES = setOf("com.whatsapp", "com.whatsapp.w4b")

// Only used when a notification has no MessagingStyle (fallback parsing)
private val AUTOMATED_TEXT = listOf(
    Regex("checking for new messages", RegexOption.IGNORE_CASE),
    Regex("whatsapp web", RegexOption.IGNORE_CASE),
    Regex("backup (in progress|complete)", RegexOption.IGNORE_CASE),
    Regex("^\\d+ new messages?$", RegexOption.IGNORE_CASE),
)

private data class Msg(val sender: String, val text: String, val ts: Long)
private data class Incoming(val conversation: String, val isGroup: Boolean, val messages: List<Msg>)

class WhatsAppListenerService : NotificationListenerService() {

    override fun onCreate() {
        super.onCreate()
        Notifier.ensureChannel(this)
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        if (sbn.packageName !in WA_PACKAGES) return

        val n = sbn.notification
        val title = n.extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()

        // 1) Automated / system notifications -> IGNORE (WhatsApp shows them as is)
        if (isAutomated(n, title)) return

        val incoming = parse(sbn) ?: return
        val db = MessageDb.get(this)

        // Remember every group we see so the Flutter UI can list them
        if (incoming.isGroup) db.noteGroup(incoming.conversation)

        // 2) Out of scope -> IGNORE
        val rules = Rules.load(this)
        if (!rules.enabled) return
        val inScope = if (incoming.isGroup) {
            incoming.conversation.norm() in rules.filteredGroups
        } else {
            rules.filterDirectChats
        }
        if (!inScope) return

        // 3) In scope -> store each new message, redirect the important ones
        val openChat = n.contentIntent
        var anyNew = false
        for (m in incoming.messages) {
            val d = FilterEngine.decide(rules, m.sender, m.text)
            val isNew = db.insertMessage(
                incoming.conversation, incoming.isGroup, m.sender, m.text, m.ts, d
            )
            if (isNew) {
                anyNew = true
                if (d.action == Action.REDIRECT) {
                    Notifier.redirect(
                        this, incoming.conversation, incoming.isGroup,
                        m.sender, m.text, d.reason, openChat
                    )
                }
            }
        }
        if (anyNew) db.prune()

        // 4) Remove WhatsApp's own notification (both SUPPRESS and REDIRECT)
        cancelNotification(sbn.key)
    }

    private fun isAutomated(n: Notification, title: String?): Boolean {
        if ((n.flags and Notification.FLAG_GROUP_SUMMARY) != 0) return true
        if ((n.flags and (Notification.FLAG_ONGOING_EVENT or Notification.FLAG_FOREGROUND_SERVICE)) != 0) return true
        if (n.category != null && n.category != Notification.CATEGORY_MESSAGE) return true  // calls, status, etc.
        if (title.equals("WhatsApp", ignoreCase = true)) return true
        return false
    }

    private fun parse(sbn: StatusBarNotification): Incoming? {
        val n = sbn.notification
        val extras = n.extras
        val rawTitle = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim()
        val style = NotificationCompat.MessagingStyle.extractMessagingStyleFromNotification(n)

        // Preferred: structured messages (sender + text + timestamp for each)
        if (style != null && style.messages.isNotEmpty()) {
            val isGroup = style.isGroupConversation
            val conversation = (style.conversationTitle?.toString() ?: rawTitle)?.stripCount()
                ?: return null
            val msgs = style.messages.mapNotNull { m ->
                val text = m.text?.toString()?.trim().orEmpty()
                val sender = m.person?.name?.toString() ?: if (!isGroup) conversation else null
                if (text.isEmpty() || sender == null) null else Msg(sender, text, m.timestamp)
            }
            return if (msgs.isEmpty()) null else Incoming(conversation, isGroup, msgs)
        }

        // Fallback: plain title/text
        val body = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim() ?: return null
        val title = rawTitle?.stripCount() ?: return null
        if (AUTOMATED_TEXT.any { it.containsMatchIn(body) }) return null
        val isGroup = extras.getBoolean(Notification.EXTRA_IS_GROUP_CONVERSATION, false)
        val (sender, text) =
            if (isGroup && ": " in body) body.substringBefore(": ") to body.substringAfter(": ")
            else title to body
        return Incoming(title, isGroup, listOf(Msg(sender, text, sbn.postTime)))
    }

    // "Family group (3 messages)" -> "Family group"
    private fun String.stripCount() = replace(Regex("\\s*\\(\\d+ messages?\\)$"), "").trim()
}
