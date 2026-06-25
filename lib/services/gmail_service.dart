import 'dart:convert';
import 'package:googleapis/gmail/v1.dart';
import 'package:http/http.dart' as http;
import '../models/email_item.dart';

class GmailService {
  /// Fetches emails from Gmail API for a given time range in days.
  Future<List<EmailItem>> fetchEmails(http.Client? client, int days) async {
    if (client == null) {
      // Demo Mode fallback
      return _getMockEmails(days);
    }

    final gmailApi = GmailApi(client);
    final query = 'label:INBOX newer_than:${days}d';
    
    try {
      final listResponse = await gmailApi.users.messages.list(
        'me',
        q: query,
        maxResults: 40, // Cap results to keep analysis fast and responsive
      );

      final messages = listResponse.messages;
      if (messages == null || messages.isEmpty) {
        return [];
      }

      // Fetch details for all messages in parallel to optimize latency
      final detailFutures = messages.map((m) {
        return gmailApi.users.messages.get('me', m.id!, format: 'full').catchError((e) {
          print("Error fetching details for message ${m.id}: $e");
          return Message(); // Return empty Message on failure
        });
      }).toList();

      final detailedMessages = await Future.wait(detailFutures);
      final emailItems = <EmailItem>[];

      for (var msg in detailedMessages) {
        if (msg.id == null) continue;
        
        final emailItem = _parseMessage(msg);
        emailItems.add(emailItem);
      }

      return emailItems;
    } catch (e) {
      print("Gmail API fetch error: $e");
      rethrow;
    }
  }

  EmailItem _parseMessage(Message msg) {
    final headers = msg.payload?.headers ?? [];
    
    String subject = '(No Subject)';
    String from = 'Unknown';
    String to = 'Unknown';
    DateTime date = DateTime.now();

    for (var header in headers) {
      final name = header.name?.toLowerCase();
      if (name == 'subject') {
        subject = header.value ?? subject;
      } else if (name == 'from') {
        from = header.value ?? from;
      } else if (name == 'to') {
        to = header.value ?? to;
      } else if (name == 'date') {
        try {
          // Attempt parsing standard email date
          // e.g. "Thu, 25 Jun 2026 10:15:30 +0530"
          // We'll clean up timezone abbreviations or comments like "(UTC)"
          var dateVal = header.value ?? '';
          if (dateVal.contains('(')) {
            dateVal = dateVal.substring(0, dateVal.indexOf('(')).trim();
          }
          date = DateTime.parse(_parseEmailDate(dateVal) ?? DateTime.now().toIso8601String());
        } catch (e) {
          print("Date parsing failed for '${header.value}': $e");
        }
      }
    }

    // Extract body content
    String body = _extractBody(msg.payload);
    body = _cleanHtmlAndWhitespace(body);

    // If body is empty, fall back to snippet
    if (body.isEmpty) {
      body = msg.snippet ?? '';
    }

    return EmailItem(
      id: msg.id!,
      threadId: msg.threadId ?? msg.id!,
      from: from,
      to: to,
      subject: subject,
      date: date,
      snippet: msg.snippet ?? '',
      body: body,
      category: _guessCategory(msg.labelIds ?? []),
      labels: msg.labelIds ?? [],
    );
  }

  String _extractBody(MessagePart? part) {
    if (part == null) return '';

    // If body data is directly present and not empty, decode it
    if (part.body?.data != null && part.body!.data!.isNotEmpty) {
      return _decodeBase64(part.body!.data!);
    }

    // Check subparts recursively
    if (part.parts != null && part.parts!.isNotEmpty) {
      // Prioritize plain text first, then HTML
      for (var subpart in part.parts!) {
        if (subpart.mimeType == 'text/plain') {
          final text = _extractBody(subpart);
          if (text.isNotEmpty) return text;
        }
      }
      for (var subpart in part.parts!) {
        if (subpart.mimeType == 'text/html') {
          final text = _extractBody(subpart);
          if (text.isNotEmpty) return text;
        }
      }
      // Fallback: search other parts
      for (var subpart in part.parts!) {
        final text = _extractBody(subpart);
        if (text.isNotEmpty) return text;
      }
    }

    return '';
  }

  String _decodeBase64(String encoded) {
    try {
      String normalized = encoded.replaceAll('-', '+').replaceAll('_', '/');
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }
      return utf8.decode(base64Decode(normalized));
    } catch (e) {
      // If utf8 fail, try latin1 decoding as fallback
      try {
        String normalized = encoded.replaceAll('-', '+').replaceAll('_', '/');
        while (normalized.length % 4 != 0) {
          normalized += '=';
        }
        return latin1.decode(base64Decode(normalized));
      } catch (_) {}
      return '';
    }
  }

  String _cleanHtmlAndWhitespace(String htmlText) {
    if (htmlText.isEmpty) return '';

    // 1. Remove style and script tags and their content
    var clean = htmlText.replaceAll(RegExp(r'<style[^>]*>[\s\S]*?<\/style>', caseSensitive: false), '');
    clean = clean.replaceAll(RegExp(r'<script[^>]*>[\s\S]*?<\/script>', caseSensitive: false), '');
    
    // 2. Replace common line-break tags with newlines
    clean = clean.replaceAll(RegExp(r'<(br|p|div|tr)[^>]*>', caseSensitive: false), '\n');
    
    // 3. Remove all remaining HTML tags
    clean = clean.replaceAll(RegExp(r'<[^>]*>'), '');
    
    // 4. Decode HTML entities
    clean = clean
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");

    // 5. Replace multiple consecutive spaces and newlines
    clean = clean.replaceAll(RegExp(r' +'), ' ');
    clean = clean.replaceAll(RegExp(r'\n\s*\n+'), '\n\n');
    
    return clean.trim();
  }

  String _guessCategory(List<String> labels) {
    for (var label in labels) {
      if (label.startsWith('CATEGORY_')) {
        return label.replaceAll('CATEGORY_', '').toLowerCase();
      }
    }
    return 'primary';
  }

  String? _parseEmailDate(String rawDate) {
    // Basic formatting cleaner to help standard DateTime parse
    // e.g. "Thu, 25 Jun 2026 10:15:30 +0530"
    try {
      // Remove weekday prefix if present
      var clean = rawDate;
      if (clean.contains(',')) {
        clean = clean.substring(clean.indexOf(',') + 1).trim();
      }

      // Convert month names to numbers for simpler ISO format if needed
      // But standard Dart DateTime.parse parses "25 Jun 2026 10:15:30 +0530" directly?
      // No, DateTime.parse expects ISO 8601 (YYYY-MM-DDTHH:MM:SS)
      // We will parse it or return the current time if failing, or try to format
      final parts = clean.split(RegExp(r'\s+'));
      if (parts.length >= 4) {
        final day = parts[0].padLeft(2, '0');
        final monthStr = parts[1].toLowerCase();
        final year = parts[2];
        final time = parts[3];
        
        final months = {
          'jan': '01', 'feb': '02', 'mar': '03', 'apr': '04', 'may': '05', 'jun': '06',
          'jul': '07', 'aug': '08', 'sep': '09', 'oct': '10', 'nov': '11', 'dec': '12'
        };
        final month = months[monthStr.substring(0, 3)] ?? '01';
        
        var timezone = '';
        if (parts.length >= 5) {
          final tz = parts[4];
          if (RegExp(r'^[+-]\d{4}$').hasMatch(tz)) {
            timezone = tz;
          }
        }
        
        return '$year-$month-${day}T$time$timezone';
      }
    } catch (_) {}
    return null;
  }

  /// High quality mock emails representing a highly diverse workspace inbox.
  List<EmailItem> _getMockEmails(int days) {
    final now = DateTime.now();
    return [
      EmailItem(
        id: 'mock_1',
        threadId: 'thread_1',
        from: 'Sarah Jenkins <sarah.jenkins@acme-corp.com>',
        to: 'me@mailmind.ai',
        subject: '⚠️ CRITICAL: Q3 Product Strategy Review Meeting Update & Action Required',
        date: now.subtract(const Duration(hours: 2)),
        snippet: 'Please check the attached deck. We need your feedback on slide 14 regarding budget allocation by tomorrow noon...',
        body: '''Hi Team,

I've uploaded the Q3 Product Strategy Review deck to our shared drive. 
Please review it before our alignment session. 

CRITICAL ACTION: I need your input on slide 14 regarding budget allocation for the engineering scale-up. We have to finalize this to submit to the board by Friday (tomorrow) noon! 

Also, we need to reschedule our synchronisation meeting. Are you free tomorrow at 2:00 PM EST? Please let me know ASAP so I can send the calendar invite.

Thanks,
Sarah Jenkins
VP of Product, Acme Corp
''',
        category: 'primary',
        labels: ['INBOX', 'UNREAD', 'STARRED'],
      ),
      EmailItem(
        id: 'mock_2',
        threadId: 'thread_2',
        from: 'Google Calendar <calendar-notification@google.com>',
        to: 'me@mailmind.ai',
        subject: 'Invitation: Board Prep Synchronisation @ Fri Jun 26 2pm - 2:30pm (EST)',
        date: now.subtract(const Duration(hours: 3)),
        snippet: 'You have been invited to Board Prep Sync with Sarah Jenkins...',
        body: '''You have been invited to the following event:
Title: Board Prep Synchronisation
Time: Friday, Jun 26, 2026, 2:00 PM - 2:30 PM (EST)
Organizer: sarah.jenkins@acme-corp.com
Attendees: me@mailmind.ai

Please RSVP using Google Calendar.
''',
        category: 'updates',
        labels: ['INBOX', 'UNREAD'],
      ),
      EmailItem(
        id: 'mock_3',
        threadId: 'thread_3',
        from: 'Stripe Invoicing <billing@stripe.com>',
        to: 'me@mailmind.ai',
        subject: 'Receipt for Invoice #19283 - MailMind Inc.',
        date: now.subtract(const Duration(hours: 5)),
        snippet: 'Your payment of \$149.00 for the monthly Premium Database Cluster has been processed successfully...',
        body: '''Hi there,

This is a receipt for your subscription renewal. 

Invoice: #19283
Amount: \$149.00 USD
Date: June 25, 2026
Card: **** **** **** 4242

Your subscription will automatically renew next month on July 25, 2026. If you have questions, contact support.
''',
        category: 'updates',
        labels: ['INBOX'],
      ),
      EmailItem(
        id: 'mock_4',
        threadId: 'thread_4',
        from: 'AWS Billing <no-reply@amazon.com>',
        to: 'me@mailmind.ai',
        subject: 'AWS Budget Alert: Actual Spend Exceeded Threshold',
        date: now.subtract(const Duration(hours: 12)),
        snippet: 'Your AWS account has exceeded the 80% threshold for monthly budget. Actual spend is \$812.40...',
        body: '''Dear AWS Customer,

You are receiving this notification because your actual spend has exceeded the 80% budget threshold of \$1,000.00 for the month of June.

Current actual spend: \$812.40
Estimated spend: \$1,120.50

Please check your AWS Billing Dashboard to analyze your EC2 and RDS usage.
''',
        category: 'updates',
        labels: ['INBOX', 'UNREAD'],
      ),
      EmailItem(
        id: 'mock_5',
        threadId: 'thread_5',
        from: 'Delta Air Lines <delta-flights@delta.com>',
        to: 'me@mailmind.ai',
        subject: 'Flight Confirmation: JFK to SFO - Booking Code: DL9182',
        date: now.subtract(const Duration(days: 1)),
        snippet: 'Your flight is confirmed. Flight DL142 departing JFK on June 28 at 8:30 AM...',
        body: '''Thanks for choosing Delta.

Your flight is confirmed. Details:
Confirmation Code: DL9182

Flight: DL142
Depart: New York (JFK) - Sunday, Jun 28, 2026, at 8:30 AM
Arrive: San Francisco (SFO) - Sunday, Jun 28, 2026, at 11:45 AM
Seat: 12C (Main Cabin)

Remember to check in 24 hours prior to departure.
''',
        category: 'primary',
        labels: ['INBOX'],
      ),
      EmailItem(
        id: 'mock_6',
        threadId: 'thread_6',
        from: 'David K. <david.k@stanford.edu>',
        to: 'me@mailmind.ai',
        subject: 'Re: AI Research Project Draft Feedback',
        date: now.subtract(const Duration(hours: 20)),
        snippet: 'Thanks for sending the draft. I have reviewed section 3 and added comments on Google Docs...',
        body: '''Hey!

Thanks for sharing the draft. I read through your section on Deep Reinforcement Learning. 
I added some annotations on the shared Google Doc (specifically about hyperparameter tuning in LLMs). 

Can we schedule a 15-minute quick call on Monday to discuss the final edits? I want to make sure we submit before the deadline on July 2nd.

Best,
David
''',
        category: 'primary',
        labels: ['INBOX', 'UNREAD'],
      ),
      EmailItem(
        id: 'mock_7',
        threadId: 'thread_7',
        from: 'Duolingo <learn@duolingo.com>',
        to: 'me@mailmind.ai',
        subject: 'Keep your streak alive! Duo is waiting...',
        date: now.subtract(const Duration(hours: 15)),
        snippet: 'Don\'t let your 45-day French streak freeze today. Take 5 minutes to complete a lesson...',
        body: '''Hi!

Duo is waiting for you! Keep your French streak alive. It only takes 5 minutes to complete a lesson and retain what you learned.

Keep learning!
The Duolingo Team
''',
        category: 'promotions',
        labels: ['INBOX', 'CATEGORY_PROMOTIONS'],
      ),
      EmailItem(
        id: 'mock_8',
        threadId: 'thread_8',
        from: 'Zoom Video Communications <no-reply@zoom.us>',
        to: 'me@mailmind.ai',
        subject: 'Scheduled Zoom Meeting: Sync with David on Stanford Research',
        date: now.subtract(const Duration(hours: 18)),
        snippet: 'Zoom meeting schedule details. Topic: Research Sync, Time: Jun 29 at 10:00 AM PST...',
        body: '''Hi David,

Here are the details for our Zoom meeting:
Topic: Research Sync
Time: Monday, Jun 29, 2026, 10:00 AM Pacific Time (US and Canada)

Join Zoom Meeting: https://zoom.us/j/9128381222?pwd=abcd
Meeting ID: 912 838 1222
Passcode: 12345
''',
        category: 'updates',
        labels: ['INBOX'],
      ),
      EmailItem(
        id: 'mock_9',
        threadId: 'thread_9',
        from: 'Netflix Billing <info@netflix.com>',
        to: 'me@mailmind.ai',
        subject: 'Your Netflix Subscription Invoice - June 2026',
        date: now.subtract(const Duration(days: 2)),
        snippet: 'Thank you for your membership. We have processed your monthly subscription charge of \$22.99...',
        body: '''Hi Member,

Your Netflix Premium plan has renewed for the upcoming month.

Charge Date: June 23, 2026
Amount: \$22.99 USD
Payment: Visa ending in 9876

Enjoy watching!
Netflix Support
''',
        category: 'updates',
        labels: ['INBOX'],
      ),
      EmailItem(
        id: 'mock_10',
        threadId: 'thread_10',
        from: 'Substack Newsletters <newsletter@substack.com>',
        to: 'me@mailmind.ai',
        subject: 'The Pragmatic Engineer: Managing Up, Side, and Down',
        date: now.subtract(const Duration(days: 3)),
        snippet: 'How to manage relationships effectively in engineering management. A detailed guide...',
        body: '''Welcome back to The Pragmatic Engineer.

In today's newsletter we discuss:
- Managing expectations with product managers.
- Aligning engineering goals with business metrics.
- Building trust within engineering squads.

Read the full article online.
''',
        category: 'promotions',
        labels: ['INBOX', 'CATEGORY_PROMOTIONS'],
      )
    ].where((e) {
      final daysDiff = now.difference(e.date).inDays;
      return daysDiff <= days;
    }).toList();
  }
}
