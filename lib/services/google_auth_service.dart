import 'dart:async';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import '../core/config/app_config.dart';

class GoogleAuthService {
  final _secureStorage = const FlutterSecureStorage();
  late final GoogleSignIn _googleSignIn;
  
  bool _isDemoMode = false;
  bool get isDemoMode => _isDemoMode;

  GoogleAuthService() {
    final clientId = AppConfig.googleClientId;
    _googleSignIn = GoogleSignIn(
      clientId: clientId.isNotEmpty ? clientId : null,
      scopes: [
        'https://www.googleapis.com/auth/gmail.readonly',
      ],
    );
  }

  void enableDemoMode() {
    _isDemoMode = true;
  }

  void disableDemoMode() {
    _isDemoMode = false;
  }

  Future<bool> isSignedIn() async {
    if (_isDemoMode) return true;
    
    // Check if secure storage has login marker
    final loggedIn = await _secureStorage.read(key: 'is_logged_in');
    if (loggedIn == 'true') {
      try {
        final account = await _googleSignIn.signInSilently();
        return account != null;
      } catch (e) {
        print("Silent sign-in failed: $e");
        return false;
      }
    }
    return false;
  }

  Future<GoogleSignInAccount?> signIn() async {
    if (_isDemoMode) {
      return null;
    }

    try {
      final account = await _googleSignIn.signIn();
      if (account != null) {
        await _secureStorage.write(key: 'is_logged_in', value: 'true');
      }
      return account;
    } catch (e) {
      print("Google sign-in error: $e");
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (_isDemoMode) {
      _isDemoMode = false;
      return;
    }
    
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      print("Google sign-out error: $e");
    } finally {
      await _secureStorage.delete(key: 'is_logged_in');
    }
  }

  /// Obtains the authenticated HTTP Client. Returns null in Demo Mode.
  Future<http.Client?> getAuthenticatedClient() async {
    if (_isDemoMode) return null;

    final account = _googleSignIn.currentUser ?? await _googleSignIn.signInSilently();
    if (account == null) {
      throw Exception("User is not authenticated with Google.");
    }
    
    final client = await _googleSignIn.authenticatedClient();
    if (client == null) {
      throw Exception("Failed to obtain authenticated client from Google Sign-In.");
    }
    return client;
  }

  Future<String?> getAccessToken() async {
    if (_isDemoMode) return 'demo_token';
    
    final account = _googleSignIn.currentUser ?? await _googleSignIn.signInSilently();
    if (account == null) return null;
    
    final auth = await account.authentication;
    return auth.accessToken;
  }
}
