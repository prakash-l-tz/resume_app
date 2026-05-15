import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'hive_service.dart';

/// Fully offline authentication service backed by Hive.
class AuthService {
  final HiveService _db = HiveService.instance;

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Returns the user on success, null if credentials don't match.
  Future<UserModel?> login(String email, String password) async {
    final user = _db.getUser(email);
    if (user == null) return null;
    if (user.hashedPassword != _hash(password)) return null;
    return user;
  }

  /// Creates a new user. Throws if email is already registered.
  Future<UserModel> signup(String name, String email, String password) async {
    if (_db.userExists(email)) {
      throw Exception('An account already exists with this email.');
    }
    final user = UserModel(
      uid: const Uuid().v4(),
      name: name.trim(),
      email: email.trim().toLowerCase(),
      hashedPassword: _hash(password),
      createdAt: DateTime.now(),
    );
    await _db.saveUser(user);
    return user;
  }

  /// Updates display name / profile image only.
  Future<void> updateProfile(UserModel updated) =>
      _db.updateUser(updated);

  /// Verifies the current password before allowing a change.
  Future<bool> changePassword(
    String email,
    String currentPassword,
    String newPassword,
  ) async {
    final user = _db.getUser(email);
    if (user == null) return false;
    if (user.hashedPassword != _hash(currentPassword)) return false;
    await _db.saveUser(UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      hashedPassword: _hash(newPassword),
      profileImagePath: user.profileImagePath,
      createdAt: user.createdAt,
    ));
    return true;
  }

  Future<void> deleteAccount(String email) => _db.deleteUser(email);

  // ── Private helpers ─────────────────────────────────────────────────────────

  String _hash(String input) {
    final bytes  = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
