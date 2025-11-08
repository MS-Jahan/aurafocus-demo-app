import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/logger.dart';
import '../../../core/services/session_manager.dart';
import '../../tracking/providers/usage_stats_provider.dart';
import '../../tracking/screens/usage_history_screen.dart';
import '../../tracking/widgets/usage_stat_card.dart';
import '../../session/screens/time_up_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    AppLogger.info('HomeScreen initialized');

    // Restore session if app was restarted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sessionManager = context.read<SessionManager>();
      sessionManager.restoreSession();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AuraFocus'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              AppLogger.info('Settings pressed');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings coming soon!'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardTab(),
          _buildHistoryTab(),
          _buildInsightsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return Consumer2<UsageStatsProvider, SessionManager>(
      builder: (context, provider, sessionManager, child) {
        final stats = provider.getUsageStatistics();
        final totalTime = stats['totalTimeToday'] as int;
        final sessionsCount = stats['sessionsToday'] as int;
        final appsCount = stats['appsUsedToday'] as int;

        return RefreshIndicator(
          onRefresh: () => provider.loadSessions(),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Active Session Banner
              if (sessionManager.hasActiveSession)
                _buildActiveSessionBanner(context, sessionManager),
              if (sessionManager.hasActiveSession) const SizedBox(height: 16),

              // Welcome header
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.psychology,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Mindful Usage Dashboard',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Track your app usage and stay focused',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Statistics cards
              Text(
                'Today\'s Statistics',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: UsageStatCard(
                      icon: Icons.timer_outlined,
                      label: 'Total Time',
                      value: provider.formatDuration(totalTime),
                      iconColor: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: UsageStatCard(
                      icon: Icons.apps,
                      label: 'Apps',
                      value: appsCount.toString(),
                      iconColor: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: UsageStatCard(
                      icon: Icons.list_alt,
                      label: 'Sessions',
                      value: sessionsCount.toString(),
                      iconColor: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: UsageStatCard(
                      icon: Icons.check_circle_outline,
                      label: 'Active',
                      value: provider.hasActiveSession ? 'Yes' : 'No',
                      iconColor: provider.hasActiveSession ? Colors.green : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick actions
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const UsageHistoryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.history),
                label: const Text('View Full History'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings coming soon!'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('Manage Monitored Apps'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab() {
    return const UsageHistoryScreen();
  }

  Widget _buildInsightsTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insights,
              size: 80,
              color: Theme.of(context).colorScheme.tertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Insights',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'AI-powered insights about your usage patterns will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSessionBanner(BuildContext context, SessionManager sessionManager) {
    final session = sessionManager.activeSession;
    if (session == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isOvertime = sessionManager.hasExceededTime;

    return Card(
      elevation: 4,
      color: isOvertime ? colorScheme.errorContainer : colorScheme.primaryContainer,
      child: InkWell(
        onTap: () {
          if (isOvertime) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TimeUpScreen(session: session),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isOvertime ? Icons.warning_rounded : Icons.play_circle_filled,
                    color: isOvertime ? colorScheme.error : colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isOvertime ? 'Time Exceeded!' : 'Active Session',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isOvertime
                                ? colorScheme.onErrorContainer
                                : colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          session.appName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isOvertime
                                ? colorScheme.onErrorContainer
                                : colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        sessionManager.getFormattedRemainingTime(),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isOvertime
                              ? colorScheme.error
                              : colorScheme.primary,
                        ),
                      ),
                      Text(
                        isOvertime ? 'overtime' : 'remaining',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isOvertime
                              ? colorScheme.onErrorContainer
                              : colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: sessionManager.getProgressPercentage(),
                  minHeight: 8,
                  backgroundColor: isOvertime
                      ? colorScheme.error.withValues(alpha: 0.2)
                      : colorScheme.primary.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isOvertime ? colorScheme.error : colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Purpose
              Text(
                'Purpose: ${session.userPurpose}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isOvertime
                      ? colorScheme.onErrorContainer
                      : colorScheme.onPrimaryContainer,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              if (isOvertime) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TimeUpScreen(session: session),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.stop_circle,
                        color: colorScheme.error,
                      ),
                      label: Text(
                        'End Session',
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
