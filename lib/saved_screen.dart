import 'package:material_ui/material_ui.dart';

import 'main.dart' show AppColors;

/// ---------- MODEL ----------
/// [label] is the green chip text (e.g. "Notice", "Event"); any String works.
class SavedItem {
  final String initials;
  final String title;
  final String source;
  final String time; // e.g. "Yesterday", "Mon", "12 Nov"
  final String message;
  final String label;

  const SavedItem({
    required this.initials,
    required this.title,
    required this.source,
    required this.time,
    required this.message,
    required this.label,
  });
}

/// ---------- SCREEN 3: SAVED ----------
class SavedScreen extends StatefulWidget {
  final List<SavedItem>? items;

  const SavedScreen({super.key, this.items});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late final List<SavedItem> _items =
      List<SavedItem>.of(widget.items ?? _dummyItems());

  // Dummy data – backend dev will replace this.
  static List<SavedItem> _dummyItems() => const [
        SavedItem(
          initials: 'PS',
          title: 'Prof. Sharma',
          source: 'CSE Sem 5 Notices',
          time: 'Yesterday',
          message: 'Assignment 3 submission opens on Monday at 9 AM.',
          label: 'Notice',
        ),
        SavedItem(
          initials: 'HC',
          title: 'Hackathon Core Team',
          source: 'Hackathon 2026',
          time: 'Yesterday',
          message: 'Demo day schedule: teams present from 11 AM in Hall B.',
          label: 'Event',
        ),
      ];

  void _unsave(SavedItem item) {
    setState(() => _items.remove(item));
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 28, 24, 0),
          child: Text(
            'Saved',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
          child: Text(
            count == 1
                ? '1 notification you kept'
                : '$count notifications you kept',
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: _items.isEmpty
              ? const _EmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    return SavedCard(
                      key: ObjectKey(item),
                      item: item,
                      onUnsave: () => _unsave(item),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border_rounded,
                size: 48, color: AppColors.textLight),
            SizedBox(height: 12),
            Text(
              'Nothing saved yet.\nTap the bookmark on a notification to keep it here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------- WIDGETS ----------
class SavedCard extends StatelessWidget {
  final SavedItem item;
  final VoidCallback onUnsave;

  const SavedCard({super.key, required this.item, required this.onUnsave});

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
                        SavedLabelChip(label: item.label),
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
              // Filled green bookmark; tapping it removes the item.
              IconButton(
                onPressed: onUnsave,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Remove from saved',
                icon: const Icon(
                  Icons.bookmark_rounded,
                  size: 28,
                  color: AppColors.green,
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

/// Soft green chip used on saved notifications.
class SavedLabelChip extends StatelessWidget {
  final String label;
  const SavedLabelChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.green,
        ),
      ),
    );
  }
}