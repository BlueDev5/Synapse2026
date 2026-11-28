import 'package:flutter/foundation.dart';
import 'models.dart';
import 'native_bridge.dart';
import 'rules_store.dart';

class AppState extends ChangeNotifier {
  Rules rules = Rules();
  List<StoredMessage> messages = [];
  List<String> seenGroups = [];
  bool listenerEnabled = false;

  Future<void> init() async {
    rules = await RulesStore.load();
    notifyListeners();
    await NativeBridge.requestPostNotifications();
    await refresh();
  }

  Future<void> refresh() async {
    listenerEnabled = await NativeBridge.isListenerEnabled();
    messages = await NativeBridge.getMessages();
    seenGroups = await NativeBridge.getGroups();
    notifyListeners();
  }

  /// Apply a change to the rules, persist it, and rebuild the UI.
  Future<void> updateRules(void Function(Rules r) change) async {
    change(rules);
    notifyListeners();
    await RulesStore.save(rules);
  }

  Future<void> clearMessages() async {
    await NativeBridge.clearMessages();
    await refresh();
  }
}
