import 'package:hive/hive.dart';

part 'cup.g.dart';

@HiveType(typeId: 0)
class Cup {
  const Cup({
    required this.id,
    required this.name,
    required this.volumeMl,
    required this.icon,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int volumeMl;

  @HiveField(3)
  final String icon;
}
