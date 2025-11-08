import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/permission_provider.dart';
import '../../../core/utils/constants.dart';
import '../../../core/utils/logger.dart';
import '../widgets/permission_card.dart';
import '../../home/screens/home_screen.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh permissions when user returns from settings
      AppLogger.info('App resumed, refreshing permissions');
      _refreshPermissions();
    }
  }

  Future<void> _loadPermissions() async {
    final provider = Provider.of<PermissionProvider>(context, listen: false);
    await provider.loadPermissionStatuses();
  }

  Future<void> _refreshPermissions() async {
    final provider = Provider.of<PermissionProvider>(context, listen: false);
    await provider.refresh();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingComplete, true);
    AppLogger.info('Onboarding completed');

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Required Permissions'),
        centerTitle: true,
      ),
      body: Consumer<PermissionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Text(
                      'AuraFocus needs these permissions to help you track and manage your app usage mindfully.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[700],
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ...provider.permissions.map((permission) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: PermissionCard(
                          permission: permission,
                          onRequest: () {
                            AppLogger.info(
                                'Requesting permission: ${permission.type}');
                            provider.requestPermission(permission.type);
                          },
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    if (provider.allGranted)
                      Card(
                        elevation: 0,
                        color: Colors.green[50],
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.green[700], size: 32),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  'All permissions granted! You\'re ready to use AuraFocus.',
                                  style: TextStyle(
                                    color: Colors.green[900],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: provider.allGranted ? _completeOnboarding : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      child: Text(
                        provider.allGranted
                            ? 'Continue to App'
                            : 'Grant All Permissions to Continue',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Permissions Required'),
                            content: const Text(
                              'All permissions are necessary for AuraFocus to function properly. '
                              'Without these permissions, the app cannot track app usage or provide mindful interventions.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text('Why are these permissions needed?'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
