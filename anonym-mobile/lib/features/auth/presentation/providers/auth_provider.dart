// Provider d'authentification avec Riverpod - Appels API réels via Dio
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/core/storage/local_storage.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isInitialized;
  final String? username;
  final String? email;
  final String? userId;
  final String? role;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.isInitialized = false,
    this.username,
    this.email,
    this.userId,
    this.role,
    this.isLoading = false,
    this.error,
  });

  bool get isAdmin => role == 'ADMIN';

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isInitialized,
    String? username,
    String? email,
    String? userId,
    String? role,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isInitialized: isInitialized ?? this.isInitialized,
      username: username ?? this.username,
      email: email ?? this.email,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _api = ApiClient();
  final LocalStorage _storage = LocalStorage();

  AuthNotifier() : super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    try {
      final token = await _api.getAccessToken();
      if (token != null && token.isNotEmpty) {
        final username = await _storage.getUsername();
        final email = await _storage.getEmail();
        final userId = await _storage.getUserId();
        state = state.copyWith(
          isAuthenticated: username != null && username.isNotEmpty,
          isInitialized: true,
          username: username,
          email: email,
          userId: userId,
        );
      } else {
        state = state.copyWith(isInitialized: true);
      }
    } catch (_) {
      state = state.copyWith(isInitialized: true);
    }
  }

  Future<void> _applyAuthResponse(Map<String, dynamic> data) async {
    final accessToken = data['accessToken'] as String;
    final refreshToken = data['refreshToken'] as String;
    final username = data['username']?.toString() ?? '';
    final email = data['email']?.toString() ?? '';
    final role = data['role']?.toString() ?? 'USER';

    await _api.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
    await _storage.saveUserProfile(
      userId: username,
      username: username,
      email: email,
    );

    state = state.copyWith(
      isAuthenticated: true,
      isInitialized: true,
      username: username,
      email: email,
      userId: username,
      role: role,
      isLoading: false,
      clearError: true,
    );
  }

  Future<void> login(String emailOrUsername, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _api.dio.post('/auth/login', data: {
        'emailOrUsername': emailOrUsername.trim(),
        'password': password,
      });
      await _applyAuthResponse(Map<String, dynamic>.from(response.data as Map));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: ApiClient.errorMessage(e));
      rethrow;
    }
  }

  Future<void> register(String email, String username, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _api.dio.post('/auth/register', data: {
        'email': email.trim(),
        'username': username.trim(),
        'password': password,
      });
      await _applyAuthResponse(Map<String, dynamic>.from(response.data as Map));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: ApiClient.errorMessage(e));
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _api.getRefreshToken();
      if (refreshToken != null) {
        await _api.dio.post('/auth/logout', data: {'refreshToken': refreshToken});
      }
    } catch (_) {
      // Ignorer les erreurs de déconnexion réseau : on nettoie localement.
    } finally {
      await _api.clearTokens();
      await _storage.clear();
      state = const AuthState(isInitialized: true);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _api.dio.post('/auth/forgot-password', data: {'email': email.trim()});
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: ApiClient.errorMessage(e));
      rethrow;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
