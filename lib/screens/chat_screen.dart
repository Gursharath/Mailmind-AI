import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../providers/chat_provider.dart';
import '../providers/emails_provider.dart';
import '../widgets/glass_container.dart';

class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({super.key});

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    ref.read(chatProvider.notifier).sendMessage(text);
    _messageController.clear();
    _scrollToBottom();
  }

  Widget _buildRichText(String text, bool isUser) {
    final lines = text.split('\n');
    final children = <Widget>[];

    for (var line in lines) {
      if (line.trim().isEmpty) {
        children.add(const SizedBox(height: 6));
        continue;
      }

      final isBullet = line.trim().startsWith('-') || line.trim().startsWith('*');
      final isNumbered = RegExp(r'^\d+\.').hasMatch(line.trim());
      var cleanLine = line.trim();
      
      if (isBullet) {
        cleanLine = cleanLine.replaceFirst(RegExp(r'^[-*]\s*'), '');
      } else if (isNumbered) {
        cleanLine = cleanLine.replaceFirst(RegExp(r'^\d+\.\s*'), '');
      }

      final spans = <TextSpan>[];
      final regex = RegExp(r'\*\*(.*?)\*\*');
      var start = 0;
      
      for (final match in regex.allMatches(cleanLine)) {
        if (match.start > start) {
          spans.add(TextSpan(text: cleanLine.substring(start, match.start)));
        }
        spans.add(TextSpan(
          text: match.group(1),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
        start = match.end;
      }
      
      if (start < cleanLine.length) {
        spans.add(TextSpan(text: cleanLine.substring(start)));
      }

      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isBullet)
                Padding(
                  padding: const EdgeInsets.only(top: 7.0, right: 8.0, left: 4.0),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isUser ? Colors.white70 : Colors.tealAccent,
                    ),
                  ),
                )
              else if (isNumbered)
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: Text(
                    '${line.trim().substring(0, line.trim().indexOf('.') + 1)} ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isUser ? Colors.white70 : Colors.tealAccent,
                      fontSize: 14,
                    ),
                  ),
                ),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: spans,
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.white.withOpacity(0.95),
                      fontSize: 14.5,
                      height: 1.5,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final emailCount = ref.watch(emailsProvider).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Trigger auto-scroll when thinking updates or messages arrive
    ref.listen(chatProvider, (_, __) => _scrollToBottom());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox AI Chat'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          if (chatState.messages.isNotEmpty)
            IconButton(
              onPressed: () {
                ref.read(chatProvider.notifier).clearChat();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Chat history cleared.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Clear Chat',
            ),
        ],
      ),
      body: Stack(
        children: [
          // Background soft gradient
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.03),
                    blurRadius: 90,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top context count banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: GlassContainer(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.psychology_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'AI Context: Reading $emailCount scanned emails from your active analysis window.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fade(duration: 300.ms),

                // Chat Messages List
                Expanded(
                  child: chatState.messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 40,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ).animate().scale(delay: 100.ms, duration: 400.ms, curve: Curves.easeOutBack),
                                const SizedBox(height: 20),
                                const Text(
                                  'Ask Anything About Your Inbox',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Search for specific senders, summarize threads, extract dates, or find billing transactions. Try asking "Summarize Sarah\'s email" or "Do I have any flights?".',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.grey.shade400,
                                    height: 1.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          physics: const BouncingScrollPhysics(),
                          itemCount: chatState.messages.length,
                          itemBuilder: (context, index) {
                            final msg = chatState.messages[index];
                            final isUser = msg.role == 'user';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: Row(
                                mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!isUser) ...[
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.smart_toy_outlined,
                                        size: 16,
                                        color: Colors.tealAccent,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                                      decoration: BoxDecoration(
                                        color: isUser
                                            ? Theme.of(context).colorScheme.primary.withOpacity(0.18)
                                            : isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
                                        borderRadius: BorderRadius.only(
                                          topLeft: const Radius.circular(16),
                                          topRight: const Radius.circular(16),
                                          bottomLeft: Radius.circular(isUser ? 16 : 4),
                                          bottomRight: Radius.circular(isUser ? 4 : 16),
                                        ),
                                        border: Border.all(
                                          color: isUser
                                              ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                                              : isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                                        ),
                                      ),
                                      child: _buildRichText(msg.content, isUser),
                                    ),
                                  ),
                                  if (isUser) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.person_outline_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ).animate().fade(duration: 300.ms).slideY(begin: 0.1, curve: Curves.easeOut);
                          },
                        ),
                ),

                // Error feedback
                if (chatState.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              chatState.errorMessage!,
                              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().shake(),

                // Thinking / Loading State
                if (chatState.isThinking)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.smart_toy_outlined,
                            size: 16,
                            color: Colors.tealAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(4),
                                bottomRight: Radius.circular(16),
                              ),
                              border: Border.all(
                                color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Reading inbox details...',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.grey.shade400,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fade(duration: 200.ms),

                // Bottom text input box
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                      ),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 14),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            style: const TextStyle(fontSize: 14.5),
                            decoration: const InputDecoration(
                              hintText: 'Ask about bills, deadlines, or Sarah...',
                              hintStyle: TextStyle(color: Colors.grey, fontSize: 13.5),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14),
                            ),
                            onSubmitted: (_) => _sendMessage(),
                            enabled: !chatState.isThinking,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.send_rounded,
                            color: chatState.isThinking
                                ? Colors.grey
                                : Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                          onPressed: chatState.isThinking ? null : _sendMessage,
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
