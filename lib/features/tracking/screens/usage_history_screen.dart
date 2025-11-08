import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/usage_stats_provider.dart';
import '../widgets/usage_stat_card.dart';

class UsageHistoryScreen extends StatefulWidget {
  const UsageHistoryScreen({super.key});

  @override
  State<UsageHistoryScreen> createState() => _UsageHistoryScreenState();
}

class _UsageHistoryScreenState extends State<UsageHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsageStatsProvider>().loadSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usage History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showClearHistoryDialog(context),
            tooltip: 'Clear history',
          ),
        ],
      ),
      body: Consumer<UsageStatsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading history',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final todaySessions = provider.getTodaySessions();

          if (todaySessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No usage history yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your app usage will appear here',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadSessions(),
            child: ListView(
              padding: const EdgeInsets.only(top: 16, bottom: 16),
              children: [
                // Statistics summary
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildStatisticsSummary(provider),
                ),
                const SizedBox(height: 24),

                // Today's sessions header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Today\'s Sessions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 8),

                // Session list
                ...todaySessions.map((session) {
                  return SessionHistoryItem(
                    appName: session.appName,
                    purpose: session.userPurpose,
                    duration: provider.formatDuration(session.actualDurationInSeconds),
                    allocatedTime: provider.formatDuration(session.allocatedTimeInSeconds),
                    exceeded: session.hasExceeded,
                    timestamp: session.startTime,
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatisticsSummary(UsageStatsProvider provider) {
    final stats = provider.getUsageStatistics();
    final totalTime = stats['totalTimeToday'] as int;
    final sessionsCount = stats['sessionsToday'] as int;
    final appsCount = stats['appsUsedToday'] as int;

    return Row(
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
            label: 'Apps Used',
            value: appsCount.toString(),
            iconColor: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: UsageStatCard(
            icon: Icons.list_alt,
            label: 'Sessions',
            value: sessionsCount.toString(),
            iconColor: Theme.of(context).colorScheme.tertiary,
          ),
        ),
      ],
    );
  }

  void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text(
          'This will permanently delete all usage history. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<UsageStatsProvider>().clearAllSessions();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('History cleared'),
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
