import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_provider.dart';
import 'emails_provider.dart';
import 'agent_provider.dart';

class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;

  ChatMessage({required this.role, required this.content});

  Map<String, String> toJson() => {
    'role': role,
    'content': content,
  };
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isThinking;
  final String? errorMessage;

  ChatState({
    required this.messages,
    required this.isThinking,
    this.errorMessage,
  });

  factory ChatState.initial() => ChatState(
    messages: [],
    isThinking: false,
  );

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isThinking,
    String? errorMessage,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isThinking: isThinking ?? this.isThinking,
      errorMessage: errorMessage,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;

  ChatNotifier(this._ref) : super(ChatState.initial());

  Future<void> sendMessage(String query) async {
    if (query.trim().isEmpty) return;

    final userMsg = ChatMessage(role: 'user', content: query);
    
    // Add user message to history and set thinking state
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isThinking: true,
      errorMessage: null,
    );

    try {
      final emails = _ref.read(emailsProvider);
      final groq = _ref.read(groqServiceProvider);
      final settings = _ref.read(settingsProvider);

      // Convert history except the very last message since it's passed separately as userMessage
      final historyList = state.messages
          .take(state.messages.length - 1)
          .map((m) => m.toJson())
          .toList();

      final response = await groq.chatCompletion(
        emails: emails,
        chatHistory: historyList,
        userMessage: query,
        apiKey: settings.groqApiKey,
        model: settings.groqModel,
        temperature: settings.temperature,
        maxTokens: settings.maxTokens,
      );

      final assistantMsg = ChatMessage(role: 'assistant', content: response);
      state = state.copyWith(
        messages: [...state.messages, assistantMsg],
        isThinking: false,
      );
    } catch (e) {
      state = state.copyWith(
        isThinking: false,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
    }
  }

  void clearChat() {
    state = ChatState.initial();
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});
