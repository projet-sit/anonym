/// Stockage local sécurisé des préférences et données utilisateur
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalStorage {
  static final LocalStorage _instance = LocalStorage._internal();
  factory LocalStorage() => _instance;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  LocalStorage._internal();

  // Profil utilisateur
  static const String _keyUserId = 'user_id';
  static const String _keyUsername = 'username';
  static const String _keyEmail = 'email';
  static const String _keyDisplayName = 'display_name';
  static const String _keyAvatarUrl = 'avatar_url';
  static const String _keyPublicToken = 'public_token';
  static const String _keyTheme = 'theme';

  Future<void> saveUserProfile({
    required String userId,
    required String username,
    required String email,
    String? displayName,
    String? avatarUrl,
    String? publicToken,
  }) async {
    await _storage.write(key: _keyUserId, value: userId);
    await _storage.write(key: _keyUsername, value: username);
    await _storage.write(key: _keyEmail, value: email);
    if (displayName != null) await _storage.write(key: _keyDisplayName, value: displayName);
    if (avatarUrl != null) await _storage.write(key: _keyAvatarUrl, value: avatarUrl);
    if (publicToken != null) await _storage.write(key: _keyPublicToken, value: publicToken);
  }

  Future<String?> getUserId() => _storage.read(key: _keyUserId);
  Future<String?> getUsername() => _storage.read(key: _keyUsername);
  Future<String?> getEmail() => _storage.read(key: _keyEmail);
  Future<String?> getDisplayName() => _storage.read(key: _keyDisplayName);
  Future<String?> getAvatarUrl() => _storage.read(key: _keyAvatarUrl);
  Future<String?> getPublicToken() => _storage.read(key: _keyPublicToken);

  Future<void> saveTheme(String theme) => _storage.write(key: _keyTheme, value: theme);
  Future<String?> getTheme() => _storage.read(key: _keyTheme);

  Future<void> clear() async {
    await _storage.deleteAll();
  }
}
