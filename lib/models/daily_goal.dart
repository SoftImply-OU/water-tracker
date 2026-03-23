import 'package:hive/hive.dart';

part 'daily_goal.g.dart';

@HiveType(typeId: 2)
class DailyGoal {
  const DailyGoal({this.targetMl = 2000});

  @HiveField(0)
  final int targetMl;
}
