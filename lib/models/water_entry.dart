import 'package:hive/hive.dart';

part 'water_entry.g.dart';

@HiveType(typeId: 1)
class WaterEntry {
  const WaterEntry({
    required this.id,
    required this.cupId,
    required this.volumeMl,
    required this.timestamp,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String cupId;

  @HiveField(2)
  final int volumeMl;

  @HiveField(3)
  final DateTime timestamp;
}
