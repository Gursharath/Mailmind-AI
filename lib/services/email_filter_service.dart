import '../models/email_item.dart';

class EmailFilterResult {
  final List<EmailItem> importantEmails;
  final int ignoredCount;

  EmailFilterResult({
    required this.importantEmails,
    required this.ignoredCount,
  });
}

class EmailFilterService {
  EmailFilterResult filter(List<EmailItem> emails) {
    // Return all emails as important, bypassing filtering rules
    return EmailFilterResult(
      importantEmails: emails,
      ignoredCount: 0,
    );
  }
}
