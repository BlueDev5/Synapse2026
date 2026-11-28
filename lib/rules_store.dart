import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

/// Rules are saved as ONE JSON string. The Kotlin listener reads the same
/// value from the "FlutterSharedPreferences" file under key "flutter.rules_json".
///
/// Use the classic SharedPreferences class (not SharedPreferencesAsync),
/// because that is the one that writes to that file with the "flutter." prefix.
class RulesStore {
  static const _key = 'rules_json';

  static Future<Rules> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return Rules();
    try {
      return Rules.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Rules();
    }
  }

  static Future<void> save(Rules rules) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(rules.toJson()));
  }
}
