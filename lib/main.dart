import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'core/theme.dart';
import 'services/services.dart';
import 'services/smart_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize notifications (non-blocking)
  NotificationService.instance.initialize();
  await SmartNotificationService().init();
  SmartNotificationService().startWatching();

  runApp(const ElCarePremiumApp());
}

class ElCarePremiumApp extends StatefulWidget {
  const ElCarePremiumApp({super.key});

  @override
  State<ElCarePremiumApp> createState() => _ElCarePremiumAppState();
}

class _ElCarePremiumAppState extends State<ElCarePremiumApp> {
  @override
  Widget build(BuildContext context) {
    return ThemeController(
      child: Builder(
        builder: (ctx) {
          final ctrl = ThemeController.of(ctx);
          return MaterialApp(
            title: 'ElCare',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ctrl.isDark ? ThemeMode.dark : ThemeMode.light,
            home: const SplashGate(),
          );
        },
      ),
    );
  }
}
