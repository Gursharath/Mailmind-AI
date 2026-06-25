import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/agent_state.dart';
import '../services/ai_agent_service.dart';
import '../services/gmail_service.dart';
import '../services/email_filter_service.dart';
import '../services/groq_service.dart';
import 'auth_provider.dart';
import 'settings_provider.dart';
import 'report_provider.dart';
import 'emails_provider.dart';

final gmailServiceProvider = Provider<GmailService>((ref) => GmailService());
final emailFilterServiceProvider = Provider<EmailFilterService>((ref) => EmailFilterService());
final groqServiceProvider = Provider<GroqService>((ref) => GroqService());
final aiAgentServiceProvider = Provider<AIAgentService>((ref) {
  final authService = ref.watch(authServiceProvider);
  final gmailService = ref.watch(gmailServiceProvider);
  final filterService = ref.watch(emailFilterServiceProvider);
  final groqService = ref.watch(groqServiceProvider);

  return AIAgentService(
    authService: authService,
    gmailService: gmailService,
    filterService: filterService,
    groqService: groqService,
  );
});

class AgentNotifier extends StateNotifier<AgentState> {
  final Ref _ref;

  AgentNotifier(this._ref) : super(AgentState.initial());

  Future<void> runAnalysis(int days) async {
    final agentService = _ref.read(aiAgentServiceProvider);
    final settings = _ref.read(settingsProvider);

    state = AgentState(
      status: AgentStatus.running,
      progress: 0.0,
      message: 'Initializing AI Agent...',
    );

    try {
      final (report, emails) = await agentService.runAnalysis(
        days: days,
        groqApiKey: settings.groqApiKey,
        groqModel: settings.groqModel,
        temperature: settings.temperature,
        maxTokens: settings.maxTokens,
        onProgress: (newState) {
          state = newState;
        },
      );

      // Save report
      _ref.read(reportProvider.notifier).setReport(report);
      // Save emails
      _ref.read(emailsProvider.notifier).state = emails;
      
      state = state.copyWith(
        status: AgentStatus.completed,
        message: 'Inbox analysis completed.',
      );
    } catch (e) {
      state = state.copyWith(
        status: AgentStatus.error,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
    }
  }

  void reset() {
    state = AgentState.initial();
  }
}

final agentProvider = StateNotifierProvider<AgentNotifier, AgentState>((ref) {
  return AgentNotifier(ref);
});
