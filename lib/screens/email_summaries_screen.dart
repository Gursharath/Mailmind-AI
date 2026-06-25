import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../models/executive_report.dart';
import '../providers/report_provider.dart';
import '../widgets/glass_container.dart';

class EmailSummariesScreen extends ConsumerStatefulWidget {
  const EmailSummariesScreen({super.key});

  @override
  ConsumerState<EmailSummariesScreen> createState() => _EmailSummariesScreenState();
}

class _EmailSummariesScreenState extends ConsumerState<EmailSummariesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copySummary(EmailSummary item) {
    final text = 'From: ${item.sender}\nSubject: ${item.subject}\n\nSummary:\n${item.summary}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Summary of email from "${item.sender}" copied to clipboard.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareSummary(EmailSummary item) {
    final text = 'From: ${item.sender}\nSubject: ${item.subject}\n\nSummary:\n${item.summary}';
    Share.share(text, subject: 'MailMind AI: Email Summary');
  }

  Color _getAvatarColor(String sender) {
    // Generate a consistent color based on sender name hash
    final hash = sender.hashCode;
    final colors = [
      Colors.blueAccent,
      Colors.tealAccent,
      Colors.indigoAccent,
      Colors.purpleAccent,
      Colors.orangeAccent,
      Colors.pinkAccent,
      Colors.cyanAccent,
      Colors.lightGreenAccent,
    ];
    return colors[hash.abs() % colors.length];
  }

  String _getInitials(String sender) {
    if (sender.isEmpty) return '?';
    // Handle formats like "Sarah Jenkins <sarah@acme.com>"
    var cleanName = sender;
    if (sender.contains('<')) {
      cleanName = sender.substring(0, sender.indexOf('<')).trim();
    }
    final parts = cleanName.split(' ');
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(reportProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (report == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/home');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final filteredSummaries = report.emailSummaries.where((item) {
      final query = _searchQuery.toLowerCase();
      return item.sender.toLowerCase().contains(query) ||
          item.subject.toLowerCase().contains(query) ||
          item.summary.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Summaries'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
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
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.04),
                    blurRadius: 90,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(fontSize: 14.5),
                      decoration: InputDecoration(
                        hintText: 'Search summaries, senders, or subjects...',
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                      },
                    ),
                  ).animate().fade(duration: 300.ms),
                  const SizedBox(height: 16),
                  
                  // Summary count and context text
                  Padding(
                    padding: const EdgeInsets.only(left: 4.0, bottom: 12.0),
                    child: Text(
                      _searchQuery.isEmpty
                          ? 'Showing all ${filteredSummaries.length} email summaries'
                          : 'Found ${filteredSummaries.length} matches for "$_searchQuery"',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ).animate().fade(delay: 100.ms, duration: 300.ms),

                  // List of email summaries
                  Expanded(
                    child: filteredSummaries.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 64,
                                  color: Colors.grey.withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No email summaries match your search.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: filteredSummaries.length,
                            itemBuilder: (context, index) {
                              final item = filteredSummaries[index];
                              final avatarColor = _getAvatarColor(item.sender);
                              final initials = _getInitials(item.sender);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: GlassContainer(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Card Header (Sender info)
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: avatarColor.withOpacity(0.15),
                                            radius: 20,
                                            child: Text(
                                              initials,
                                              style: TextStyle(
                                                color: avatarColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.sender,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.subject.isEmpty ? '(No Subject)' : item.subject,
                                                  style: TextStyle(
                                                    color: Colors.grey.shade400,
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      const Divider(height: 1, color: Colors.white10),
                                      const SizedBox(height: 12),
                                      
                                      // Summary Paragraph
                                      Text(
                                        item.summary,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.55,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      
                                      // Actions Row
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.copy_outlined, size: 18),
                                            tooltip: 'Copy Summary',
                                            onPressed: () => _copySummary(item),
                                            color: Colors.grey.shade400,
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: const Icon(Icons.share_outlined, size: 18),
                                            tooltip: 'Share Summary',
                                            onPressed: () => _shareSummary(item),
                                            color: Colors.grey.shade400,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ).animate().fade(
                                    delay: (index * 50).ms,
                                    duration: 400.ms,
                                  ).slideY(
                                    begin: 0.15,
                                    curve: Curves.easeOutCubic,
                                  );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
