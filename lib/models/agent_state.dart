enum AgentStep {
  connectingGmail('Connecting to Gmail'),
  checkingPermissions('Checking Permissions'),
  fetchingEmails('Fetching Emails'),
  readingConversations('Reading Conversations'),
  removingPromotions('Removing Promotions'),
  ignoringSpam('Ignoring Spam'),
  understandingContext('Understanding Context'),
  groupingConversations('Grouping Conversations'),
  detectingUrgent('Detecting Urgent Emails'),
  findingMeetings('Finding Meetings'),
  detectingDeadlines('Detecting Deadlines'),
  findingTasks('Finding Tasks'),
  checkingBills('Checking Bills'),
  detectingWaitingReply('Detecting Emails Waiting For Reply'),
  prioritizingInbox('Prioritizing Inbox'),
  writingSummary('Writing Executive Summary');

  final String description;
  const AgentStep(this.description);
}

enum AgentStatus { idle, running, completed, error }

class AgentState {
  final AgentStatus status;
  final AgentStep? currentStep;
  final double progress; // 0.0 to 1.0
  final String message;
  final String? errorMessage;

  AgentState({
    required this.status,
    this.currentStep,
    required this.progress,
    required this.message,
    this.errorMessage,
  });

  factory AgentState.initial() {
    return AgentState(
      status: AgentStatus.idle,
      currentStep: null,
      progress: 0.0,
      message: 'Ready to analyze inbox.',
    );
  }

  AgentState copyWith({
    AgentStatus? status,
    AgentStep? currentStep,
    double? progress,
    String? message,
    String? errorMessage,
  }) {
    return AgentState(
      status: status ?? this.status,
      currentStep: currentStep ?? this.currentStep,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
