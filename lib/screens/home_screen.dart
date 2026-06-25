import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/custom_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedDays = 1;

  final List<Map<String, dynamic>> _timeRanges = [
    {'label': 'Last 24 Hours', 'value': 1},
    {'label': 'Last 2 Days', 'value': 2},
    {'label': 'Last 3 Days', 'value': 3},
    {'label': 'Last 7 Days', 'value': 7},
    {'label': 'Last 30 Days', 'value': 30},
  ];

  Future<void> _startAnalysis() async {
    final auth = ref.read(authProvider);
    final settings = ref.read(settingsProvider);

    // If Groq API Key is not set, we run in Demo Mode automatically
    if (settings.groqApiKey.isEmpty) {
      ref.read(authProvider.notifier).enableDemoMode();
    } else {
      // Regular mode - check auth
      if (!auth.isAuthenticated) {
        try {
          await ref.read(authProvider.notifier).signIn();
        } catch (e) {
          // If authorization error/cancelled, goRouter will handle or show in Error Screen
          if (mounted) {
            context.push('/error', extra: {
              'message': 'Failed to connect to Google Account. Permission denied.',
              'retryAction': () => _startAnalysis(),
            });
            return;
          }
        }
      }
    }

    // Go to progress screen and execute analysis
    if (mounted) {
      context.push('/progress', extra: _selectedDays);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Background ambient glows
          Positioned(
            top: -150,
            left: -150,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                    blurRadius: 100,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            right: -150,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.06),
                    blurRadius: 120,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),

          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                children: [
                  // App Bar / Top Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Status Indicator Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: settings.groqApiKey.isEmpty 
                              ? Colors.purple.withOpacity(0.12)
                              : Colors.green.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: settings.groqApiKey.isEmpty 
                                ? Colors.purple.withOpacity(0.2)
                                : Colors.green.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: settings.groqApiKey.isEmpty ? Colors.purpleAccent : Colors.green,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              settings.groqApiKey.isEmpty ? 'Demo Mode Enabled' : 'Production Active',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: settings.groqApiKey.isEmpty 
                                    ? Colors.purpleAccent 
                                    : Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fade(duration: 600.ms).slideX(begin: -0.2),

                      // Settings Button
                      IconButton(
                        onPressed: () => context.push('/settings'),
                        icon: const Icon(Icons.tune_outlined, size: 22),
                        style: IconButton.styleFrom(
                          backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                          padding: const EdgeInsets.all(10),
                        ),
                      ).animate().fade(duration: 600.ms).slideX(begin: 0.2),
                    ],
                  ),

                  const Spacer(flex: 2),

                  Center(
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            child: Icon(
                              Icons.smart_toy_outlined,
                              size: 42,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat(reverse: true))
                    .shimmer(duration: 2.seconds, color: Colors.blue.withOpacity(0.1))
                    .scale(begin: const Offset(1,1), end: const Offset(1.05, 1.05), duration: 2.seconds, curve: Curves.easeInOut),
                  ),
                  const SizedBox(height: 24),

                  // App Titles
                  Text(
                    'MailMind AI Agent',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                        ),
                  ).animate().fade(duration: 400.ms).slideY(begin: 0.3, curve: Curves.easeOutQuad),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Know everything important in your inbox in seconds.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontSize: 15,
                        ),
                  ).animate().fade(delay: 150.ms, duration: 400.ms).slideY(begin: 0.3, curve: Curves.easeOutQuad),

                  const Spacer(flex: 2),

                  // Selection Controls Glass Box
                  GlassContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Analyze emails from',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Time Range Dropdown Selector
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.black.withOpacity(0.3) : Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedDays,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                              dropdownColor: isDark ? const Color(0xFF151821) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              items: _timeRanges.map((range) {
                                return DropdownMenuItem<int>(
                                  value: range['value'],
                                  child: Text(
                                    range['label'],
                                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedDays = val);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fade(delay: 300.ms, duration: 500.ms).slideY(begin: 0.4, curve: Curves.easeOutQuad),

                  const SizedBox(height: 18),

                  // Large Analyze Button
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'Analyze Inbox',
                      icon: Icons.analytics_outlined,
                      onPressed: _startAnalysis,
                    ),
                  ).animate().fade(delay: 450.ms, duration: 500.ms).slideY(begin: 0.4, curve: Curves.easeOutQuad),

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
