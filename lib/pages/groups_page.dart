import 'package:material_ui/material_ui.dart';
import '../app_state.dart';

class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key, required this.state});
  final AppState state;

  bool _isOn(List<String> list, String name) =>
      list.any((g) => g.toLowerCase() == name.toLowerCase());

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final selected = state.rules.filteredGroups;
        final names = {...state.seenGroups, ...selected}.toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

        if (names.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Groups appear here after they send a message while notification '
                'access is on.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text('Turn on the groups you want filtered. Other groups notify normally.'),
            ),
            for (final name in names)
              SwitchListTile(
                title: Text(name),
                value: _isOn(selected, name),
                onChanged: (on) => state.updateRules((r) {
                  r.filteredGroups.removeWhere((g) => g.toLowerCase() == name.toLowerCase());
                  if (on) r.filteredGroups.add(name);
                }),
              ),
          ],
        );
      },
    );
  }
}
