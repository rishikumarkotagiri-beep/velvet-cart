import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import '../models/models.dart';
import 'storage_service.dart';

class AuthResult {
  final bool success;
  final UserAccount? user;
  final String? error;

  const AuthResult({required this.success, this.user, this.error});
}

class AuthService {
  final StorageBackend _storage = StorageService.instance;

  String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt::$password');
    for (int i = 0; i < 1500; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String styleVibe = 'Soft Glam & Chic',
    String avatarEmoji = '✨',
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
          error: 'An account with this email already exists. Please sign in.');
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
      savingsGoalName: 'Dream Wishlist Fund',
      savingsGoalAmount: 25000,
      totalSaved: 0,
      avatarEmoji: avatarEmoji,
      pinEnabled: false,
      pinCode: '',
      createdAt: DateTime.now(),
    );

    await _storage.saveUser(user);
    await _storage.setSessionUserId(user.id);
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      return const AuthResult(
          success: false, error: 'Please enter both email and password.');
    }
    final user = await _storage.findUserByEmail(cleanEmail);
    if (user == null) {
      return const AuthResult(
          success: false,
          error: 'No account found for this email. Tap Create Account to join!');
    }
    final check = _hashPassword(password, user.salt);
    if (check != user.passwordHash) {
      return const AuthResult(
          success: false, error: 'Incorrect password. Please try again.');
    }
    await _storage.setSessionUserId(user.id);
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> signInAsGuest() async {
    final guestId = 'guest_${DateTime.now().millisecondsSinceEpoch}';
    final guest = UserAccount(
      id: guestId,
      name: 'Guest Shopper',
      email: 'guest@velvetcart.app',
      phone: '',
      passwordHash: '',
      salt: '',
      styleVibe: 'Chic & Minimal',
      themeKey: 'roseChampagne',
      monthlyBudget: 15000,
      savingsGoalName: 'Wishlist Goal',
      savingsGoalAmount: 20000,
      totalSaved: 0,
      avatarEmoji: 'V',
      pinEnabled: false,
      pinCode: '',
      createdAt: DateTime.now(),
    );
    await _storage.saveUser(guest);
    await _storage.setSessionUserId(guest.id);
    return AuthResult(success: true, user: guest);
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
}
