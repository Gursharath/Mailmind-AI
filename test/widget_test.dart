import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mailmind_ai/screens/home_screen.dart';
import 'package:mailmind_ai/providers/settings_provider.dart';
import 'package:mailmind_ai/repositories/settings_repository.dart';

// Mock settings repository for isolated widget tests without native channels
class MockSettingsRepository extends SettingsRepository {
  @override
  Future<String> getThemeMode() async => 'dark';
  @override
  Future<String> getGroqApiKey() async => '';
  @override
  Future<String> getGroqModel() async => 'llama-3.3-70b-specdec';
  @override
  Future<double> getTemperature() async => 0.2;
  @override
  Future<int> getMaxTokens() async => 4096;
}

void main() {
  testWidgets('App renders Home Screen smoke test', (WidgetTester tester) async {
    // Build our app under ProviderScope with overridden settings repository
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(MockSettingsRepository()),
        ],
        child: const MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    // Pump frame once for the initial draw and state load
    await tester.pump();
    
    // Pump again with time duration to allow async loaders to initialize settings state,
    // avoiding pumpAndSettle since the mascot logo has an infinite repeating animation.
    await tester.pump(const Duration(milliseconds: 500));

    // Verify that our title is rendered on screen.
    expect(find.text('MailMind AI Agent'), findsOneWidget);
    expect(find.text('Analyze Inbox'), findsOneWidget);
  });
}
