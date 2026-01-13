import 'package:flutter_riverpod/flutter_riverpod.dart';

// User model for demonstration
class User {
  final String id;
  final String name;
  final String email;
  final bool isEmailVerified;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.isEmailVerified,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    bool? isEmailVerified,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }
}

// Auth state
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool hasShownVerificationPopup;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.hasShownVerificationPopup = false,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? hasShownVerificationPopup,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      hasShownVerificationPopup:
          hasShownVerificationPopup ?? this.hasShownVerificationPopup,
    );
  }
}

// Auth notifier
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    // Initialize with a demo user for demonstration
    _initializeUser();
  }

  void _initializeUser() {
    // Simulate a logged-in user with unverified email
    final demoUser = User(
      id: '1',
      name: 'John Doe',
      email: 'john.doe@example.com',
      isEmailVerified: false, // Set to false to show verification popup
    );

    state = state.copyWith(user: demoUser);
  }

  void markVerificationPopupShown() {
    state = state.copyWith(hasShownVerificationPopup: true);
  }

  void verifyEmail() {
    if (state.user != null) {
      final verifiedUser = state.user!.copyWith(isEmailVerified: true);
      state = state.copyWith(user: verifiedUser);
    }
  }

  Future<void> resendVerificationEmail() async {
    state = state.copyWith(isLoading: true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    state = state.copyWith(isLoading: false);
  }

  void skipVerification() {
    state = state.copyWith(hasShownVerificationPopup: true);
  }

  bool get shouldShowVerificationPopup {
    final user = state.user;
    if (user == null) return false;

    return !user.isEmailVerified && !state.hasShownVerificationPopup;
  }
}

// Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
