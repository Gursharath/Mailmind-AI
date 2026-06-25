import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/glass_container.dart';
import '../widgets/custom_button.dart';

class ErrorScreen extends StatelessWidget {
  final String errorMessage;
  final VoidCallback? onRetry;

  const ErrorScreen({
    super.key,
    required this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final lowerMessage = errorMessage.toLowerCase();
    
    // Categorize errors for rich diagnostics
    IconData errorIcon = Icons.error_outline_rounded;
    Color accentColor = Colors.redAccent;
    String errorTitle = 'Analysis Failed';
    String diagnostics = 'Something went wrong while executing the AI agent. Please try again.';
    String actionLabel = 'Back to Home';
    VoidCallback action = () => context.go('/home');

    if (lowerMessage.contains('permission') || lowerMessage.contains('scope') || lowerMessage.contains('auth')) {
      errorIcon = Icons.lock_outline_rounded;
      accentColor = Colors.orangeAccent;
      errorTitle = 'Permission Denied';
      diagnostics = 'Google Gmail API access was not authorized. MailMind requires read-only permission to analyze your inbox.';
      actionLabel = 'Authorize Account';
      action = onRetry ?? () => context.go('/settings');
    } else if (lowerMessage.contains('no emails') || lowerMessage.contains('empty')) {
      errorIcon = Icons.mail_outline_rounded;
      accentColor = Colors.cyanAccent;
      errorTitle = 'No Emails Found';
      diagnostics = 'We searched your inbox but couldn\'t find any messages. Try selecting a broader time range on the home screen.';
      actionLabel = 'Change Range';
      action = () => context.go('/home');
    } else if (lowerMessage.contains('groq api key') || lowerMessage.contains('unauthorized') || lowerMessage.contains('api key')) {
      errorIcon = Icons.vpn_key_outlined;
      accentColor = Colors.purpleAccent;
      errorTitle = 'Groq Key Issue';
      diagnostics = 'The Groq API key is invalid or unauthorized. Please verify the key entered in Settings.';
      actionLabel = 'Verify Settings';
      action = () => context.go('/settings');
    } else if (lowerMessage.contains('rate limit') || lowerMessage.contains('429')) {
      errorIcon = Icons.timer_outlined;
      accentColor = Colors.amberAccent;
      errorTitle = 'Rate Limit Reached';
      diagnostics = 'The API rate limits have been exceeded. Please wait a few seconds before trying again.';
      actionLabel = 'Retry Now';
      action = onRetry ?? () => context.go('/home');
    } else if (lowerMessage.contains('internet') || lowerMessage.contains('network') || lowerMessage.contains('socket') || lowerMessage.contains('connection')) {
      errorIcon = Icons.wifi_off_rounded;
      accentColor = Colors.blueAccent;
      errorTitle = 'Connection Lost';
      diagnostics = 'Unable to connect to Gmail or Groq servers. Please check your internet connection and try again.';
      actionLabel = 'Retry Connection';
      action = onRetry ?? () => context.go('/home');
    } else if (lowerMessage.contains('timeout')) {
      errorIcon = Icons.hourglass_disabled_rounded;
      accentColor = Colors.yellowAccent;
      errorTitle = 'Request Timeout';
      diagnostics = 'The connection timed out during analysis. Gmail or Groq servers took too long to reply.';
      actionLabel = 'Retry Analysis';
      action = onRetry ?? () => context.go('/home');
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background soft gradient
          Positioned(
            top: 200,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.04),
                    blurRadius: 100,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),

                  // Animated Error Icon
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.08),
                        shape: BoxShape.circle,
                        border: Border.all(color: accentColor.withOpacity(0.2), width: 1.5),
                      ),
                      child: Icon(
                        errorIcon,
                        size: 54,
                        color: accentColor,
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .shake(duration: 800.ms, hz: 4)
                    .scale(begin: const Offset(1,1), end: const Offset(1.05, 1.05), duration: 1.2.seconds),
                  ),

                  const SizedBox(height: 32),

                  // Titles
                  Text(
                    errorTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),

                  const SizedBox(height: 12),

                  // Diagnostics Text Block
                  GlassContainer(
                    child: Column(
                      children: [
                        Text(
                          diagnostics,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                        if (errorMessage.isNotEmpty && errorMessage != diagnostics) ...[
                          const SizedBox(height: 12),
                          const Divider(color: Colors.white10),
                          const SizedBox(height: 6),
                          Text(
                            'Error Details:\n$errorMessage',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.red[300],
                              fontFamily: 'monospace',
                            ),
                          ),
                        ]
                      ],
                    ),
                  ).animate().fade(duration: 500.ms).slideY(begin: 0.1),

                  const Spacer(),

                  // CTA Button
                  CustomButton(
                    text: actionLabel,
                    icon: Icons.refresh_outlined,
                    onPressed: action,
                  ),

                  const SizedBox(height: 12),

                  // Secondary back button
                  if (actionLabel != 'Back to Home')
                    CustomButton(
                      text: 'Back to Home',
                      isSecondary: true,
                      color: Colors.grey,
                      onPressed: () => context.go('/home'),
                    ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
