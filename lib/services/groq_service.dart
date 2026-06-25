import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/email_item.dart';
import '../models/executive_report.dart';

class GroqServiceException implements Exception {
  final String message;
  final int? statusCode;

  GroqServiceException(this.message, {this.statusCode});

  @override
  String toString() => 'GroqServiceException: $message (Status: $statusCode)';
}

class GroqService {
  final Dio _dio;

  GroqService()
      : _dio = Dio(BaseOptions(
          baseUrl: 'https://api.groq.com/v1',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        ));

  /// Generates the Executive Report using Groq API.
  Future<ExecutiveReport> generateReport({
    required List<EmailItem> importantEmails,
    required int totalScanned,
    required int ignoredCount,
    required String apiKey,
    required String model,
    required double temperature,
    required int maxTokens,
  }) async {
    // If API key is empty or looks like a placeholder, return a high-quality simulated report
    if (apiKey.isEmpty || apiKey == 'YOUR_GROQ_API_KEY' || apiKey.startsWith('demo')) {
      await Future.delayed(const Duration(seconds: 4)); // Simulate network latency
      return _generateSimulatedReport(importantEmails, totalScanned, ignoredCount);
    }

    final emailsJson = importantEmails.map((e) => {
      'id': e.id,
      'from': e.from,
      'subject': e.subject,
      'date': e.date.toIso8601String(),
      'snippet': e.snippet,
      'body': e.body.length > 800 ? '${e.body.substring(0, 800)}... [truncated]' : e.body,
    }).toList();

    final systemPrompt = '''
You are an Executive AI Assistant. Your job is to understand my inbox.
Do NOT summarize every email. Instead think like a Chief of Staff.
Read all emails, group conversations, detect urgency, hidden action items, deadlines, meetings, bills, purchases, travel, work, education, personal discussions.

Format the output strictly as a JSON object with the following fields:
{
  "executiveSummary": "Start by stating exactly how many emails were received/scanned in the analyzed time range and how many were ignored as clutter (e.g., 'In the last 24 hours, you received X emails, with Y filtered out as promotional or newsletters. Here is a summary of each of the important emails:'). Then, write a bulleted list containing a clear 1-sentence summary of EVERY SINGLE important email analyzed, with no exceptions or groupings. You MUST provide exactly one bullet point per email (e.g. '- From [Sender]: [Summary of request/update]'). If there are 8 important emails, there must be exactly 8 bullet points in this list. You must list and summarize every email here, even if you also categorize it under other sections below (like Meetings, Tasks, Work, or Travel). Do not omit any email.",
  "requiresImmediateAttention": [{"title": "Email Subject / Sender", "description": "Action details and urgency reasons"}],
  "meetings": [{"title": "Meeting details", "description": "Attendees, time, link"}],
  "deadlines": [{"title": "Deadline detail", "description": "Date, description"}],
  "tasksAssigned": [{"title": "Task description", "description": "Context, checklist"}],
  "waitingForMyReply": [{"title": "Email / Sender", "description": "Query description needing response"}],
  "work": [{"title": "Work project name", "description": "Update description"}],
  "education": [{"title": "Course / Assignment", "description": "Learning updates"}],
  "billsAndPayments": [{"title": "Invoice / Sub", "description": "Due dates, amount"}],
  "purchases": [{"title": "Order / Package", "description": "Shipping status"}],
  "travel": [{"title": "Flight / Reservation", "description": "Time, code, hotel details"}],
  "personal": [{"title": "Sender", "description": "Details"}],
  "lowPriority": [{"title": "Summary", "description": "Details"}],
  "statistics": {
    "emailsScanned": $totalScanned,
    "importantEmails": ${importantEmails.length},
    "ignoredEmails": $ignoredCount,
    "urgentEmails": 0,
    "tasksFound": 0,
    "meetingsFound": 0,
    "deadlinesFound": 0,
    "averageResponseUrgency": "Medium"
  },
  "recommendedNextActions": [
    "Action 1 (highest priority)",
    "Action 2",
    "Action 3",
    "Action 4",
    "Action 5 (lowest priority)"
  ],
  "emailSummaries": [
    {
      "sender": "Sender name/email address",
      "subject": "Email subject",
      "summary": "Detailed 1-paragraph summary of this specific email. Explain the context, key request, and response actions. Do not use bullet points here; make it a coherent paragraph."
    }
  ]
}

Make sure "statistics.urgentEmails", "statistics.tasksFound", "statistics.meetingsFound", and "statistics.deadlinesFound" are calculated accurately based on the sections you fill. "averageResponseUrgency" should be "High", "Medium", or "Low".
"recommendedNextActions" must contain EXACTLY 5 action items ranked from highest to lowest priority.
"emailSummaries" MUST contain an array of objects, one for each and every important email analyzed. Every email MUST have its own object in this list containing its sender, subject, and a detailed 1-paragraph summary. Do not omit any email.
If there are no items for a section, return an empty array [] for that section.
Do not wrap your output in anything other than the raw JSON object. Do not include standard markdown formatting.
''';

    final userPrompt = 'Here are my emails to analyze:\n\n${jsonEncode(emailsJson)}';

    try {
      final response = await _dio.post(
        'https://api.groq.com/openai/v1/chat/completions',
        data: {
          'model': model,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userPrompt}
          ],
          'temperature': temperature,
          'max_tokens': maxTokens,
          'response_format': {'type': 'json_object'},
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
      );

      final choice = response.data['choices']?[0];
      final content = choice['message']?['content'];
      if (content == null || content.toString().isEmpty) {
        throw GroqServiceException("Empty response received from Groq API.");
      }

      return ExecutiveReport.fromApiResponse(content.toString());
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      String errMsg = 'Failed to connect to Groq API.';
      if (status == 401) {
        errMsg = 'Invalid Groq API Key. Please check your settings.';
      } else if (status == 429) {
        errMsg = 'Groq API rate limit reached. Please try again later.';
      } else if (e.response?.data != null && e.response!.data is Map) {
        final apiErr = e.response!.data['error']?['message'];
        if (apiErr != null) errMsg = apiErr;
      }
      throw GroqServiceException(errMsg, statusCode: status);
    } catch (e) {
      throw GroqServiceException('Failed to analyze emails: ${e.toString()}');
    }
  }

  /// Generates a high quality report for Demo/Simulator mode based on mock emails
  ExecutiveReport _generateSimulatedReport(List<EmailItem> emails, int totalScanned, int ignored) {
    int tasksCount = 3;
    int meetingsCount = 2;
    int deadlinesCount = 2;
    int urgentCount = 1;

    return ExecutiveReport(
      executiveSummary: 'Your inbox contains a mix of critical product deadlines, academic updates, and AWS hosting alerts. Sarah Jenkins requires immediate input on the Q3 product strategy review deck, specifically regarding the engineering scale-up budget on slide 14, which is due tomorrow noon. On the research front, David K. left feedback on your deep reinforcement learning chapter, suggesting a sync on Monday to finalize the Stanford draft due on July 2nd. AWS budget spend has crossed 80%, recommending a check on database and EC2 clusters. There are also travel bookings for JFK-SFO flights coming up on Sunday.',
      requiresImmediateAttention: [
        ReportItem(
          title: 'Sarah Jenkins (VP of Product)',
          description: 'Q3 Product Strategy budget feedback needed for slide 14 by tomorrow noon to submit to the board.',
        ),
      ],
      meetings: [
        ReportItem(
          title: 'Board Prep Synchronisation',
          description: 'Friday, Jun 26, 2:00 PM - 2:30 PM (EST) with Sarah Jenkins.',
        ),
        ReportItem(
          title: 'Stanford Research Sync with David K.',
          description: 'Monday, Jun 29, 10:00 AM (PST) via Zoom (https://zoom.us/j/9128381222).',
        ),
      ],
      deadlines: [
        ReportItem(
          title: 'Acme Board submission deadline',
          description: 'Submit finalized Q3 Product deck by tomorrow (Friday) noon.',
        ),
        ReportItem(
          title: 'Stanford Research Paper Draft submission',
          description: 'Final submission deadline is July 2nd.',
        ),
      ],
      tasksAssigned: [
        ReportItem(
          title: 'Review Slide 14 on Acme deck',
          description: 'Check budget allocations for engineering scale-up.',
        ),
        ReportItem(
          title: 'Review David\'s comments',
          description: 'Check Google Doc annotations on hyperparameter tuning.',
        ),
        ReportItem(
          title: 'Check AWS Billing Dashboard',
          description: 'Investigate EC2/RDS cluster overspend (currently \$812.40).',
        ),
      ],
      waitingForMyReply: [
        ReportItem(
          title: 'Sarah Jenkins',
          description: 'Reschedule sync request (proposing Friday at 2:00 PM EST).',
        ),
        ReportItem(
          title: 'David K.',
          description: 'Confirm Monday 10:00 AM PST Zoom meeting request.',
        ),
      ],
      work: [
        ReportItem(
          title: 'Acme Q3 Product Deck',
          description: 'Deck uploaded to shared drive, awaiting final partner revisions.',
        ),
      ],
      education: [
        ReportItem(
          title: 'Stanford AI Research Project',
          description: 'Drafting text on Deep Reinforcement Learning with David.',
        ),
      ],
      billsAndPayments: [
        ReportItem(
          title: 'Stripe Invoice #19283 (MailMind Premium)',
          description: '\$149.00 USD processed successfully on Jun 25.',
        ),
        ReportItem(
          title: 'AWS Budget Alert',
          description: 'Actual spend of \$812.40 has exceeded the 80% threshold.',
        ),
      ],
      purchases: [],
      travel: [
        ReportItem(
          title: 'Delta Flight DL142 (JFK to SFO)',
          description: 'Sunday, Jun 28. Departure: 8:30 AM, Confirmation: DL9182. Seat 12C.',
        ),
      ],
      personal: [],
      lowPriority: [
        ReportItem(
          title: 'Netflix Premium Subscription Renewal',
          description: '\$22.99 billed on June 23 (Visa *9876).',
        ),
      ],
      statistics: InboxStats(
        emailsScanned: totalScanned,
        importantEmails: emails.length,
        ignoredEmails: ignored,
        urgentEmails: urgentCount,
        tasksFound: tasksCount,
        meetingsFound: meetingsCount,
        deadlinesFound: deadlinesCount,
        averageResponseUrgency: 'High',
      ),
      recommendedNextActions: [
        'Open Sarah Jenkins\' Q3 Strategy deck and edit slide 14 with budget calculations.',
        'Accept the Google Calendar invitation for Board Prep Sync on Friday at 2:00 PM EST.',
        'Review David\'s comments on the Stanford research paper draft in Google Docs.',
        'Log into AWS console and review EC2 instances to reduce the current spend of \$812.40.',
        'Confirm the Monday research call with David K. and check-in to Delta Flight DL142.',
      ],
      emailSummaries: emails.map((e) => EmailSummary(
        sender: e.from,
        subject: e.subject,
        summary: _generateSimulatedParagraphSummary(e.from, e.subject, e.snippet),
      )).toList(),
    );
  }

  static String _generateSimulatedParagraphSummary(String from, String subject, String snippet) {
    final lowerFrom = from.toLowerCase();
    final lowerSub = subject.toLowerCase();
    final lowerSnip = snippet.toLowerCase();
    if (lowerFrom.contains('sarah')) {
      return 'Sarah Jenkins (VP of Product) reached out regarding the Q3 Product Strategy deck. She is asking for immediate feedback on the budget scaling details in slide 14. This feedback is critical as she needs to finalize and compile the slides for the board meeting preparation call by tomorrow noon.';
    } else if (lowerFrom.contains('david') || lowerSub.contains('stanford')) {
      return 'David K. from Stanford University sent comments on your draft of the deep reinforcement learning research chapter. He suggested scheduling a synchronization meeting on Zoom for Monday morning at 10:00 AM PST to address the review items and finalize the draft before the July 2nd submission deadline.';
    } else if (lowerFrom.contains('aws') || lowerSub.contains('aws') || lowerSnip.contains('aws')) {
      return 'Amazon Web Services (AWS) sent a billing alert indicating that your monthly consumption has crossed 80% of your configured budget threshold. The current spend is \$812.40. The notification recommends checking active EC2 and RDS clusters to ensure cost control and optimize resource usage.';
    } else if (lowerFrom.contains('delta') || lowerSub.contains('delta') || lowerSub.contains('flight')) {
      return 'Delta Air Lines confirmed your upcoming flight DL142 from JFK to SFO departing on Sunday at 8:30 AM. The reservation code is DL9182. You have been assigned seat 12C in the comfort cabin. Check-in is available 24 hours prior to departure.';
    } else if (lowerFrom.contains('stripe') || lowerSub.contains('stripe') || lowerSub.contains('invoice')) {
      return 'Stripe sent a receipt confirming that payment of \$149.00 USD for your MailMind Premium subscription was processed successfully. The invoice reference is #19283 and the transaction was billed to your primary card ending in 9876.';
    } else if (lowerFrom.contains('netflix')) {
      return 'Netflix sent a notification confirming that your monthly Premium subscription renewal fee of \$22.99 was successfully charged to your Visa card ending in 9876. Access to the standard 4K streaming services has been extended for the next billing cycle.';
    }
    return 'This email from $from with the subject "$subject" contains information regarding "$snippet". The main thread details show updates regarding the subject and outline action points or updates for the user to follow up on.';
  }

  /// Runs a chat query over the parsed Email list.
  Future<String> chatCompletion({
    required List<EmailItem> emails,
    required List<Map<String, String>> chatHistory,
    required String userMessage,
    required String apiKey,
    required String model,
    required double temperature,
    required int maxTokens,
  }) async {
    // If API key is empty/demo mode, return simulated chat response
    if (apiKey.isEmpty || apiKey == 'YOUR_GROQ_API_KEY' || apiKey.startsWith('demo')) {
      await Future.delayed(const Duration(seconds: 1)); // Simulate network latency
      return _generateSimulatedChatResponse(userMessage);
    }

    final emailsJson = emails.map((e) => {
      'from': e.from,
      'subject': e.subject,
      'date': e.date.toIso8601String(),
      'snippet': e.snippet,
      'body': e.body.length > 500 ? '${e.body.substring(0, 500)}... [truncated]' : e.body,
    }).toList();

    final systemPrompt = '''
You are MailMind AI Chat Assistant, a highly capable Executive AI Chief of Staff.
You have read access to the user's analyzed inbox emails.
Below is the list of emails you can search, analyze, and discuss:
${jsonEncode(emailsJson)}

Your goal is to help the user search, extract, synthesize, and answer questions about their emails.
- Answer questions based on the provided email context.
- Be precise, professional, and clear.
- If the user asks about emails not in the list, politely inform them you only have access to the emails from the selected timeframe.
- If no emails are in the list, explain that no emails were found in the selected timeframe.
- Use clean Markdown syntax to format your response. Use bolding, bullet points, or lists where helpful to make the output easy to read on mobile screens.
''';

    final messages = [
      {'role': 'system', 'content': systemPrompt},
      ...chatHistory,
      {'role': 'user', 'content': userMessage},
    ];

    try {
      final response = await _dio.post(
        'https://api.groq.com/openai/v1/chat/completions',
        data: {
          'model': model,
          'messages': messages,
          'temperature': temperature,
          'max_tokens': maxTokens,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
      );

      final choice = response.data['choices']?[0];
      final content = choice['message']?['content'];
      if (content == null || content.toString().isEmpty) {
        throw GroqServiceException("Empty response received from Groq API.");
      }

      return content.toString();
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      String errMsg = 'Failed to connect to Groq API.';
      if (status == 401) {
        errMsg = 'Invalid Groq API Key. Please check your settings.';
      } else if (status == 429) {
        errMsg = 'Groq API rate limit reached. Please try again later.';
      } else if (e.response?.data != null && e.response!.data is Map) {
        final apiErr = e.response!.data['error']?['message'];
        if (apiErr != null) errMsg = apiErr;
      }
      throw GroqServiceException(errMsg, statusCode: status);
    } catch (e) {
      throw GroqServiceException('Failed to process chat: ${e.toString()}');
    }
  }

  /// Generates a realistic simulated response for the demo mode.
  String _generateSimulatedChatResponse(String query) {
    final lower = query.toLowerCase();
    
    if (lower.contains('sarah') || lower.contains('vp') || lower.contains('product') || lower.contains('slide')) {
      return '**Sarah Jenkins** (VP of Product) sent an email regarding the **Q3 Product Strategy**. Here are the key details:\n\n'
             '- **Request**: Feedback on the engineering scale-up budget details on **Slide 14**.\n'
             '- **Urgency**: Critical. She needs the feedback by **tomorrow (Friday) noon** to compile the deck for the Board Prep Synchronisation call at 2:00 PM EST.\n'
             '- **Context**: The partner revisions are pending this check to submit the final Acme board deck.';
    }
    
    if (lower.contains('david') || lower.contains('stanford') || lower.contains('research') || lower.contains('sync') || lower.contains('paper')) {
      return '**David K.** from **Stanford University** left feedback on your research paper draft, specifically the chapter on **Deep Reinforcement Learning**.\n\n'
             '- **Comments**: He annotated sections in Google Docs regarding hyperparameter tuning and model efficiency.\n'
             '- **Meeting Request**: Proposed a synchronization Zoom call on **Monday morning at 10:00 AM PST** to review the annotations.\n'
             '- **Deadline**: The final draft is due for submission on **July 2nd**.';
    }

    if (lower.contains('aws') || lower.contains('amazon') || lower.contains('billing') || lower.contains('budget') || lower.contains('spend')) {
      return 'You received an **AWS Budget Alert** alert stating that actual consumption has crossed **80%** of your monthly limit.\n\n'
             '- **Current Cost**: **\$812.40 USD**.\n'
             '- **Recommendations**: Check your active EC2 clusters, RDS databases, or any unused test instances to optimize running costs. There is a recommended action item in your dashboard to log into the AWS billing panel.';
    }

    if (lower.contains('stripe') || lower.contains('invoice') || lower.contains('mailmind') || lower.contains('receipt') || lower.contains('pay')) {
      return 'Yes, **Stripe** sent a billing confirmation receipt:\n\n'
             '- **Product**: MailMind Premium Subscription.\n'
             '- **Amount**: **\$149.00 USD**.\n'
             '- **Date**: Billed successfully on **June 25**.\n'
             '- **Card details**: Billed to your primary Visa card ending in **9876** (Invoice ref #19283).';
    }

    if (lower.contains('delta') || lower.contains('flight') || lower.contains('jfk') || lower.contains('sfo') || lower.contains('trip') || lower.contains('travel')) {
      return 'You have a flight confirmation from **Delta Air Lines**:\n\n'
             '- **Flight**: DL142 (Non-stop from JFK to SFO).\n'
             '- **Departure**: **Sunday, Jun 28 at 8:30 AM**.\n'
             '- **Confirmation Code**: **DL9182**.\n'
             '- **Seat**: **12C** (Comfort Cabin).\n'
             '- **Action Item**: Check-in online opens 24 hours prior to departure.';
    }

    if (lower.contains('netflix')) {
      return 'Your **Netflix Premium Subscription** was successfully renewed for **\$22.99** on **June 23**, charged to your Visa card ending in **9876**. This is categorized as a low priority item.';
    }

    if (lower.contains('summar') || lower.contains('list') || lower.contains('all') || lower.contains('emails')) {
      return 'Here is a quick directory of the emails analyzed in this timeframe:\n\n'
             '1. **Sarah Jenkins** - Acme Q3 Product Strategy Review feedback (Urgent, due tomorrow noon).\n'
             '2. **David K. (Stanford)** - Feedback on Deep Reinforcement Learning draft (Sync Monday 10am).\n'
             '3. **AWS Billing** - Budget alert for \$812.40 (Spend crossed 80% threshold).\n'
             '4. **Stripe** - Confirmation receipt of \$149.00 for MailMind Premium subscription.\n'
             '5. **Delta Air Lines** - Booking confirmation for SFO flight DL142 on Sunday.\n'
             '6. **Netflix** - Subscription renewal receipt (\$22.99 on June 23).\n\n'
             'You can ask me specific questions about any of these!';
    }

    return 'I am the **MailMind Executive Chat Assistant**. I can help you search, answer, or compile reports about the emails in your inbox.\n\n'
           'Based on the mock emails available, you can ask me about:\n'
           '- **Sarah Jenkins** & the Acme Q3 deck feedback.\n'
           '- **Stanford AI Research** draft comments from David K.\n'
           '- **AWS budget alert** or current cloud spend.\n'
           '- **Delta flight DL142** travel details.\n'
           '- **Stripe invoice** payment details.';
  }
}
