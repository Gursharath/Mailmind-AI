import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'screens/agent_progress_screen.dart';
import 'screens/summary_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/error_screen.dart';
import 'screens/email_summaries_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment configurations (.env wrapper)
  await AppConfig.initialize();

  runApp(
    const ProviderScope(
      child: MailMindApp(),
    ),
  );
}

class MailMindApp extends ConsumerWidget {
  const MailMindApp({super.key});

  // GoRouter Configuration
  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/progress',
        builder: (context, state) {
          final days = state.extra as int? ?? 1;
          return AgentProgressScreen(days: days);
        },
      ),
      GoRoute(
        path: '/summary',
        builder: (context, state) => const SummaryScreen(),
      ),
      GoRoute(
        path: '/summaries',
        builder: (context, state) => const EmailSummariesScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const AIChatScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/error',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final message = extra['message'] as String? ?? 'An unexpected error occurred.';
          final retryAction = extra['retryAction'] as VoidCallback?;
          return ErrorScreen(
            errorMessage: message,
            onRetry: retryAction,
          );
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    // If settings haven't finished loading yet, display a brief loading screen
    if (!settings.isInitialized) {
      return MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'MailMind AI Agent',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
