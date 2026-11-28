import 'package:flutter/material.dart';

import 'main.dart' show AppColors;

/// ---------- SCREEN 4: SETTINGS ----------
/// Everything is initialised from optional constructor params so the backend
/// can pass real values; defaults match the mockup.
class SettingsScreen extends StatefulWidget {
  final bool sleepEnabled;
  final TimeOfDay sleepFrom;
  final TimeOfDay sleepTo;
  final bool markWhenTagged;
  final List<String>? keywords;
  final List<String>? vipContacts;

  const SettingsScreen({
    super.key,
    this.sleepEnabled = true,
    this.sleepFrom = const TimeOfDay(hour: 22, minute: 30),
    this.sleepTo = const TimeOfDay(hour: 6, minute: 30),
    this.markWhenTagged = true,
    this.keywords,
    this.vipContacts,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _sleepEnabled = widget.sleepEnabled;
  late TimeOfDay _from = widget.sleepFrom;
  late TimeOfDay _to = widget.sleepTo;
  late bool _markWhenTagged = widget.markWhenTagged;

  late final List<String> _keywords = List<String>.of(
    widget.keywords ??
        ['Assignments', 'Projects', 'Notices', 'Exam', 'Deadline'],
  );
  late final List<String> _vips = List<String>.of(
    widget.vipContacts ?? ['Mom', 'Prof. Sharma', 'Kabir'],
  );

  final TextEditingController _keywordCtrl = TextEditingController();

  @override
  void dispose() {
    _keywordCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool isFrom) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isFrom ? _from : _to,
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _from = picked;
        } else {
          _to = picked;
        }
      });
    }
  }

  void _addKeyword() {
    final word = _keywordCtrl.text.trim();
    if (word.isEmpty) return;
    final exists = _keywords.any((k) => k.toLowerCase() == word.toLowerCase());
    if (!exists) setState(() => _keywords.add(word));
    _keywordCtrl.clear();
  }

  Future<void> _addVip() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddVipDialog(),
    );
    final trimmed = name?.trim() ?? '';
    if (trimmed.isNotEmpty && !_vips.contains(trimmed)) {
      setState(() => _vips.add(trimmed));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            'Settings',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
        ),

        // ---- Sleep time ----
        _SectionCard(
          child: Column(
            children: [
              _ToggleRow(
                icon: Icons.nightlight_outlined,
                title: 'Sleep time',
                subtitle: 'Only VIPs and emergencies get through',
                value: _sleepEnabled,
                onChanged: (v) => setState(() => _sleepEnabled = v),
              ),
              const SizedBox(height: 14),
              Opacity(
                opacity: _sleepEnabled ? 1 : 0.45,
                child: Row(
                  children: [
                    Expanded(
                      child: _TimeBox(
                        label: 'From',
                        time: _from.format(context),
                        enabled: _sleepEnabled,
                        onTap: () => _pickTime(true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TimeBox(
                        label: 'To',
                        time: _to.format(context),
                        enabled: _sleepEnabled,
                        onTap: () => _pickTime(false),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- Emergency messages (always on) ----
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3DE),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF5DDB0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE8C0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: Color(0xFFB45309)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        const Text(
                          'Emergency messages',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDE0B0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Always on',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF9A3412),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Messages like "help" or "I am lost" are never held back, even while you sleep.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- When I am tagged ----
        _SectionCard(
          child: _ToggleRow(
            icon: Icons.alternate_email_rounded,
            title: 'When I am tagged',
            subtitle: 'Always mark it important when someone @mentions me in a group',
            value: _markWhenTagged,
            onChanged: (v) => setState(() => _markWhenTagged = v),
          ),
        ),
        const SizedBox(height: 14),

        // ---- Keywords ----
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your keywords',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Messages with these words are marked important',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in _keywords)
                    _KeywordChip(
                      label: k,
                      onRemove: () => setState(() => _keywords.remove(k)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _keywordCtrl,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addKeyword(),
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Add a keyword',
                        hintStyle:
                            const TextStyle(color: AppColors.textLight),
                        filled: true,
                        fillColor: const Color(0xFFEEF1F5),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _addKeyword,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(64, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text(
                      'Add',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- VIP contacts ----
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VIP contacts',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Stay priority at night and most of the day',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _addVip,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.greenSoft,
                      foregroundColor: AppColors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                    ),
                    child: const Text(
                      'Add',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_vips.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No VIP contacts yet.',
                    style: TextStyle(fontSize: 14, color: AppColors.textLight),
                  ),
                )
              else
                for (int i = 0; i < _vips.length; i++) ...[
                  _VipRow(
                    name: _vips[i],
                    onRemove: () => setState(() => _vips.removeAt(i)),
                  ),
                  if (i != _vips.length - 1)
                    const Divider(height: 1, color: AppColors.border),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

/// ---------- WIDGETS ----------
class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.greenSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.green, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.green,
          thumbColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? Colors.white : null,
          ),
        ),
      ],
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String label;
  final String time;
  final bool enabled;
  final VoidCallback onTap;

  const _TimeBox({
    required this.label,
    required this.time,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEF1F5),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                time,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeywordChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _KeywordChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.green,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.close_rounded,
                  size: 16, color: AppColors.green),
            ),
          ),
        ],
      ),
    );
  }
}

class _VipRow extends StatelessWidget {
  final String name;
  final VoidCallback onRemove;

  const _VipRow({required this.name, required this.onRemove});

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.greenSoft,
            child: Text(
              _initials,
              style: const TextStyle(
                color: AppColors.green,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove',
            icon: const Icon(Icons.close_rounded,
                size: 20, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}


/// Dialog owns its TextEditingController so it is disposed only after the
/// dialog is fully gone.
class _AddVipDialog extends StatefulWidget {
  const _AddVipDialog();

  @override
  State<_AddVipDialog> createState() => _AddVipDialogState();
}

class _AddVipDialogState extends State<_AddVipDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add VIP contact'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'Name'),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _ctrl.text),
          child: const Text('Add'),
        ),
      ],
    );
  }
}