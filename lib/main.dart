import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'core/storage/hive_service.dart';
import 'core/services/crashlytics_service.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Firebase (only if Firebase config is present)
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase not configured — continue without
  }

  // Initialize Hive for offline caching
  final hiveService = HiveCacheService();
  await hiveService.init();

  // Initialize Crashlytics
  try {
    final crashlytics = CrashlyticsService();
    await crashlytics.init();
  } catch (_) {}

  runApp(
    const ProviderScope(
      child: FilmMosaicApp(),
    ),
  );
}

class FilmMosaicApp extends ConsumerWidget {
  const FilmMosaicApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Check authentication status on startup
    ref.listen(authProvider, (prev, next) {
      // Auth state changes handled by router redirect
    });

    return MaterialApp.router(
      title: 'FilmMosaic',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
