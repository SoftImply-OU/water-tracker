import 'package:flutter/material.dart';

import '../data/water_repository.dart';
import '../models/models.dart';

class WaterProvider extends ChangeNotifier {
  final WaterRepository _repository = WaterRepository();

  List<WaterEntry> _todayEntries = [];
  List<Cup> _cups = [];
  int _dailyGoalMl = 2000;
  bool _initialized = false;

  List<WaterEntry> get todayEntries => _todayEntries;
  List<Cup> get cups => _cups;
  int get dailyGoalMl => _dailyGoalMl;
  int get todayTotal =>
      _todayEntries.fold(0, (sum, e) => sum + e.volumeMl);
  bool get initialized => _initialized;
  WaterRepository get repository => _repository;

  Future<void> init() async {
    await _repository.init();
    await loadData();
    _initialized = true;
  }

  Future<void> loadData() async {
    _cups = _repository.getCups();
    _todayEntries = _repository.getEntriesForDate(DateTime.now());
    _dailyGoalMl = _repository.getDailyGoal().targetMl;
    notifyListeners();
  }

  Future<void> addEntry(Cup cup) async {
    await _repository.addWaterEntry(
      cupId: cup.id,
      volumeMl: cup.volumeMl,
    );
    await loadData();
  }

  Future<void> deleteEntry(String entryId) async {
    await _repository.deleteWaterEntry(entryId);
    await loadData();
  }

  Future<void> updateGoal(int targetMl) async {
    await _repository.setDailyGoal(targetMl);
    _dailyGoalMl = targetMl;
    notifyListeners();
  }
}
