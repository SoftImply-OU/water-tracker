import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/models.dart';
import 'providers/water_provider.dart';
import 'screens/home_screen.dart';
import 'theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(CupAdapter());
  Hive.registerAdapter(WaterEntryAdapter());
  Hive.registerAdapter(DailyGoalAdapter());
  await Hive.openBox('settings');
  runApp(const WaterTrackerApp());
}

class WaterTrackerApp extends StatelessWidget {
  const WaterTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeModeNotifier()),
        ChangeNotifierProvider(create: (_) => WaterProvider()),
      ],
      child: Consumer<ThemeModeNotifier>(
        builder: (context, themeNotifier, _) => MaterialApp(
          title: 'Water Tracker',
          theme: themeNotifier.currentTheme,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
