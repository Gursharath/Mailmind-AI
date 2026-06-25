import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../models/executive_report.dart';
import '../providers/report_provider.dart';
import '../providers/agent_provider.dart';
import '../services/pdf_export_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/expandable_report_card.dart';

class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key});

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final PDFExportService _pdfService = PDFExportService();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _generateReportText(ExecutiveReport report) {
    final buffer = StringBuffer();
    buffer.writeln("# MailMind AI Agent Executive Report\n");
    buffer.writeln("## Executive Summary\n${report.executiveSummary}\n");

    void addSection(String header, List<ReportItem> items) {
      if (items.isNotEmpty) {
        buffer.writeln("## $header");
        for (var item in items) {
          buffer.writeln("- **${item.title}**: ${item.description}");
        }
        buffer.writeln();
      }
    }

    addSection("🔥 Requires Immediate Attention", report.requiresImmediateAttention);
    addSection("📅 Meetings", report.meetings);
    addSection("⏰ Deadlines", report.deadlines);
    addSection("✅ Tasks Assigned", report.tasksAssigned);
    addSection("📨 Waiting For My Reply", report.waitingForMyReply);
    addSection("💼 Work Updates", report.work);
    addSection("🎓 Education", report.education);
    addSection("💰 Bills & Payments", report.billsAndPayments);
    addSection("🛒 Purchases", report.purchases);
    addSection("✈ Travel", report.travel);
    addSection("👤 Personal", report.personal);
    addSection("📰 Low Priority", report.lowPriority);

    buffer.writeln("## 🎯 Recommended Next Actions");
    for (var i = 0; i < report.recommendedNextActions.length; i++) {
      buffer.writeln("${i + 1}. ${report.recommendedNextActions[i]}");
    }

    return buffer.toString();
  }

  void _copyAll(ExecutiveReport report) {
    final text = _generateReportText(report);
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Entire report copied as Markdown to clipboard.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareReport(ExecutiveReport report) {
    final text = _generateReportText(report);
    Share.share(text, subject: 'MailMind AI Executive Report');
  }

  Future<void> _exportAsPDF(ExecutiveReport report) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Generating PDF, please wait...'),
          duration: Duration(seconds: 1),
        ),
      );
      await _pdfService.exportReport(report);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to export PDF: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(reportProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (report == null) {
      // Fallback: If page hit without report, go back
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/home');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Executive Report'),
        leading: IconButton(
          onPressed: () {
            ref.read(agentProvider.notifier).reset();
            context.go('/home');
          },
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/chat'),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            tooltip: 'Chat with Inbox AI',
          ),
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.tune),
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
                  // Quick actions bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildQuickActionButton(
                        icon: Icons.picture_as_pdf_outlined,
                        label: 'PDF',
                        onTap: () => _exportAsPDF(report),
                      ),
                      _buildQuickActionButton(
                        icon: Icons.copy_all_outlined,
                        label: 'Copy All',
                        onTap: () => _copyAll(report),
                      ),
                      _buildQuickActionButton(
                        icon: Icons.share_outlined,
                        label: 'Share',
                        onTap: () => _shareReport(report),
                      ),
                      _buildQuickActionButton(
                        icon: Icons.refresh_outlined,
                        label: 'Re-Analyze',
                        onTap: () {
                          ref.read(agentProvider.notifier).reset();
                          context.go('/home');
                        },
                      ),
                    ],
                  ).animate().fade(duration: 400.ms).slideY(begin: -0.2),

                  const SizedBox(height: 14),

                  // Search input field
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
                        hintText: 'Search inside AI summary...',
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
                  ).animate().fade(delay: 100.ms, duration: 400.ms),

                  const SizedBox(height: 16),

                  // Report details scroll list
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // 1. Executive Summary Panel
                        if (_searchQuery.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: GlassContainer(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Executive Summary',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.copy, size: 16, color: Colors.grey),
                                        onPressed: () {
                                          Clipboard.setData(ClipboardData(text: report.executiveSummary));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Executive summary copied to clipboard.'),
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    report.executiveSummary,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate().fade(delay: 200.ms).slideY(begin: 0.1),

                        // Email-by-Email Summaries Navigation Card
                        if (_searchQuery.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => context.push('/summaries'),
                              child: GlassContainer(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.summarize_rounded,
                                          color: Theme.of(context).colorScheme.primary,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Email-by-Email Summaries',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Read detailed paragraph summaries of each of the ${report.emailSummaries.length} analyzed emails.',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: Colors.grey.shade400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 16,
                                        color: Colors.grey.shade400,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ).animate().fade(delay: 250.ms).slideY(begin: 0.1),

                        // 2. Expandable Cards for all categories
                        ExpandableReportCard(
                          title: 'Requires Immediate Attention',
                          icon: Icons.local_fire_department,
                          accentColor: Colors.redAccent,
                          items: report.requiresImmediateAttention,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Meetings',
                          icon: Icons.today_rounded,
                          accentColor: Colors.blueAccent,
                          items: report.meetings,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Deadlines',
                          icon: Icons.alarm_rounded,
                          accentColor: Colors.orangeAccent,
                          items: report.deadlines,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Tasks Assigned',
                          icon: Icons.task_alt_rounded,
                          accentColor: Colors.greenAccent,
                          items: report.tasksAssigned,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Waiting For My Reply',
                          icon: Icons.reply_rounded,
                          accentColor: Colors.purpleAccent,
                          items: report.waitingForMyReply,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Work Updates',
                          icon: Icons.business_center_rounded,
                          accentColor: Colors.tealAccent,
                          items: report.work,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Education & Learning',
                          icon: Icons.school_rounded,
                          accentColor: Colors.indigoAccent,
                          items: report.education,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Bills & Payments',
                          icon: Icons.credit_card_rounded,
                          accentColor: Colors.amberAccent,
                          items: report.billsAndPayments,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Purchases & Deliveries',
                          icon: Icons.shopping_bag_rounded,
                          accentColor: Colors.pinkAccent,
                          items: report.purchases,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Travel Bookings',
                          icon: Icons.flight_takeoff_rounded,
                          accentColor: Colors.cyanAccent,
                          items: report.travel,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Personal Updates',
                          icon: Icons.person_outline_rounded,
                          accentColor: Colors.lightGreenAccent,
                          items: report.personal,
                          searchQuery: _searchQuery,
                        ),
                        ExpandableReportCard(
                          title: 'Low Priority Items',
                          icon: Icons.low_priority_rounded,
                          accentColor: Colors.blueGrey,
                          items: report.lowPriority,
                          searchQuery: _searchQuery,
                        ),

                        // 3. Recommended Next Actions
                        if (_searchQuery.isEmpty) ...[
                          const SizedBox(height: 8),
                          _buildRecommendedActionsCard(report),
                          const SizedBox(height: 16),
                        ],

                        // 4. Statistics Panel
                        if (_searchQuery.isEmpty) ...[
                          _buildStatisticsPanel(report, isDark),
                          const SizedBox(height: 32),
                        ],
                      ],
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

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08),
              ),
            ),
            child: Icon(icon, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedActionsCard(ExecutiveReport report) {
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.assistant_navigation, color: Colors.cyanAccent),
              SizedBox(width: 10),
              Text(
                'Recommended Next Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: report.recommendedNextActions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final action = report.recommendedNextActions[index];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      action,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    ).animate().fade(delay: 350.ms).slideY(begin: 0.1);
  }

  Widget _buildStatisticsPanel(ExecutiveReport report, bool isDark) {
    final stats = report.statistics;
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart_outlined, color: Colors.amberAccent),
              SizedBox(width: 10),
              Text(
                'Inbox Statistics',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              _buildStatTile('Scanned', stats.emailsScanned.toString(), isDark),
              _buildStatTile('Important', stats.importantEmails.toString(), isDark),
              _buildStatTile('Ignored', stats.ignoredEmails.toString(), isDark),
              _buildStatTile('Urgent', stats.urgentEmails.toString(), isDark),
              _buildStatTile('Tasks Found', stats.tasksFound.toString(), isDark),
              _buildStatTile('Meetings', stats.meetingsFound.toString(), isDark),
              _buildStatTile('Deadlines', stats.deadlinesFound.toString(), isDark),
              _buildStatTile('Urgency', stats.averageResponseUrgency, isDark),
            ],
          ),
        ],
      ),
    ).animate().fade(delay: 450.ms).slideY(begin: 0.1);
  }

  Widget _buildStatTile(String label, String value, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
