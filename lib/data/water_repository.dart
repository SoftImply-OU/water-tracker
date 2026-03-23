import 'package:hive/hive.dart';

import '../models/models.dart';

class WaterRepository {
  WaterRepository();

  static const String cupsBoxName = 'cups';
  static const String waterEntriesBoxName = 'water_entries';
  static const String dailyGoalBoxName = 'daily_goal';
  static const String _dailyGoalKey = 'current';

  static int _idCounter = 0;

  bool _initialized = false;
  Box<Cup>? _cupsBox;
  Box<WaterEntry>? _waterEntriesBox;
  Box<DailyGoal>? _dailyGoalBox;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    _registerAdapters();

    _cupsBox = await Hive.openBox<Cup>(cupsBoxName);
    _waterEntriesBox = await Hive.openBox<WaterEntry>(waterEntriesBoxName);
    _dailyGoalBox = await Hive.openBox<DailyGoal>(dailyGoalBoxName);

    if (_cupsBox!.isEmpty) {
      await _seedPresetCups();
    }

    if (!_dailyGoalBox!.containsKey(_dailyGoalKey)) {
      await _dailyGoalBox!.put(_dailyGoalKey, const DailyGoal());
    }
  }

  Future<Cup> addCup({
    required String name,
    required int volumeMl,
    required String icon,
    String? id,
  }) async {
    final cup = Cup(
      id: id ?? _newId(),
      name: name,
      volumeMl: volumeMl,
      icon: icon,
    );

    await _cupsBox!.put(cup.id, cup);
    return cup;
  }

  List<Cup> getCups() {
    return _cupsBox!.values.toList(growable: false);
  }

  Future<void> updateCup(Cup cup) async {
    await _cupsBox!.put(cup.id, cup);
  }

  Future<void> deleteCup(String cupId) async {
    await _cupsBox!.delete(cupId);
  }

  Future<WaterEntry> addWaterEntry({
    required String cupId,
    required int volumeMl,
    DateTime? timestamp,
    String? id,
  }) async {
    final entry = WaterEntry(
      id: id ?? _newId(),
      cupId: cupId,
      volumeMl: volumeMl,
      timestamp: timestamp ?? DateTime.now(),
    );

    await _waterEntriesBox!.put(entry.id, entry);
    return entry;
  }

  List<WaterEntry> getWaterEntries() {
    final entries = _waterEntriesBox!.values.toList();
    entries.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return entries;
  }

  List<WaterEntry> getEntriesForDate(DateTime date) {
    return getWaterEntries()
        .where((entry) {
          final timestamp = entry.timestamp;
          return timestamp.year == date.year &&
              timestamp.month == date.month &&
              timestamp.day == date.day;
        })
        .toList(growable: false);
  }

  Future<void> deleteWaterEntry(String entryId) async {
    await _waterEntriesBox!.delete(entryId);
  }

  DailyGoal getDailyGoal() {
    return _dailyGoalBox!.get(_dailyGoalKey, defaultValue: const DailyGoal()) ??
        const DailyGoal();
  }

  Future<void> setDailyGoal(int targetMl) async {
    await _dailyGoalBox!.put(_dailyGoalKey, DailyGoal(targetMl: targetMl));
  }

  void _registerAdapters() {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(CupAdapter());
    }

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(WaterEntryAdapter());
    }

    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(DailyGoalAdapter());
    }
  }

  Future<void> _seedPresetCups() async {
    final presetCups = <Cup>[
      Cup(id: _newId(), name: 'Small Glass', volumeMl: 200, icon: '🥛'),
      Cup(id: _newId(), name: 'Regular Glass', volumeMl: 250, icon: '🥤'),
      Cup(id: _newId(), name: 'Large Glass', volumeMl: 350, icon: '🍶'),
      Cup(id: _newId(), name: 'Bottle', volumeMl: 500, icon: '🍼'),
      Cup(id: _newId(), name: 'Sports Bottle', volumeMl: 750, icon: '💧'),
      Cup(id: _newId(), name: 'Large Bottle', volumeMl: 1000, icon: '🫙'),
    ];

    await _cupsBox!.putAll({for (final cup in presetCups) cup.id: cup});
  }

  static String _newId() {
    return '${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';
  }
}
