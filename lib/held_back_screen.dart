import 'package:material_ui/material_ui.dart';

import 'main.dart' show AppColors;

/// ---------- MODEL ----------
/// Category label shown on the grey chip (e.g. "Group chatter", "Promotion").
/// Kept as a plain String so the backend can send any category.
class HeldBackItem {
  final String initials;
  final String title;
  final String source;
  final String time;
  final String message;
  final String category;
  bool saved;

  HeldBackItem({
    required this.initials,
    required this.title,
    required this.source,
    required this.time,
    required this.message,
    required this.category,
    this.saved = false,
  });
}

/// ---------- SCREEN 2: HELD BACK ----------
class HeldBackScreen extends StatefulWidget {
  final VoidCallback onBack;
  final List<HeldBackItem>? items;

  const HeldBackScreen({super.key, required this.onBack, this.items});

  @override
  State<HeldBackScreen> createState() => _HeldBackScreenState();
}

class _HeldBackScreenState extends State<HeldBackScreen> {
  late final List<HeldBackItem> _items = widget.items ?? _dummyItems();

  // Dummy data – backend dev will replace this.
  static List<HeldBackItem> _dummyItems() => [
        HeldBackItem(
          initials: 'CO',
          title: 'Class of 2027',
          source: 'Group chat',
          time: '9:31 AM',
          message: 'Does anyone have the lab manual PDF?',
          category: 'Group chatter',
        ),
        HeldBackItem(
          initials: 'PC',
          title: 'Pizza Corner',
          source: 'Offers',
          time: '9:05 AM',
          message: 'Flat 30% off on your next order, today only.',
          category: 'Promotion',
        ),
        HeldBackItem(
          initials: 'CG',
          title: 'Cricket Gang',
          source: 'Weekend plans',
          time: '8:40 AM',
          message: 'Match at 5 tomorrow? Vote in the poll.',
          category: 'Casual chat',
        ),
        HeldBackItem(
          initials: 'N',
          title: 'Neha',
          source: 'Direct message',
          time: '8:12 AM',
          message: 'Good morning! Have a great day.',
          category: 'Greeting',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 24, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                color: AppColors.textMuted,
              ),
              const Text(
                'Held back',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
          child: Text(
            '${_items.length} notifications we kept out of your way',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
        ),

        // List (handles any number of items, including none)
        Expanded(
          child: _items.isEmpty
              ? const _EmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    return HeldBackCardTile(
                      item: item,
                      onToggleSave: () =>
                          setState(() => item.saved = !item.saved),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Nothing was held back. You\'re all caught up!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: AppColors.textMuted),
        ),
      ),
    );
  }
}

/// ---------- WIDGETS ----------
class HeldBackCardTile extends StatelessWidget {
  final HeldBackItem item;
  final VoidCallback onToggleSave;

  const HeldBackCardTile({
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
                        CategoryChip(label: item.category),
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
            style: const TextStyle(fontSize: 15, color: AppColors.textDark),
          ),
        ],
      ),
    );
  }
}

/// Neutral grey chip used for held-back categories.
class CategoryChip extends StatelessWidget {
  final String label;
  const CategoryChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDF2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}