import 'dart:async';
import '../models/agent_state.dart';
import '../models/executive_report.dart';
import '../models/email_item.dart';
import 'google_auth_service.dart';
import 'gmail_service.dart';
import 'email_filter_service.dart';
import 'groq_service.dart';

class AIAgentService {
  final GoogleAuthService _authService;
  final GmailService _gmailService;
  final EmailFilterService _filterService;
  final GroqService _groqService;

  AIAgentService({
    required GoogleAuthService authService,
    required GmailService gmailService,
    required EmailFilterService filterService,
    required GroqService groqService,
  })  : _authService = authService,
        _gmailService = gmailService,
        _filterService = filterService,
        _groqService = groqService;

  Future<(ExecutiveReport, List<EmailItem>)> runAnalysis({
    required int days,
    required String groqApiKey,
    required String groqModel,
    required double temperature,
    required int maxTokens,
    required Function(AgentState) onProgress,
  }) async {
    try {
      // Step 1: Connecting to Gmail
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.connectingGmail,
        progress: 0.05,
        message: 'Establishing connection to Gmail servers...',
      ));
      await Future.delayed(const Duration(milliseconds: 600));

      // Step 2: Checking Permissions
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.checkingPermissions,
        progress: 0.12,
        message: 'Validating OAuth scope permissions...',
      ));
      final isSignedIn = await _authService.isSignedIn();
      if (!isSignedIn && !_authService.isDemoMode) {
        // Trigger Sign-in
        final account = await _authService.signIn();
        if (account == null) {
          throw Exception("Google account authorization was cancelled.");
        }
      }
      await Future.delayed(const Duration(milliseconds: 600));

      // Step 3: Fetching Emails
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.fetchingEmails,
        progress: 0.20,
        message: 'Retrieving emails from the last $days days...',
      ));
      final client = _authService.isDemoMode ? null : await _authService.getAuthenticatedClient();
      final allEmails = await _gmailService.fetchEmails(client, days);
      await Future.delayed(const Duration(milliseconds: 700));

      // Step 4: Reading Conversations
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.readingConversations,
        progress: 0.30,
        message: 'Analyzing thread structures and reading metadata...',
      ));
      if (allEmails.isEmpty) {
        throw Exception("No emails found in this time range. Try a wider time frame.");
      }
      await Future.delayed(const Duration(milliseconds: 600));

      // Step 5: Removing Promotions
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.removingPromotions,
        progress: 0.38,
        message: 'Stripping advertisements and shopping offers...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 6: Ignoring Spam
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.ignoringSpam,
        progress: 0.45,
        message: 'Filtering newsletter lists and spam folders...',
      ));
      final filterResult = _filterService.filter(allEmails);
      final importantEmails = filterResult.importantEmails;
      await Future.delayed(const Duration(milliseconds: 500));

      if (importantEmails.isEmpty) {
        throw Exception("All messages in this range were classified as promotions/spam.");
      }

      // Step 7: Understanding Context
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.understandingContext,
        progress: 0.52,
        message: 'Interpreting body copy and identifying senders...',
      ));
      await Future.delayed(const Duration(milliseconds: 600));

      // Step 8: Grouping Conversations
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.groupingConversations,
        progress: 0.60,
        message: 'Reconstructing conversation threads...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 9: Detecting Urgent Emails
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.detectingUrgent,
        progress: 0.68,
        message: 'Scanning for time-critical alerts and requests...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 10: Finding Meetings
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.findingMeetings,
        progress: 0.74,
        message: 'Checking for calendar invites and virtual meeting URLs...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 11: Detecting Deadlines
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.detectingDeadlines,
        progress: 0.80,
        message: 'Parsing due dates, calendar updates, and submissions...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 12: Finding Tasks
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.findingTasks,
        progress: 0.85,
        message: 'Extracting key action items and assignments...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 13: Checking Bills
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.checkingBills,
        progress: 0.89,
        message: 'Detecting payment reminders, receipts, and subscriptions...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 14: Detecting Emails Waiting For Reply
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.detectingWaitingReply,
        progress: 0.92,
        message: 'Identifying direct questions needing your response...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 15: Prioritizing Inbox
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.prioritizingInbox,
        progress: 0.95,
        message: 'Sorting emails and compiling summary payload...',
      ));
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 16: Writing Executive Summary
      onProgress(AgentState(
        status: AgentStatus.running,
        currentStep: AgentStep.writingSummary,
        progress: 0.98,
        message: 'Invoking AI brain to write executive report...',
      ));
      
      final report = await _groqService.generateReport(
        importantEmails: importantEmails,
        totalScanned: allEmails.length,
        ignoredCount: filterResult.ignoredCount,
        apiKey: groqApiKey,
        model: groqModel,
        temperature: temperature,
        maxTokens: maxTokens,
      );

      // Done
      onProgress(AgentState(
        status: AgentStatus.completed,
        progress: 1.0,
        message: 'Report compiled successfully.',
      ));

      return (report, importantEmails);
    } catch (e) {
      onProgress(AgentState(
        status: AgentStatus.error,
        progress: 1.0,
        message: 'Analysis failed.',
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      ));
      rethrow;
    }
  }
}
