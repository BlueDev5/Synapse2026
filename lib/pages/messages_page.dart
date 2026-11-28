import 'package:material_ui/material_ui.dart';
import '../app_state.dart';
import '../models.dart';
import '../native_bridge.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key, required this.state});
  final AppState state;
  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  String _filter = 'all'; // all | important | suppressed

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final s = widget.state;
        final shown = s.messages.where((m) {
          if (_filter == 'important') return m.isImportant;
          if (_filter == 'suppressed') return !m.isImportant;
          return true;
        }).toList();

        return Column(
          children: [
            if (!s.listenerEnabled)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  leading: const Icon(Icons.warning_amber_rounded),
                  title: const Text('Notification access is off'),
                  subtitle: const Text('Required to read and filter WhatsApp notifications.'),
                  trailing: FilledButton(
                    onPressed: NativeBridge.openListenerSettings,
                    child: const Text('Grant'),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'all', label: Text('All')),
                  ButtonSegment(value: 'important', label: Text('Important')),
                  ButtonSegment(value: 'suppressed', label: Text('Suppressed')),
                ],
                selected: {_filter},
                onSelectionChanged: (v) => setState(() => _filter = v.first),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: s.refresh,
                child: shown.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No messages yet')),
                      ])
                    : ListView.separated(
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) => _MessageTile(m: shown[i]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({required this.m});
  final StoredMessage m;

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.labelSmall;
    return ListTile(
      isThreeLine: true,
      leading: CircleAvatar(
        child: Icon(m.isImportant ? Icons.star : Icons.notifications_off_outlined),
      ),
      title: Text(m.isGroup ? '${m.sender} · ${m.conversation}' : m.conversation),
      subtitle: Text(m.text, maxLines: 3, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(formatTime(m.time), style: label),
          if (m.isImportant) Text(m.reason, style: label),
        ],
      ),
    );
  }
}
