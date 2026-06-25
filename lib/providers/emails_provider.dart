import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/email_item.dart';

final emailsProvider = StateProvider<List<EmailItem>>((ref) {
  return [];
});
