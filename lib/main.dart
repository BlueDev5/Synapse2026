import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'app_state.dart';
import 'pages/groups_page.dart';
import 'pages/messages_page.dart';
import 'pages/rules_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WaFilterApp());
}

class WaFilterApp extends StatelessWidget {
  const WaFilterApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'WA Filter',
        theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
        home: const HomeShell(),
      );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  final state = AppState();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    state.init();
    // Pick up messages stored by the Kotlin service while the app is open
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => state.refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) state.refresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      MessagesPage(state: state),
      RulesPage(state: state),
      GroupsPage(state: state),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('WA Filter'),
        actions: [
          if (_index == 0)
            IconButton(
              tooltip: 'Clear stored messages',
              icon: const Icon(Icons.delete_outline),
              onPressed: state.clearMessages,
            ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox_outlined), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Rules'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Groups'),
        ],
      ),
    );
  }
}
