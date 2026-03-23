import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/water_provider.dart';
import '../theme/theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Consumer2<WaterProvider, ThemeModeNotifier>(
        builder: (context, waterProvider, themeNotifier, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionHeader('Daily Goal'),
              _GoalSlider(provider: waterProvider),
              const SizedBox(height: 24),
              _SectionHeader('Theme'),
              _ThemeToggle(notifier: themeNotifier),
              const SizedBox(height: 24),
              _SectionHeader('Cups'),
              _CupList(provider: waterProvider),
              const SizedBox(height: 16),
              _AddCupButton(provider: waterProvider),
              const SizedBox(height: 24),
              _SectionHeader('Data'),
              _ResetTodayButton(provider: waterProvider),
              const SizedBox(height: 24),
              _SectionHeader('About'),
              const _AboutTile(),
            ],
          );
        },
      ),
    );
  }
}

// ─── Goal slider ─────────────────────────────────────────────────────────────

class _GoalSlider extends StatefulWidget {
  const _GoalSlider({required this.provider});
  final WaterProvider provider;

  @override
  State<_GoalSlider> createState() => _GoalSliderState();
}

class _GoalSliderState extends State<_GoalSlider> {
  late double _current;

  @override
  void initState() {
    super.initState();
    _current = widget.provider.dailyGoalMl.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daily goal', style: TextStyle(color: Colors.white70)),
                Text(
                  '${_current.toInt()} ml',
                  style: const TextStyle(
                    color: Color(0xFF00BCD4),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Slider(
              value: _current,
              min: 500,
              max: 5000,
              divisions: 90,
              onChanged: (v) => setState(() => _current = v),
              onChangeEnd: (v) => widget.provider.updateGoal(v.toInt()),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('500 ml', style: TextStyle(color: Colors.white38, fontSize: 11)),
                Text('5000 ml', style: TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Theme toggle ────────────────────────────────────────────────────────────

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({required this.notifier});
  final ThemeModeNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('OLED Black', style: TextStyle(color: Colors.white)),
                Text(
                  notifier.isBlack ? 'Pure black (OLED-optimized)' : 'Dark grey',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
            Switch(
              value: notifier.isBlack,
              activeColor: const Color(0xFF00BCD4),
              onChanged: (_) => notifier.toggleTheme(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Cup list ────────────────────────────────────────────────────────────────

class _CupList extends StatelessWidget {
  const _CupList({required this.provider});
  final WaterProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.cups.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No cups', style: TextStyle(color: Colors.white54)),
        ),
      );
    }
    return Column(
      children: provider.cups
          .map((cup) => _CupTile(cup: cup, provider: provider))
          .toList(),
    );
  }
}

class _CupTile extends StatelessWidget {
  const _CupTile({required this.cup, required this.provider});
  final Cup cup;
  final WaterProvider provider;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Text(cup.icon, style: const TextStyle(fontSize: 22)),
        title: Text(cup.name),
        subtitle: Text('${cup.volumeMl} ml',
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.white38),
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete cup?'),
                content: Text('Remove "${cup.name}"?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Delete',
                        style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
            if (confirmed == true) {
              await provider.repository.deleteCup(cup.id);
              await provider.loadData();
            }
          },
        ),
      ),
    );
  }
}

// ─── Add cup ─────────────────────────────────────────────────────────────────

class _AddCupButton extends StatelessWidget {
  const _AddCupButton({required this.provider});
  final WaterProvider provider;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.add, color: Color(0xFF00BCD4)),
      label: const Text('Add custom cup',
          style: TextStyle(color: Color(0xFF00BCD4))),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFF00BCD4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      onPressed: () => _showAddCupDialog(context),
    );
  }

  void _showAddCupDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final volCtrl = TextEditingController();
    String selectedIcon = '💧';
    const icons = ['💧', '🥛', '🥤', '🍶', '🍼', '⚗️', '🫙', '🧃'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Cup'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: volCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Volume (ml)'),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: icons.map((icon) {
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedIcon = icon),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: icon == selectedIcon
                                ? const Color(0xFF00BCD4)
                                : Colors.transparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(icon,
                            style: const TextStyle(fontSize: 24)),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final vol = int.tryParse(volCtrl.text.trim());
                if (name.isEmpty || vol == null || vol <= 0) return;
                await provider.repository.addCup(
                  name: name,
                  volumeMl: vol,
                  icon: selectedIcon,
                );
                await provider.loadData();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reset today ─────────────────────────────────────────────────────────────

class _ResetTodayButton extends StatelessWidget {
  const _ResetTodayButton({required this.provider});
  final WaterProvider provider;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.refresh, color: Colors.red),
        title: const Text('Reset today',
            style: TextStyle(color: Colors.red)),
        subtitle: const Text("Delete all of today's entries",
            style: TextStyle(color: Colors.white38, fontSize: 12)),
        onTap: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Reset today?'),
              content:
                  const Text("This will delete all of today's water entries."),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Reset',
                      style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
          if (confirmed == true) {
            for (final entry in provider.todayEntries) {
              await provider.repository.deleteWaterEntry(entry.id);
            }
            await provider.loadData();
          }
        },
      ),
    );
  }
}

// ─── About ───────────────────────────────────────────────────────────────────

class _AboutTile extends StatelessWidget {
  const _AboutTile();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Water Tracker',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            SizedBox(height: 4),
            Text('v1.0.0',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            SizedBox(height: 4),
            Text('Daily hydration tracking — offline-first.',
                style: TextStyle(color: Colors.white38, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// ─── Section header ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
