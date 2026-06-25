import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/executive_report.dart';

class ReportNotifier extends StateNotifier<ExecutiveReport?> {
  ReportNotifier() : super(null);

  void setReport(ExecutiveReport report) {
    state = report;
  }

  void clearReport() {
    state = null;
  }
}

final reportProvider = StateNotifierProvider<ReportNotifier, ExecutiveReport?>((ref) {
  return ReportNotifier();
});
