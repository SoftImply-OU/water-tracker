import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/water_provider.dart';
import '../widgets/circular_progress.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WaterProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Tracker'),
        centerTitle: true,
      ),
      body: Consumer<WaterProvider>(
        builder: (context, provider, _) {
          if (!provider.initialized) {
            return const Center(child: CircularProgressIndicator());
          }
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  _buildProgressSection(provider),
                  const SizedBox(height: 32),
                  _buildCupGrid(context, provider),
                  const SizedBox(height: 24),
                  _buildHistorySection(context, provider),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressSection(WaterProvider provider) {
    return Center(
      child: CircularProgressWidget(
        totalMl: provider.todayTotal,
        goalMl: provider.dailyGoalMl,
      ),
    );
  }

  Widget _buildCupGrid(BuildContext context, WaterProvider provider) {
    if (provider.cups.isEmpty) {
      return const Center(
        child: Text('No cups configured', style: TextStyle(color: Colors.white54)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add Water',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: provider.cups.length,
          itemBuilder: (context, index) {
            final cup = provider.cups[index];
            return _CupCard(
              cup: cup,
              onTap: () async {
                HapticFeedback.lightImpact();
                await context.read<WaterProvider>().addEntry(cup);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildHistorySection(BuildContext context, WaterProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Today',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF00BCD4).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${provider.todayEntries.length}',
                style: const TextStyle(
                  color: Color(0xFF00BCD4),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (provider.todayEntries.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No entries yet — tap a cup to start!',
                style: TextStyle(color: Colors.white38),
              ),
            ),
          )
        else
          ...provider.todayEntries.reversed.map(
            (entry) => _EntryTile(
              entry: entry,
              cup: provider.cups.firstWhere(
                (c) => c.id == entry.cupId,
                orElse: () => Cup(
                  id: entry.cupId,
                  name: 'Unknown',
                  volumeMl: entry.volumeMl,
                  icon: '💧',
                ),
              ),
              onDelete: () =>
                  context.read<WaterProvider>().deleteEntry(entry.id),
            ),
          ),
      ],
    );
  }
}

class _CupCard extends StatelessWidget {
  const _CupCard({required this.cup, required this.onTap});

  final Cup cup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(cup.icon, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 6),
              Text(
                cup.name,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${cup.volumeMl} ml',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF00BCD4),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.cup,
    required this.onDelete,
  });

  final WaterEntry entry;
  final Cup cup;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final time =
        '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}';
    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: Text(cup.icon, style: const TextStyle(fontSize: 22)),
          title: Text(
            '${entry.volumeMl} ml',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(cup.name,
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
          trailing: Text(
            time,
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
