import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/logger.dart';
import '../../../core/services/session_manager.dart';
import '../providers/intent_provider.dart';

class IntentPromptScreen extends StatefulWidget {
  final String appName;
  final String packageName;

  const IntentPromptScreen({
    super.key,
    required this.appName,
    required this.packageName,
  });

  @override
  State<IntentPromptScreen> createState() => _IntentPromptScreenState();
}

class _IntentPromptScreenState extends State<IntentPromptScreen> {
  final TextEditingController _purposeController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isLoading = false;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    AppLogger.info('Intent prompt shown for ${widget.appName}');
    // Auto-focus the text field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _purposeController.text.trim().isNotEmpty && !_isLoading;

  Future<void> _handleSubmit() async {
    if (!_canSubmit) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    AppLogger.info('Purpose submitted: ${_purposeController.text}');

    try {
      final intentProvider = context.read<IntentProvider>();
      final sessionManager = context.read<SessionManager>();

      // Process intent through LLM
      final session = await intentProvider.processIntent(
        appName: widget.appName,
        packageName: widget.packageName,
        userPurpose: _purposeController.text.trim(),
      );

      if (session == null) {
        // LLM denied the purpose
        final error = intentProvider.error ?? 'Purpose not approved';
        setState(() {
          _hasError = true;
          _errorMessage = error;
          _isLoading = false;
        });
        return;
      }

      // Start session with SessionManager
      await sessionManager.startSession(session);

      if (mounted) {
        // Navigate back and open the app
        Navigator.of(context).pop({
          'purpose': _purposeController.text.trim(),
          'approved': true,
          'session': session,
        });
      }
    } catch (e) {
      AppLogger.error('Error processing intent', e);
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to process request. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _handleCancel() {
    AppLogger.info('Intent prompt cancelled for ${widget.appName}');
    Navigator.of(context).pop({
      'purpose': null,
      'approved': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_isLoading) {
          _handleCancel();
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: Stack(
            children: [
              // Main content
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),

                    // App icon placeholder
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.apps,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Question text
                    Text(
                      'Why do you want to open\n${widget.appName}?',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'State your purpose to use ${widget.appName} mindfully',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Purpose input field
                    TextField(
                      controller: _purposeController,
                      focusNode: _focusNode,
                      enabled: !_isLoading,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'E.g., Check messages from my team',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        counterText: '${_purposeController.text.length} characters',
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) {
                        if (_canSubmit) _handleSubmit();
                      },
                    ),
                    const SizedBox(height: 24),

                    // Error message
                    if (_hasError && _errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red[700]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(
                                  color: Colors.red[900],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_hasError && _errorMessage != null) const SizedBox(height: 16),

                    // Submit button
                    ElevatedButton(
                      onPressed: _canSubmit ? _handleSubmit : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _isLoading ? 'Processing...' : 'Continue',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Cancel button
                    OutlinedButton(
                      onPressed: _isLoading ? null : _handleCancel,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Info text
                    Text(
                      'AuraFocus helps you use apps mindfully by understanding your intention first.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Loading overlay
              if (_isLoading)
                Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: Center(
                    child: Card(
                      margin: const EdgeInsets.all(48),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 24),
                            Text(
                              'Processing your request...',
                              style: Theme.of(context).textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'AI is analyzing your purpose',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
