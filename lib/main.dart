import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:device_preview/device_preview.dart';
import 'theme/app_theme.dart';
import 'theme/theme_mode_scope.dart';
import 'screens/splash/splash_screen.dart';

/// Mind Buddy - ADHD特化型瞑想アプリ
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  final initialThemeMode = await loadThemeMode();
  // 常に iPhone 枠（DevicePreview）で表示。動作確認は Flutter ビューで使い分け可能
  const useDevicePreview = true;
  runApp(
    DevicePreview(
      enabled: useDevicePreview,
      builder: (context) => MindBuddyApp(initialThemeMode: initialThemeMode),
    ),
  );
}

class MindBuddyApp extends StatefulWidget {
  const MindBuddyApp({super.key, required this.initialThemeMode});

  final ThemeMode initialThemeMode;

  @override
  State<MindBuddyApp> createState() => _MindBuddyAppState();
}

class _MindBuddyAppState extends State<MindBuddyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    await saveThemeMode(mode);
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mind Buddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      locale: DevicePreview.locale(context),
      builder: (context, child) {
        return DevicePreview.appBuilder(
          context,
          ThemeModeScope(
            themeMode: _themeMode,
            setThemeMode: _setThemeMode,
            child: child!,
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}
