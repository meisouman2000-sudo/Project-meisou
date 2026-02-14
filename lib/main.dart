import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:device_preview/device_preview.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding/onboarding_screen.dart';

/// Mind Buddy - ADHD特化型瞑想アプリ
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // ステータスバーを透過に設定
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(
    DevicePreview(
      enabled: true,
      builder: (context) => const MindBuddyApp(),
    ),
  );
}

class MindBuddyApp extends StatelessWidget {
  const MindBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mind Buddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      home: const OnboardingScreen(),
    );
  }
}
