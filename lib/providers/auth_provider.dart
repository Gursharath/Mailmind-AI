import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/google_auth_service.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isDemoMode;
  final bool isLoading;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  AuthState({
    required this.isAuthenticated,
    required this.isDemoMode,
    required this.isLoading,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  factory AuthState.unauthenticated() {
    return AuthState(
      isAuthenticated: false,
      isDemoMode: false,
      isLoading: false,
    );
  }

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isDemoMode,
    bool? isLoading,
    String? email,
    String? displayName,
    String? photoUrl,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      isLoading: isLoading ?? this.isLoading,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

final authServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService();
});

class AuthNotifier extends StateNotifier<AuthState> {
  final GoogleAuthService _authService;

  AuthNotifier(this._authService) : super(AuthState.unauthenticated()) {
    checkInitialAuth();
  }

  Future<void> checkInitialAuth() async {
    state = state.copyWith(isLoading: true);
    final signedIn = await _authService.isSignedIn();
    if (signedIn) {
      if (_authService.isDemoMode) {
        state = AuthState(
          isAuthenticated: true,
          isDemoMode: true,
          isLoading: false,
          email: 'demo.user@mailmind.ai',
          displayName: 'Demo User',
        );
      } else {
        await _authService.getAccessToken(); // Dummy token trigger or check account details
        // Note: For full details we can check googleSignIn's current user
        state = AuthState(
          isAuthenticated: true,
          isDemoMode: false,
          isLoading: false,
          email: 'user@gmail.com', // placeholder
          displayName: 'Gmail User',
        );
      }
    } else {
      state = AuthState.unauthenticated();
    }
  }

  Future<void> signIn() async {
    state = state.copyWith(isLoading: true);
    try {
      final account = await _authService.signIn();
      if (account != null) {
        state = AuthState(
          isAuthenticated: true,
          isDemoMode: false,
          isLoading: false,
          email: account.email,
          displayName: account.displayName,
          photoUrl: account.photoUrl,
        );
      } else {
        state = AuthState.unauthenticated();
      }
    } catch (e) {
      state = AuthState.unauthenticated();
      rethrow;
    }
  }

  void enableDemoMode() {
    _authService.enableDemoMode();
    state = AuthState(
      isAuthenticated: true,
      isDemoMode: true,
      isLoading: false,
      email: 'demo.executive@mailmind.ai',
      displayName: 'Demo Executive',
    );
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    await _authService.signOut();
    state = AuthState.unauthenticated();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final service = ref.watch(authServiceProvider);
  return AuthNotifier(service);
});
