import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/app_state.dart';
import 'services/bible_service.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'l10n/app_strings.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await Future.wait([
    AppState.instance.init(),
    BibleService.instance.loadBooks(),
  ]);
  runApp(const SantaBibliaApp());
  NotificationService.instance.init().catchError((_) {});
}

class SantaBibliaApp extends StatefulWidget {
  const SantaBibliaApp({super.key});
  @override
  State<SantaBibliaApp> createState() => _SantaBibliaAppState();
}

class _SantaBibliaAppState extends State<SantaBibliaApp> {
  @override
  void initState() {
    super.initState();
    AppState.instanceNotifier.addListener(_onChange);
  }

  @override
  void dispose() {
    AppState.instanceNotifier.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final ThemeMode mode = s.themeMode == 'system'
        ? ThemeMode.system
        : (s.themeMode == 'dark' || s.darkMode ? ThemeMode.dark : ThemeMode.light);

    return MaterialApp(
      title: AppStrings.t('app_full_title'),
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: mode,
      home: const HomeScreen(),
    );
  }
}
