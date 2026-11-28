import 'package:material_ui/material_ui.dart';
import '../app_state.dart';

class RulesPage extends StatelessWidget {
  const RulesPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final r = state.rules;
        return ListView(
          children: [
            SwitchListTile(
              title: const Text('Filtering enabled'),
              subtitle: const Text('Master switch. When off, WhatsApp behaves normally.'),
              value: r.enabled,
              onChanged: (v) => state.updateRules((x) => x.enabled = v),
            ),
            SwitchListTile(
              title: const Text('Also filter direct chats'),
              subtitle: const Text('Groups are chosen on the Groups tab.'),
              value: r.filterDirectChats,
              onChanged: (v) => state.updateRules((x) => x.filterDirectChats = v),
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Alert me when I am tagged'),
              value: r.notifyOnTag,
              onChanged: (v) => state.updateRules((x) => x.notifyOnTag = v),
            ),
            ChipEditor(
              title: 'My names (for tags)',
              hint: 'Name as it appears in @mentions',
              helper: 'Add every name or number people may tag you with.',
              items: r.myNames,
              onChanged: (l) => state.updateRules((x) => x.myNames = l),
            ),
            const Divider(),
            ChipEditor(
              title: 'VIP names',
              hint: 'Contact name',
              helper: 'Messages from these people are always redirected.',
              items: r.vipNames,
              onChanged: (l) => state.updateRules((x) => x.vipNames = l),
            ),
            const Divider(),
            ChipEditor(
              title: 'Keywords',
              hint: 'Word or phrase',
              helper: 'Messages containing these are redirected.',
              items: r.keywords,
              onChanged: (l) => state.updateRules((x) => x.keywords = l),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class ChipEditor extends StatefulWidget {
  const ChipEditor({
    super.key,
    required this.title,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.helper,
  });

  final String title;
  final String hint;
  final String? helper;
  final List<String> items;
  final ValueChanged<List<String>> onChanged;

  @override
  State<ChipEditor> createState() => _ChipEditorState();
}

class _ChipEditorState extends State<ChipEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final v = _controller.text.trim();
    _controller.clear();
    if (v.isEmpty) return;
    if (widget.items.any((e) => e.toLowerCase() == v.toLowerCase())) return;
    widget.onChanged([...widget.items, v]);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.title, style: t.titleMedium),
          if (widget.helper != null) Text(widget.helper!, style: t.bodySmall),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              IconButton(onPressed: _add, icon: const Icon(Icons.add)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: widget.items
                .map((e) => InputChip(
                      label: Text(e),
                      onDeleted: () => widget.onChanged(
                          widget.items.where((x) => x != e).toList()),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
