import 'package:flutter/material.dart';
 
import 'held_back_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';
 
void main() => runApp(const NotifApp());
 
/// ---------- THEME ----------
class AppColors {
  static const bg = Color(0xFFF5F7F9);
  static const card = Colors.white;
  static const border = Color(0xFFE3E7EB);
  static const green = Color(0xFF0B7A55);
  static const greenSoft = Color(0xFFE3F4EC);
  static const textDark = Color(0xFF111827);
  static const textMuted = Color(0xFF4B5563);
  static const textLight = Color(0xFF6B7280);
  static const icon = Color(0xFF4B5563);
}
 
class NotifApp extends StatelessWidget {
  const NotifApp({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notification Manager',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
        fontFamily: 'Inter', // optional; falls back to default if not added
      ),
      home: const MainShell(),
    );
  }
}
 
/// ---------- MODEL ----------
enum NotifTag { notice, deadline, vip }
 
class NotificationItem {
  final String initials;
  final String title;
  final String source;
  final String time;
  final String message;
  final NotifTag tag;
  bool saved;
 
  NotificationItem({
    required this.initials,
    required this.title,
    required this.source,
    required this.time,
    required this.message,
    required this.tag,
    this.saved = false,
  });
}
 
/// ---------- SHELL (bottom nav shared by all screens) ----------
class MainShell extends StatefulWidget {
  const MainShell({super.key});
 
  @override
  State<MainShell> createState() => _MainShellState();
}
 
class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _showHeldBack = false; // sub-screen of the Home tab
 
  @override
  Widget build(BuildContext context) {
    // Replace the placeholders as the other screens get built.
    final screens = <Widget>[
      _showHeldBack
          ? HeldBackScreen(
              onBack: () => setState(() => _showHeldBack = false),
            )
          : HomeScreen(
              onOpenHeldBack: () => setState(() => _showHeldBack = true),
            ),
      const SavedScreen(),
      const SettingsScreen(),
    ];
 
    return PopScope(
      // Android back button closes Held back first instead of exiting the app.
      canPop: !(_index == 0 && _showHeldBack),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _showHeldBack = false);
      },
      child: _buildScaffold(screens),
    );
  }
 
  Widget _buildScaffold(List<Widget> screens) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: screens)),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() {
            _index = i;
            if (i == 0) _showHeldBack = false;
          }),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.greenSoft,
          height: 68,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.green),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded),
              selectedIcon:
                  Icon(Icons.bookmark_rounded, color: AppColors.green),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings, color: AppColors.green),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
 
/// ---------- SCREEN 1: HOME ----------
class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenHeldBack;
  const HomeScreen({super.key, required this.onOpenHeldBack});
 
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
 
class _HomeScreenState extends State<HomeScreen> {
  final String userName = 'Riya';
  final int heldBackCount = 44;
 
  // Dummy data – backend dev will replace this.
  final List<NotificationItem> _items = [
    NotificationItem(
      initials: 'PS',
      title: 'Prof. Sharma',
      source: 'CSE Sem 5 Notices',
      time: '9:42 AM',
      message: 'Internal exam moved to 10 AM, Room 204.',
      tag: NotifTag.notice,
    ),
    NotificationItem(
      initials: 'HC',
      title: 'Hackathon Core Team',
      source: 'Hackathon 2026',
      time: '9:15 AM',
      message: 'Final submission due 6 PM today.',
      tag: NotifTag.deadline,
    ),
    NotificationItem(
      initials: 'M',
      title: 'Mom',
      source: 'Direct message',
      time: '8:50 AM',
      message: 'Call me, it is about the train tickets.',
      tag: NotifTag.vip,
    ),
  ];
 
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      children: [
        Text(
          'Hi, $userName',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Needs your attention',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        Text(
          '${_items.length}',
          style: const TextStyle(
            fontSize: 84,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: AppColors.green,
          ),
        ),
        const Text(
          'important notifications',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Important',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.greenSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_items.length} new',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final item in _items) ...[
          NotificationCard(
            item: item,
            onToggleSave: () => setState(() => item.saved = !item.saved),
          ),
          const SizedBox(height: 14),
        ],
        HeldBackCard(
          count: heldBackCount,
          onTap: widget.onOpenHeldBack,
        ),
      ],
    );
  }
}
 
/// ---------- WIDGETS ----------
class NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onToggleSave;
 
  const NotificationCard({
    super.key,
    required this.item,
    required this.onToggleSave,
  });
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.greenSoft,
                child: Text(
                  item.initials,
                  style: const TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        TagChip(tag: item.tag),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.source} · ${item.time}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleSave,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  item.saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 28,
                  color: item.saved ? AppColors.green : AppColors.icon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.message,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
 
class TagChip extends StatelessWidget {
  final NotifTag tag;
  const TagChip({super.key, required this.tag});
 
  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color bg;
    late final Color fg;
 
    switch (tag) {
      case NotifTag.notice:
        label = 'Notice';
        bg = const Color(0xFFFDE6D3);
        fg = const Color(0xFF9A3412);
        break;
      case NotifTag.deadline:
        label = 'Deadline';
        bg = const Color(0xFFFDE0CC);
        fg = const Color(0xFFB91C1C);
        break;
      case NotifTag.vip:
        label = 'VIP';
        bg = const Color(0xFFFDE9D0);
        fg = const Color(0xFFB45309);
        break;
    }
 
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
 
class HeldBackCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
 
  const HeldBackCard({super.key, required this.count, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEF1F5),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.filter_list_rounded,
                    color: AppColors.textDark),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count notifications were held back',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Tap to review everything we hid',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textDark),
            ],
          ),
        ),
      ),
    );
  }
}
 