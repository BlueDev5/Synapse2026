package com.example.synapse2026

import android.content.Context
import org.json.JSONObject

fun String.norm() = trim().lowercase()

/** Rules written by the Flutter UI (shared_preferences) and read here. */
data class Rules(
    val enabled: Boolean = true,
    val filterDirectChats: Boolean = false,
    val notifyOnTag: Boolean = true,
    val filteredGroups: Set<String> = emptySet(),   // normalized (trimmed, lowercase)
    val myNames: List<String> = emptyList(),
    val vipNames: List<String> = emptyList(),
    val keywords: List<String> = emptyList(),
) {
    companion object {
        // Flutter's (classic) SharedPreferences API stores everything in this file,
        // and prefixes every key with "flutter.".
        private const val PREFS_FILE = "FlutterSharedPreferences"
        private const val KEY = "flutter.rules_json"

        fun load(ctx: Context): Rules {
            val raw = ctx.getSharedPreferences(PREFS_FILE, Context.MODE_PRIVATE)
                .getString(KEY, null) ?: return Rules()
            return try {
                val o = JSONObject(raw)
                Rules(
                    enabled = o.optBoolean("enabled", true),
                    filterDirectChats = o.optBoolean("filterDirectChats", false),
                    notifyOnTag = o.optBoolean("notifyOnTag", true),
                    filteredGroups = o.strings("filteredGroups").map { it.norm() }.toSet(),
                    myNames = o.strings("myNames"),
                    vipNames = o.strings("vipNames"),
                    keywords = o.strings("keywords"),
                )
            } catch (e: Exception) {
                Rules()
            }
        }

        private fun JSONObject.strings(key: String): List<String> {
            val a = optJSONArray(key) ?: return emptyList()
            return (0 until a.length()).map { a.optString(it).trim() }.filter { it.isNotEmpty() }
        }
    }
}
