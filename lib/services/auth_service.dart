import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import 'storage_service.dart';

class AuthResult {
  final bool success;
  final UserAccount? user;
  final String? error;

  const AuthResult({required this.success, this.user, this.error});
}

class AuthService {
  static const demoEmail = 'ananya@velvetcart.in';
  static const demoPassword = 'Velvet@2026';

  final StorageBackend _storage = StorageService.instance;

  String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt::$password');
    // Stretched multi-round SHA-256 hash
    for (int i = 0; i < 1500; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  Future<void> ensureDemoUserExists() async {
    final existing = await _storage.findUserByEmail(demoEmail);
    if (existing != null) return;
    final salt = _generateSalt();
    final hash = _hashPassword(demoPassword, salt);
    final demo = UserAccount(
      id: 'user_demo_ananya',
      name: 'Ananya Sharma',
      email: demoEmail,
      phone: '+91 98201 44512',
      passwordHash: hash,
      salt: salt,
      styleVibe: 'Soft Glam & Chic',
      themeKey: 'roseChampagne',
      monthlyBudget: 18000,
      savingsGoalName: 'Dyson Airwrap Fund',
      savingsGoalAmount: 41900,
      totalSaved: 9240,
      avatarEmoji: '🌸',
      pinEnabled: false,
      pinCode: '2026',
      createdAt: DateTime.now(),
    );
    await _storage.saveUser(demo);
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String styleVibe = 'Soft Glam & Chic',
    String avatarEmoji = '🎀',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (name.trim().length < 2) {
      return const AuthResult(
          success: false, error: 'Please enter your name (at least 2 chars).');
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return const AuthResult(
          success: false, error: 'Please enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult(
          success: false, error: 'Password must be at least 6 characters.');
    }

    final existing = await _storage.findUserByEmail(cleanEmail);
    if (existing != null) {
      return const AuthResult(
          success: false,
          error: 'An account with this email already exists. Try signing in!');
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final user = UserAccount(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      passwordHash: hash,
      salt: salt,
      styleVibe: styleVibe,
      themeKey: 'roseChampagne',
      monthlyBudget: 15000,
      savingsGoalName: 'Dream Glow Splurge',
      savingsGoalAmount: 25000,
      totalSaved: 1250,
      avatarEmoji: avatarEmoji,
      pinEnabled: false,
      pinCode: '2026',
      createdAt: DateTime.now(),
    );

    await _storage.saveUser(user);
    await _storage.setSessionUserId(user.id);
    await _trySyncRemoteAuth('/api/auth/register', {
      'name': user.name,
      'email': user.email,
      'password': password,
      'styleVibe': user.styleVibe,
    });
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final user = await _storage.findUserByEmail(cleanEmail);
    if (user == null) {
      return const AuthResult(
          success: false, error: 'No VelvetCart account found for this email.');
    }
    final check = _hashPassword(password, user.salt);
    if (check != user.passwordHash) {
      return const AuthResult(
          success: false, error: 'Incorrect password. Please try again.');
    }
    await _storage.setSessionUserId(user.id);
    await _trySyncRemoteAuth('/api/auth/login', {
      'email': cleanEmail,
      'password': password,
    });
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> signInDemo() async {
    await ensureDemoUserExists();
    final demo = await _storage.findUserByEmail(demoEmail);
    if (demo == null) {
      return const AuthResult(
          success: false, error: 'Unable to initialize demo account.');
    }
    await _storage.setSessionUserId(demo.id);
    return AuthResult(success: true, user: demo);
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final user = await _storage.findUserByEmail(cleanEmail);
    if (user == null) {
      return const AuthResult(
          success: false, error: 'Email not registered with VelvetCart.');
    }
    if (newPassword.length < 6) {
      return const AuthResult(
          success: false, error: 'New password must be at least 6 characters.');
    }
    final salt = _generateSalt();
    final hash = _hashPassword(newPassword, salt);
    final updated = user.copyWith(salt: salt, passwordHash: hash);
    await _storage.saveUser(updated);
    return AuthResult(success: true, user: updated);
  }

  Future<void> signOut() async {
    await _storage.setSessionUserId(null);
  }

  Future<void> _trySyncRemoteAuth(
      String path, Map<String, dynamic> payload) async {
    try {
      final base = await _storage.getApiBaseUrl();
      if (base.isEmpty) return;
      final uri = Uri.parse('${base.replaceAll(RegExp(r'/+$'), '')}$path');
      await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // Offline / local mode gracefully ignores optional remote sync errors
    }
  }
}
