import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/permission_provider.dart';
import 'core/services/session_manager.dart';
import 'features/tracking/providers/usage_stats_provider.dart';
import 'features/intent/providers/intent_provider.dart';
import 'features/onboarding/screens/splash_screen.dart';
import 'shared/themes/app_theme.dart';

class AuraFocusApp extends StatelessWidget {
  const AuraFocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PermissionProvider()),
        ChangeNotifierProvider(create: (_) => UsageStatsProvider()),
        ChangeNotifierProvider(create: (_) => IntentProvider()),
        ChangeNotifierProvider(create: (_) => SessionManager()),
      ],
      child: MaterialApp(
        title: 'AuraFocus',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
