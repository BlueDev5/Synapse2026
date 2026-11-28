package com.example.synapse2026

enum class Action { SUPPRESS, REDIRECT }

data class Decision(val action: Action, val reason: String)

/** Pure logic: decides what to do with a message that is already in scope. */
object FilterEngine {
    fun decide(rules: Rules, sender: String, text: String): Decision {
        // WhatsApp may render mentions as "@Name" or "@~Name"
        val t = text.lowercase().replace("@~", "@")
        val s = sender.lowercase()

        if (rules.notifyOnTag && rules.myNames.any { t.contains("@" + it.lowercase()) }) {
            return Decision(Action.REDIRECT, "Tagged")
        }
        rules.vipNames.firstOrNull { s.contains(it.lowercase()) }?.let {
            return Decision(Action.REDIRECT, "VIP: $it")
        }
        rules.keywords.firstOrNull { t.contains(it.lowercase()) }?.let {
            return Decision(Action.REDIRECT, "Keyword: $it")
        }
        return Decision(Action.SUPPRESS, "Filtered")
    }
}
