import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'core/database/hive_service.dart';
import 'core/services/app_tracking_service.dart';
import 'core/services/notification_service.dart';
import 'core/utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize logger
  AppLogger.info('AuraFocus app starting...');

  // Initialize Hive database
  try {
    await HiveService().initialize();
    AppLogger.info('Hive database initialized');
  } catch (e) {
    AppLogger.error('Failed to initialize Hive', e);
  }

  // Initialize app tracking service
  try {
    await AppTrackingService().initialize();
    AppLogger.info('App tracking service initialized');
  } catch (e) {
    AppLogger.error('Failed to initialize app tracking', e);
  }

  // Initialize notification service
  try {
    await NotificationService().initialize();
    AppLogger.info('Notification service initialized');
  } catch (e) {
    AppLogger.error('Failed to initialize notification service', e);
  }

  runApp(const AuraFocusApp());
}
