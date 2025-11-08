import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/session_manager.dart';
import '../../../core/models/session_model.dart';
import '../../../core/repositories/session_repository.dart';

/// Screen shown when session time expires
class TimeUpScreen extends StatelessWidget {
  final SessionData session;

  const TimeUpScreen({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context) {
    final sessionManager = context.watch<SessionManager>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Timer icon
              Icon(
                Icons.timer_off_rounded,
                size: 80,
                color: colorScheme.error,
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                'Time\'s Up!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // App name
              Text(
                session.appName,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Time info
              Text(
                'Allocated: ${_formatTime(session.allocatedTimeInSeconds)}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Used: ${sessionManager.getFormattedElapsedTime()}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // Purpose reminder
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Purpose:',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      session.userPurpose,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Action buttons
              Column(
                children: [
                  // Done button
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _handleComplete(context, sessionManager),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('I\'m Done'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Request more time button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _handleRequestMoreTime(context, sessionManager),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Request More Time'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Continue anyway (less prominent)
                  TextButton(
                    onPressed: () => _handleContinueAnyway(context),
                    child: Text(
                      'Continue Anyway',
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),

              // Overtime warning
              if (sessionManager.hasExceededTime)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_rounded,
                          color: colorScheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You\'re ${_formatOvertime(sessionManager.elapsedSeconds - session.allocatedTimeInSeconds)} over time',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onErrorContainer,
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
      ),
    );
  }

  /// Handle completion (successful)
  Future<void> _handleComplete(BuildContext context, SessionManager sessionManager) async {
    await sessionManager.endSession(wasSuccessful: true);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  /// Handle request for more time
  Future<void> _handleRequestMoreTime(BuildContext context, SessionManager sessionManager) async {
    // Show dialog to request more time
    final additionalMinutes = await showDialog<int>(
      context: context,
      builder: (context) => _RequestMoreTimeDialog(
        currentPurpose: session.userPurpose,
      ),
    );

    if (additionalMinutes != null && additionalMinutes > 0 && context.mounted) {
      // TODO: In production, this would go through LLM evaluation again
      // For now, we'll update the session through the repository
      final additionalSeconds = additionalMinutes * 60;
      final repository = SessionRepository();

      // Create updated session with new allocated time
      final updatedSession = SessionData(
        id: session.id,
        appName: session.appName,
        packageName: session.packageName,
        startTime: session.startTime,
        endTime: session.endTime,
        userPurpose: session.userPurpose,
        allocatedTimeInSeconds: session.allocatedTimeInSeconds + additionalSeconds,
        actualDurationInSeconds: session.actualDurationInSeconds,
        status: SessionStatus.active, // Reset to active
        wasSuccessful: session.wasSuccessful,
        llmEvaluation: session.llmEvaluation,
        llmSuggestedTime: session.llmSuggestedTime,
      );

      await repository.updateSession(updatedSession);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added $additionalMinutes minutes to your session'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        Navigator.of(context).pop(); // Go back to app
      }
    }
  }

  /// Handle continue anyway (not recommended)
  void _handleContinueAnyway(BuildContext context) {
    Navigator.of(context).pop(); // Just go back, session continues
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}m ${secs}s';
  }

  String _formatOvertime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    if (minutes > 0) {
      return '${minutes}m ${secs}s';
    }
    return '${secs}s';
  }
}

/// Dialog for requesting more time
class _RequestMoreTimeDialog extends StatefulWidget {
  final String currentPurpose;

  const _RequestMoreTimeDialog({
    required this.currentPurpose,
  });

  @override
  State<_RequestMoreTimeDialog> createState() => _RequestMoreTimeDialogState();
}

class _RequestMoreTimeDialogState extends State<_RequestMoreTimeDialog> {
  int _selectedMinutes = 5;
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      title: const Text('Request More Time'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How much more time do you need?',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),

            // Time selector
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [5, 10, 15, 30].map((minutes) {
                final isSelected = _selectedMinutes == minutes;
                return ChoiceChip(
                  label: Text('$minutes min'),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedMinutes = minutes;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Reason field
            Text(
              'Why do you need more time?',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _reasonController,
              decoration: InputDecoration(
                hintText: 'e.g., Need to finish reading an article',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 8),
            Text(
              'In production, this will be evaluated by AI',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _reasonController.text.trim().isEmpty
              ? null
              : () {
                  // TODO: In production, evaluate reason with LLM
                  Navigator.of(context).pop(_selectedMinutes);
                },
          child: const Text('Request'),
        ),
      ],
    );
  }
}
