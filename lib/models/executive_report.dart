import 'dart:convert';

class ExecutiveReport {
  final String executiveSummary;
  final List<ReportItem> requiresImmediateAttention;
  final List<ReportItem> meetings;
  final List<ReportItem> deadlines;
  final List<ReportItem> tasksAssigned;
  final List<ReportItem> waitingForMyReply;
  final List<ReportItem> work;
  final List<ReportItem> education;
  final List<ReportItem> billsAndPayments;
  final List<ReportItem> purchases;
  final List<ReportItem> travel;
  final List<ReportItem> personal;
  final List<ReportItem> lowPriority;
  final InboxStats statistics;
  final List<String> recommendedNextActions;
  final List<EmailSummary> emailSummaries;

  ExecutiveReport({
    required this.executiveSummary,
    required this.requiresImmediateAttention,
    required this.meetings,
    required this.deadlines,
    required this.tasksAssigned,
    required this.waitingForMyReply,
    required this.work,
    required this.education,
    required this.billsAndPayments,
    required this.purchases,
    required this.travel,
    required this.personal,
    required this.lowPriority,
    required this.statistics,
    required this.recommendedNextActions,
    required this.emailSummaries,
  });

  factory ExecutiveReport.empty() {
    return ExecutiveReport(
      executiveSummary: '',
      requiresImmediateAttention: [],
      meetings: [],
      deadlines: [],
      tasksAssigned: [],
      waitingForMyReply: [],
      work: [],
      education: [],
      billsAndPayments: [],
      purchases: [],
      travel: [],
      personal: [],
      lowPriority: [],
      statistics: InboxStats.empty(),
      recommendedNextActions: [],
      emailSummaries: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'executiveSummary': executiveSummary,
      'requiresImmediateAttention': requiresImmediateAttention.map((e) => e.toJson()).toList(),
      'meetings': meetings.map((e) => e.toJson()).toList(),
      'deadlines': deadlines.map((e) => e.toJson()).toList(),
      'tasksAssigned': tasksAssigned.map((e) => e.toJson()).toList(),
      'waitingForMyReply': waitingForMyReply.map((e) => e.toJson()).toList(),
      'work': work.map((e) => e.toJson()).toList(),
      'education': education.map((e) => e.toJson()).toList(),
      'billsAndPayments': billsAndPayments.map((e) => e.toJson()).toList(),
      'purchases': purchases.map((e) => e.toJson()).toList(),
      'travel': travel.map((e) => e.toJson()).toList(),
      'personal': personal.map((e) => e.toJson()).toList(),
      'lowPriority': lowPriority.map((e) => e.toJson()).toList(),
      'statistics': statistics.toJson(),
      'recommendedNextActions': recommendedNextActions,
      'emailSummaries': emailSummaries.map((e) => e.toJson()).toList(),
    };
  }

  factory ExecutiveReport.fromJson(Map<String, dynamic> json) {
    List<ReportItem> parseList(dynamic listJson) {
      if (listJson == null) return [];
      if (listJson is List) {
        return listJson.map((e) {
          if (e is Map<String, dynamic>) {
            return ReportItem.fromJson(e);
          } else if (e is String) {
            return ReportItem(title: e, description: '');
          }
          return ReportItem(title: e.toString(), description: '');
        }).toList();
      }
      return [];
    }

    List<EmailSummary> parseSummaries(dynamic summariesJson) {
      if (summariesJson == null) return [];
      if (summariesJson is List) {
        return summariesJson.map((e) {
          if (e is Map<String, dynamic>) {
            return EmailSummary.fromJson(e);
          }
          return EmailSummary(sender: 'Unknown', subject: 'No Subject', summary: e.toString());
        }).toList();
      }
      return [];
    }

    return ExecutiveReport(
      executiveSummary: json['executiveSummary'] ?? '',
      requiresImmediateAttention: parseList(json['requiresImmediateAttention']),
      meetings: parseList(json['meetings']),
      deadlines: parseList(json['deadlines']),
      tasksAssigned: parseList(json['tasksAssigned']),
      waitingForMyReply: parseList(json['waitingForMyReply']),
      work: parseList(json['work']),
      education: parseList(json['education']),
      billsAndPayments: parseList(json['billsAndPayments']),
      purchases: parseList(json['purchases']),
      travel: parseList(json['travel']),
      personal: parseList(json['personal']),
      lowPriority: parseList(json['lowPriority']),
      statistics: json['statistics'] != null
          ? InboxStats.fromJson(json['statistics'])
          : InboxStats.empty(),
      recommendedNextActions: List<String>.from(json['recommendedNextActions'] ?? []),
      emailSummaries: parseSummaries(json['emailSummaries']),
    );
  }

  /// Extremely robust helper to parse report from Groq API output.
  /// If the API responds with structured JSON, it is parsed directly.
  /// If the API wraps it in markdown codeblocks (e.g. ```json ... ```), it strips them.
  /// If it returns a standard markdown format, it uses a fallback parser to build the model.
  factory ExecutiveReport.fromApiResponse(String content) {
    final cleaned = content.trim();
    if (cleaned.startsWith('{') || (cleaned.contains('{') && cleaned.endsWith('}'))) {
      try {
        final start = cleaned.indexOf('{');
        final end = cleaned.lastIndexOf('}') + 1;
        final jsonStr = cleaned.substring(start, end);
        final decoded = jsonDecode(jsonStr);
        return ExecutiveReport.fromJson(decoded);
      } catch (e) {
        print("JSON parse failed, falling back to Markdown parser: $e");
      }
    } else if (cleaned.contains('```json')) {
      try {
        final start = cleaned.indexOf('```json') + 7;
        final end = cleaned.indexOf('```', start);
        final jsonStr = cleaned.substring(start, end).trim();
        final decoded = jsonDecode(jsonStr);
        return ExecutiveReport.fromJson(decoded);
      } catch (e) {
        print("Markdown JSON codeblock parse failed, falling back to Markdown parser: $e");
      }
    }

    return ExecutiveReport.fromMarkdown(content);
  }

  /// Parses traditional markdown headers if LLM refuses to print valid JSON.
  factory ExecutiveReport.fromMarkdown(String markdown) {
    String summary = '';
    List<ReportItem> urgent = [];
    List<ReportItem> meetingsList = [];
    List<ReportItem> deadlinesList = [];
    List<ReportItem> tasks = [];
    List<ReportItem> waitingReply = [];
    List<ReportItem> workList = [];
    List<ReportItem> educationList = [];
    List<ReportItem> bills = [];
    List<ReportItem> purchasesList = [];
    List<ReportItem> travelList = [];
    List<ReportItem> personalList = [];
    List<ReportItem> lowPriorityList = [];
    List<String> nextActions = [];
    InboxStats stats = InboxStats.empty();

    final lines = markdown.split('\n');
    String currentSection = '';
    List<String> currentSectionLines = [];

    void flushSection() {
      final sectionText = currentSectionLines.join('\n').trim();
      if (currentSection == 'summary') {
        summary = sectionText;
      } else if (currentSection == 'urgent') {
        urgent = _parseMarkdownList(sectionText);
      } else if (currentSection == 'meetings') {
        meetingsList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'deadlines') {
        deadlinesList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'tasks') {
        tasks = _parseMarkdownList(sectionText);
      } else if (currentSection == 'reply') {
        waitingReply = _parseMarkdownList(sectionText);
      } else if (currentSection == 'work') {
        workList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'education') {
        educationList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'bills') {
        bills = _parseMarkdownList(sectionText);
      } else if (currentSection == 'purchases') {
        purchasesList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'travel') {
        travelList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'personal') {
        personalList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'low') {
        lowPriorityList = _parseMarkdownList(sectionText);
      } else if (currentSection == 'stats') {
        stats = _parseMarkdownStats(sectionText);
      } else if (currentSection == 'actions') {
        nextActions = _parseMarkdownActions(sectionText);
      }
      currentSectionLines.clear();
    }

    for (var line in lines) {
      final cleanLine = line.trim();
      if (cleanLine.startsWith('# ') || cleanLine.startsWith('## ') || (cleanLine.startsWith('**') && cleanLine.endsWith('**')) || (cleanLine.startsWith('🔥') || cleanLine.startsWith('📅') || cleanLine.startsWith('⏰') || cleanLine.startsWith('✅') || cleanLine.startsWith('📨') || cleanLine.startsWith('💼') || cleanLine.startsWith('🎓') || cleanLine.startsWith('💰') || cleanLine.startsWith('🛒') || cleanLine.startsWith('✈') || cleanLine.startsWith('👤') || cleanLine.startsWith('📰') || cleanLine.startsWith('📊') || cleanLine.startsWith('🎯'))) {
        flushSection();
        final lower = cleanLine.toLowerCase();
        if (lower.contains('summary')) {
          currentSection = 'summary';
        } else if (lower.contains('immediate') || lower.contains('urgent') || lower.contains('attention')) {
          currentSection = 'urgent';
        } else if (lower.contains('meeting')) {
          currentSection = 'meetings';
        } else if (lower.contains('deadline')) {
          currentSection = 'deadlines';
        } else if (lower.contains('task')) {
          currentSection = 'tasks';
        } else if (lower.contains('reply') || lower.contains('waiting')) {
          currentSection = 'reply';
        } else if (lower.contains('work')) {
          currentSection = 'work';
        } else if (lower.contains('education')) {
          currentSection = 'education';
        } else if (lower.contains('bill') || lower.contains('payment')) {
          currentSection = 'bills';
        } else if (lower.contains('purchase') || lower.contains('order')) {
          currentSection = 'purchases';
        } else if (lower.contains('travel')) {
          currentSection = 'travel';
        } else if (lower.contains('personal')) {
          currentSection = 'personal';
        } else if (lower.contains('low') || lower.contains('priority')) {
          currentSection = 'low';
        } else if (lower.contains('stat')) {
          currentSection = 'stats';
        } else if (lower.contains('action') || lower.contains('recommend')) {
          currentSection = 'actions';
        } else {
          currentSection = '';
        }
      } else {
        if (currentSection.isNotEmpty) {
          currentSectionLines.add(line);
        }
      }
    }
    flushSection();

    return ExecutiveReport(
      executiveSummary: summary.isNotEmpty ? summary : 'No summary available.',
      requiresImmediateAttention: urgent,
      meetings: meetingsList,
      deadlines: deadlinesList,
      tasksAssigned: tasks,
      waitingForMyReply: waitingReply,
      work: workList,
      education: educationList,
      billsAndPayments: bills,
      purchases: purchasesList,
      travel: travelList,
      personal: personalList,
      lowPriority: lowPriorityList,
      statistics: stats,
      recommendedNextActions: nextActions.take(5).toList(),
      emailSummaries: [],
    );
  }

  static List<ReportItem> _parseMarkdownList(String text) {
    if (text.isEmpty) return [];
    final items = <ReportItem>[];
    final lines = text.split('\n');
    for (var line in lines) {
      final clean = line.trim();
      if (clean.startsWith('-') || clean.startsWith('*') || RegExp(r'^\d+\.').hasMatch(clean)) {
        final content = clean.replaceFirst(RegExp(r'^[-*\d\.]+\s*'), '').trim();
        if (content.isEmpty) continue;
        if (content.contains(':')) {
          final idx = content.indexOf(':');
          items.add(ReportItem(
            title: content.substring(0, idx).trim(),
            description: content.substring(idx + 1).trim(),
          ));
        } else {
          items.add(ReportItem(title: content, description: ''));
        }
      }
    }
    return items;
  }

  static List<String> _parseMarkdownActions(String text) {
    if (text.isEmpty) return [];
    final items = <String>[];
    final lines = text.split('\n');
    for (var line in lines) {
      final clean = line.trim();
      if (clean.startsWith('-') || clean.startsWith('*') || RegExp(r'^\d+\.').hasMatch(clean)) {
        final content = clean.replaceFirst(RegExp(r'^[-*\d\.]+\s*'), '').trim();
        if (content.isNotEmpty) {
          items.add(content);
        }
      }
    }
    return items;
  }

  static InboxStats _parseMarkdownStats(String text) {
    int scanned = 0;
    int important = 0;
    int ignored = 0;
    int urgent = 0;
    int tasks = 0;
    int meetings = 0;
    int deadlines = 0;
    String avgUrgency = 'Medium';

    final lines = text.split('\n');
    for (var line in lines) {
      final clean = line.toLowerCase();
      final numMatch = RegExp(r'\d+').firstMatch(clean);
      final value = numMatch != null ? int.parse(numMatch.group(0)!) : 0;

      if (clean.contains('scanned')) {
        scanned = value;
      } else if (clean.contains('important')) {
        important = value;
      } else if (clean.contains('ignored')) {
        ignored = value;
      } else if (clean.contains('urgent')) {
        urgent = value;
      } else if (clean.contains('task')) {
        tasks = value;
      } else if (clean.contains('meeting')) {
        meetings = value;
      } else if (clean.contains('deadline')) {
        deadlines = value;
      } else if (clean.contains('urgency') || clean.contains('average')) {
        if (clean.contains('high')) {
          avgUrgency = 'High';
        } else if (clean.contains('low')) {
          avgUrgency = 'Low';
        } else {
          avgUrgency = 'Medium';
        }
      }
    }

    return InboxStats(
      emailsScanned: scanned,
      importantEmails: important,
      ignoredEmails: ignored,
      urgentEmails: urgent,
      tasksFound: tasks,
      meetingsFound: meetings,
      deadlinesFound: deadlines,
      averageResponseUrgency: avgUrgency,
    );
  }
}

class ReportItem {
  final String title;
  final String description;

  ReportItem({required this.title, required this.description});

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
  };

  factory ReportItem.fromJson(Map<String, dynamic> json) {
    return ReportItem(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class InboxStats {
  final int emailsScanned;
  final int importantEmails;
  final int ignoredEmails;
  final int urgentEmails;
  final int tasksFound;
  final int meetingsFound;
  final int deadlinesFound;
  final String averageResponseUrgency;

  InboxStats({
    required this.emailsScanned,
    required this.importantEmails,
    required this.ignoredEmails,
    required this.urgentEmails,
    required this.tasksFound,
    required this.meetingsFound,
    required this.deadlinesFound,
    required this.averageResponseUrgency,
  });

  factory InboxStats.empty() {
    return InboxStats(
      emailsScanned: 0,
      importantEmails: 0,
      ignoredEmails: 0,
      urgentEmails: 0,
      tasksFound: 0,
      meetingsFound: 0,
      deadlinesFound: 0,
      averageResponseUrgency: 'N/A',
    );
  }

  Map<String, dynamic> toJson() => {
    'emailsScanned': emailsScanned,
    'importantEmails': importantEmails,
    'ignoredEmails': ignoredEmails,
    'urgentEmails': urgentEmails,
    'tasksFound': tasksFound,
    'meetingsFound': meetingsFound,
    'deadlinesFound': deadlinesFound,
    'averageResponseUrgency': averageResponseUrgency,
  };

  factory InboxStats.fromJson(Map<String, dynamic> json) {
    return InboxStats(
      emailsScanned: json['emailsScanned'] ?? 0,
      importantEmails: json['importantEmails'] ?? 0,
      ignoredEmails: json['ignoredEmails'] ?? 0,
      urgentEmails: json['urgentEmails'] ?? 0,
      tasksFound: json['tasksFound'] ?? 0,
      meetingsFound: json['meetingsFound'] ?? 0,
      deadlinesFound: json['deadlinesFound'] ?? 0,
      averageResponseUrgency: json['averageResponseUrgency'] ?? 'Medium',
    );
  }
}

class EmailSummary {
  final String sender;
  final String subject;
  final String summary;

  EmailSummary({
    required this.sender,
    required this.subject,
    required this.summary,
  });

  Map<String, dynamic> toJson() => {
    'sender': sender,
    'subject': subject,
    'summary': summary,
  };

  factory EmailSummary.fromJson(Map<String, dynamic> json) {
    return EmailSummary(
      sender: json['sender'] ?? '',
      subject: json['subject'] ?? '',
      summary: json['summary'] ?? '',
    );
  }
}
