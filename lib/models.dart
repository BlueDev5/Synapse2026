class Rules {
  Rules({
    this.enabled = true,
    this.filterDirectChats = false,
    this.notifyOnTag = true,
    List<String>? filteredGroups,
    List<String>? myNames,
    List<String>? vipNames,
    List<String>? keywords,
  })  : filteredGroups = filteredGroups ?? [],
        myNames = myNames ?? [],
        vipNames = vipNames ?? [],
        keywords = keywords ?? [];

  bool enabled;
  bool filterDirectChats;
  bool notifyOnTag;
  List<String> filteredGroups; // only these groups are filtered
  List<String> myNames; // how you appear in @mentions
  List<String> vipNames; // always redirected
  List<String> keywords; // redirected when found in the message

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'filterDirectChats': filterDirectChats,
        'notifyOnTag': notifyOnTag,
        'filteredGroups': filteredGroups,
        'myNames': myNames,
        'vipNames': vipNames,
        'keywords': keywords,
      };

  factory Rules.fromJson(Map<String, dynamic> j) => Rules(
        enabled: j['enabled'] ?? true,
        filterDirectChats: j['filterDirectChats'] ?? false,
        notifyOnTag: j['notifyOnTag'] ?? true,
        filteredGroups: List<String>.from(j['filteredGroups'] ?? const []),
        myNames: List<String>.from(j['myNames'] ?? const []),
        vipNames: List<String>.from(j['vipNames'] ?? const []),
        keywords: List<String>.from(j['keywords'] ?? const []),
      );
}

class StoredMessage {
  StoredMessage({
    required this.id,
    required this.conversation,
    required this.sender,
    required this.text,
    required this.ts,
    required this.isGroup,
    required this.action,
    required this.reason,
  });

  final int id;
  final String conversation;
  final String sender;
  final String text;
  final int ts;
  final bool isGroup;
  final String action; // SUPPRESS or REDIRECT
  final String reason;

  bool get isImportant => action == 'REDIRECT';
  DateTime get time => DateTime.fromMillisecondsSinceEpoch(ts);

  factory StoredMessage.fromMap(Map<dynamic, dynamic> m) => StoredMessage(
        id: (m['id'] as num).toInt(),
        conversation: m['conversation'] as String,
        sender: m['sender'] as String,
        text: m['text'] as String,
        ts: (m['ts'] as num).toInt(),
        isGroup: m['isGroup'] as bool,
        action: m['action'] as String,
        reason: m['reason'] as String,
      );
}

String formatTime(DateTime t) {
  final now = DateTime.now();
  final hh = t.hour.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  final sameDay = t.year == now.year && t.month == now.month && t.day == now.day;
  return sameDay ? '$hh:$mm' : '${t.day}/${t.month} $hh:$mm';
}
