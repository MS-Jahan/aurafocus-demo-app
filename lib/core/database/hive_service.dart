import 'package:hive_flutter/hive_flutter.dart';
import '../models/app_usage_model.dart';
import '../models/session_model.dart';
import '../utils/logger.dart';

/// Service for managing Hive database initialization and access
class HiveService {
  static final HiveService _instance = HiveService._internal();

  factory HiveService() => _instance;

  HiveService._internal();

  static const String usageBoxName = 'app_usage';
  static const String sessionBoxName = 'sessions';

  bool _isInitialized = false;

  /// Initialize Hive with Flutter and register type adapters
  Future<void> initialize() async {
    if (_isInitialized) {
      AppLogger.info('Hive already initialized');
      return;
    }

    try {
      AppLogger.info('Initializing Hive database');

      // Initialize Hive with Flutter
      await Hive.initFlutter();

      // Register type adapters for custom models
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(AppUsageDataAdapter());
      }

      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(SessionDataAdapter());
      }

      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(SessionStatusAdapter());
      }

      // Open boxes
      await openBoxes();

      _isInitialized = true;
      AppLogger.info('Hive initialization complete');
    } catch (e) {
      AppLogger.error('Error initializing Hive', e);
      rethrow;
    }
  }

  /// Open all required boxes
  Future<void> openBoxes() async {
    try {
      if (!Hive.isBoxOpen(usageBoxName)) {
        await Hive.openBox<AppUsageData>(usageBoxName);
        AppLogger.info('Opened usage box');
      }

      if (!Hive.isBoxOpen(sessionBoxName)) {
        await Hive.openBox<SessionData>(sessionBoxName);
        AppLogger.info('Opened session box');
      }
    } catch (e) {
      AppLogger.error('Error opening Hive boxes', e);
      rethrow;
    }
  }

  /// Get usage data box
  Box<AppUsageData> getUsageBox() {
    if (!Hive.isBoxOpen(usageBoxName)) {
      throw Exception('Usage box is not open. Call initialize() first.');
    }
    return Hive.box<AppUsageData>(usageBoxName);
  }

  /// Get session data box
  Box<SessionData> getSessionBox() {
    if (!Hive.isBoxOpen(sessionBoxName)) {
      throw Exception('Session box is not open. Call initialize() first.');
    }
    return Hive.box<SessionData>(sessionBoxName);
  }

  /// Close all boxes
  Future<void> closeBoxes() async {
    try {
      if (Hive.isBoxOpen(usageBoxName)) {
        await Hive.box<AppUsageData>(usageBoxName).close();
        AppLogger.info('Closed usage box');
      }

      if (Hive.isBoxOpen(sessionBoxName)) {
        await Hive.box<SessionData>(sessionBoxName).close();
        AppLogger.info('Closed session box');
      }
    } catch (e) {
      AppLogger.error('Error closing Hive boxes', e);
    }
  }

  /// Check if Hive is initialized
  bool get isInitialized => _isInitialized;
}
