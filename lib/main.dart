import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/nav_provider.dart';
import 'providers/search_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/steps_provider.dart';
import 'providers/weather_provider.dart';
import 'services/air_quality_service.dart';
import 'services/geocoding_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/sound_service.dart';
import 'services/steps_service.dart';
import 'services/storage_service.dart';
import 'services/weather_service.dart';
import 'theme/app_theme.dart';
import 'screens/now_screen.dart';
import 'screens/search_screen.dart';
import 'screens/walk_screen.dart';
import 'screens/week_screen.dart';
import 'screens/air_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  await storage.migrateGoalTo7k();
  final notifications = NotificationService();
  await notifications.init();
  runApp(SkylineApp(storage: storage, notifications: notifications));
}

class SkylineApp extends StatelessWidget {
  const SkylineApp({
    super.key,
    required this.storage,
    required this.notifications,
  });
  final StorageService storage;
  final NotificationService notifications;

  @override
  Widget build(BuildContext context) {
    // Services (stateless, created once).
    final weatherService = WeatherService();
    final airService = AirQualityService();
    final geocodingService = GeocodingService();
    final locationService = LocationService();
    final stepsService = StepsService();
    final soundService = SoundService();

    return MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider(create: (_) => NavProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(
            weather: weatherService,
            air: airService,
            location: locationService,
            geocoding: geocodingService,
            storage: storage,
            notifications: notifications,
          )..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => SearchProvider(
            geocoding: geocodingService,
            weather: weatherService,
            storage: storage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => StepsProvider(
            steps: stepsService,
            storage: storage,
            notifications: notifications,
            sound: soundService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Skyline',
        debugShowCheckedModeBanner: false,
        theme: buildSkylineTheme(),
        home: const RootShell(),
      ),
    );
  }
}

/// Holds the 5 screens and the bottom navigation bar. The selected tab is
/// driven by [NavProvider] so other screens can switch tabs.
class RootShell extends StatelessWidget {
  const RootShell({super.key});

  static const List<Widget> _screens = [
    NowScreen(),
    SearchScreen(),
    WalkScreen(),
    WeekScreen(),
    AirScreen(),
  ];

  static const List<Color> _accents = [
    AppColors.solar,
    AppColors.azure,
    AppColors.mint,
    AppColors.violet,
    AppColors.rose,
  ];

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavProvider>();
    final accent = _accents[nav.index];

    return Scaffold(
      body: IndexedStack(index: nav.index, children: _screens),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppColors.bg0.withValues(alpha: 0.92),
          indicatorColor: accent.withValues(alpha: 0.20),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return AppText.small(11).copyWith(
              color: selected ? accent : AppColors.white.withValues(alpha: 0.55),
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? accent : AppColors.white.withValues(alpha: 0.55),
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: nav.index,
          onDestinationSelected: (i) {
            HapticFeedback.selectionClick();
            nav.goTo(i);
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny_rounded), label: 'Now'),
            NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search_rounded), label: 'Search'),
            NavigationDestination(icon: Icon(Icons.directions_walk_outlined), selectedIcon: Icon(Icons.directions_walk_rounded), label: 'Walk'),
            NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today_rounded), label: '7 days'),
            NavigationDestination(icon: Icon(Icons.air_outlined), selectedIcon: Icon(Icons.air_rounded), label: 'Air & UV'),
          ],
        ),
      ),
    );
  }
}
