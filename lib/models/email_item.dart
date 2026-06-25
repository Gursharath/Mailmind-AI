class EmailItem {
  final String id;
  final String threadId;
  final String from;
  final String to;
  final String subject;
  final DateTime date;
  final String snippet;
  final String body;
  final String category;
  final List<String> labels;

  EmailItem({
    required this.id,
    required this.threadId,
    required this.from,
    required this.to,
    required this.subject,
    required this.date,
    required this.snippet,
    required this.body,
    required this.category,
    required this.labels,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'threadId': threadId,
      'from': from,
      'to': to,
      'subject': subject,
      'date': date.toIso8601String(),
      'snippet': snippet,
      'body': body,
      'category': category,
      'labels': labels,
    };
  }

  factory EmailItem.fromJson(Map<String, dynamic> json) {
    return EmailItem(
      id: json['id'] ?? '',
      threadId: json['threadId'] ?? '',
      from: json['from'] ?? '',
      to: json['to'] ?? '',
      subject: json['subject'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      snippet: json['snippet'] ?? '',
      body: json['body'] ?? '',
      category: json['category'] ?? 'primary',
      labels: List<String>.from(json['labels'] ?? []),
    );
  }
}
