import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:water_tracker/data/water_repository.dart';

void main() {
  late Directory tempDir;
  late WaterRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('water_repository_test');
    Hive.init(tempDir.path);

    repository = WaterRepository();
    await repository.init();
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('init() seeds preset cups', () {
    final cups = repository.getCups();

    expect(cups, hasLength(6));
    expect(
      cups.map((cup) => cup.name),
      containsAll(<String>[
        'Small Glass',
        'Regular Glass',
        'Large Glass',
        'Bottle',
        'Sports Bottle',
        'Large Bottle',
      ]),
    );
  });

  test('addWaterEntry and getEntriesForDate return correct entries', () async {
    final cups = repository.getCups();
    final selectedCup = cups.first;
    final matchingDate = DateTime(2026, 3, 23, 9, 30);

    final firstEntry = await repository.addWaterEntry(
      cupId: selectedCup.id,
      volumeMl: selectedCup.volumeMl,
      timestamp: matchingDate,
    );
    final secondEntry = await repository.addWaterEntry(
      cupId: selectedCup.id,
      volumeMl: selectedCup.volumeMl,
      timestamp: DateTime(2026, 3, 23, 18, 15),
    );
    await repository.addWaterEntry(
      cupId: selectedCup.id,
      volumeMl: selectedCup.volumeMl,
      timestamp: DateTime(2026, 3, 24, 8),
    );

    final entries = repository.getEntriesForDate(matchingDate);

    expect(entries, hasLength(2));
    expect(
      entries.map((entry) => entry.id),
      containsAll(<String>[firstEntry.id, secondEntry.id]),
    );
  });

  test('getDailyGoal returns 2000 by default', () {
    expect(repository.getDailyGoal().targetMl, 2000);
  });

  test('setDailyGoal persists the value', () async {
    await repository.setDailyGoal(2750);

    expect(repository.getDailyGoal().targetMl, 2750);
  });
}
