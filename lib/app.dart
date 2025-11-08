import 'package:flutter/material.dart';
import 'features/onboarding/screens/splash_screen.dart';
import 'shared/themes/app_theme.dart';

class AuraFocusApp extends StatelessWidget {
  const AuraFocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AuraFocus',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
