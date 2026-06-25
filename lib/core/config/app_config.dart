import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static Future<void> initialize() async {
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      // Fallback if .env is missing or empty
      print("Warning: Could not load .env file. Using environment fallbacks.");
    }
  }

  static String get groqApiKey {
    final envVal =
        dotenv.env['GROQ_API_KEY'] ??
        const String.fromEnvironment('GROQ_API_KEY');
    if (envVal.isNotEmpty) return envVal;
    return '';
  }

  static String get googleClientId {
    final envVal =
        dotenv.env['GOOGLE_CLIENT_ID'] ??
        const String.fromEnvironment('GOOGLE_CLIENT_ID');
    if (envVal.isNotEmpty) return envVal;
    return '';
  }

  // List of models available for Groq API
  static const List<String> groqModels = [
    'llama-3.3-70b-versatile',
    'llama-3.1-70b-versatile',
    'llama-3.1-8b-instant',
    'mixtral-8x7b-32768',
  ];

  static const String defaultModel = 'llama-3.3-70b-versatile';
}
