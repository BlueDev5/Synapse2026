package com.example.synapse2026

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

/** Local storage for filtered messages and for the groups we have seen. */
class MessageDb private constructor(ctx: Context) :
    SQLiteOpenHelper(ctx.applicationContext, "wafilter.db", null, 1) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE messages (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                "conversation TEXT NOT NULL, sender TEXT NOT NULL, text TEXT NOT NULL, " +
                "ts INTEGER NOT NULL, is_group INTEGER NOT NULL, " +
                "action TEXT NOT NULL, reason TEXT NOT NULL, " +
                "UNIQUE(conversation, sender, text, ts))"
        )
        db.execSQL("CREATE TABLE groups (name TEXT PRIMARY KEY, last_seen INTEGER NOT NULL)")
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {}

    /** Returns true if the message is new (WhatsApp re-posts old messages in the same notification). */
    fun insertMessage(
        conversation: String, isGroup: Boolean, sender: String,
        text: String, ts: Long, d: Decision,
    ): Boolean {
        val v = ContentValues().apply {
            put("conversation", conversation)
            put("sender", sender)
            put("text", text)
            put("ts", ts)
            put("is_group", if (isGroup) 1 else 0)
            put("action", d.action.name)
            put("reason", d.reason)
        }
        return writableDatabase.insertWithOnConflict(
            "messages", null, v, SQLiteDatabase.CONFLICT_IGNORE
        ) != -1L
    }

    fun noteGroup(name: String) {
        val v = ContentValues().apply {
            put("name", name)
            put("last_seen", System.currentTimeMillis())
        }
        writableDatabase.insertWithOnConflict("groups", null, v, SQLiteDatabase.CONFLICT_REPLACE)
    }

    fun recentMessages(limit: Int): List<Map<String, Any?>> {
        val out = ArrayList<Map<String, Any?>>()
        readableDatabase.rawQuery(
            "SELECT id, conversation, sender, text, ts, is_group, action, reason " +
                "FROM messages ORDER BY ts DESC LIMIT ?",
            arrayOf(limit.toString())
        ).use { c ->
            while (c.moveToNext()) {
                out.add(
                    mapOf(
                        "id" to c.getLong(0),
                        "conversation" to c.getString(1),
                        "sender" to c.getString(2),
                        "text" to c.getString(3),
                        "ts" to c.getLong(4),
                        "isGroup" to (c.getInt(5) == 1),
                        "action" to c.getString(6),
                        "reason" to c.getString(7),
                    )
                )
            }
        }
        return out
    }

    fun groups(): List<String> {
        val out = ArrayList<String>()
        readableDatabase.rawQuery("SELECT name FROM groups ORDER BY name COLLATE NOCASE", null)
            .use { c -> while (c.moveToNext()) out.add(c.getString(0)) }
        return out
    }

    fun clearMessages() {
        writableDatabase.delete("messages", null, null)
    }

    fun prune(keep: Int = 2000) {
        writableDatabase.execSQL(
            "DELETE FROM messages WHERE id NOT IN " +
                "(SELECT id FROM messages ORDER BY ts DESC LIMIT $keep)"
        )
    }

    companion object {
        @Volatile private var instance: MessageDb? = null
        fun get(ctx: Context): MessageDb = instance ?: synchronized(this) {
            instance ?: MessageDb(ctx).also { instance = it }
        }
    }
}
