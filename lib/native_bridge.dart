import 'package:flutter/services.dart';
import 'models.dart';

/// Talks to MainActivity.kt
class NativeBridge {
  static const _ch = MethodChannel('wafilter/native');

  static Future<bool> isListenerEnabled() async =>
      await _ch.invokeMethod<bool>('isListenerEnabled') ?? false;

  static Future<void> openListenerSettings() =>
      _ch.invokeMethod('openListenerSettings');

  static Future<void> requestPostNotifications() =>
      _ch.invokeMethod('requestPostNotifications');

  static Future<List<StoredMessage>> getMessages({int limit = 500}) async {
    final raw = await _ch.invokeListMethod<Map<dynamic, dynamic>>(
            'getMessages', {'limit': limit}) ??
        [];
    return raw.map(StoredMessage.fromMap).toList();
  }

  static Future<List<String>> getGroups() async =>
      await _ch.invokeListMethod<String>('getGroups') ?? [];

  static Future<void> clearMessages() => _ch.invokeMethod('clearMessages');
}
