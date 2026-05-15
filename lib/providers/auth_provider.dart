import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/hive_service.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();
  final SharedPreferences _prefs;

  UserModel? _user;
  AuthStatus _status = AuthStatus.initial;
  String? _error;

  UserModel? get user    => _user;
  AuthStatus get status  => _status;
  String?    get error   => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading       => _status == AuthStatus.loading;

  AuthProvider(this._prefs) {
    _restoreSession();
  }

  // ── Session restore ──────────────────────────────────────────────────────────

  void _restoreSession() {
    final email = _prefs.getString(AppConstants.prefCurrentUserEmail);
    if (email != null && _prefs.getBool(AppConstants.prefIsLoggedIn) == true) {
      final stored = HiveService.instance.getUser(email);
      if (stored != null) {
        _user   = stored;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return;
      }
    }
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ── Auth actions ─────────────────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _setLoading();
    try {
      final user = await _auth.login(email.trim(), password);
      if (user != null) {
        _user   = user;
        _status = AuthStatus.authenticated;
        _error  = null;
        await _saveSession(user.email);
        notifyListeners();
        return true;
      }
      _error  = 'Invalid email or password.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      _error  = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signup(String name, String email, String password) async {
    _setLoading();
    try {
      final user = await _auth.signup(name, email.trim(), password);
      _user   = user;
      _status = AuthStatus.authenticated;
      _error  = null;
      await _saveSession(user.email);
      notifyListeners();
      return true;
    } catch (e) {
      _error  = e.toString().replaceFirst('Exception: ', '');
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _user   = null;
    _status = AuthStatus.unauthenticated;
    await _clearSession();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    if (_user == null) return;
    await _auth.deleteAccount(_user!.email);
    await HiveService.instance.clearAllUserData();
    _user   = null;
    _status = AuthStatus.unauthenticated;
    await _clearSession();
    notifyListeners();
  }

  Future<void> updateProfile(UserModel updated) async {
    await _auth.updateProfile(updated);
    _user = updated;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Future<void> _saveSession(String email) async {
    await _prefs.setString(AppConstants.prefCurrentUserEmail, email);
    await _prefs.setBool(AppConstants.prefIsLoggedIn, true);
  }

  Future<void> _clearSession() async {
    await _prefs.remove(AppConstants.prefCurrentUserEmail);
    await _prefs.setBool(AppConstants.prefIsLoggedIn, false);
  }

  void _setLoading() {
    _status = AuthStatus.loading;
    _error  = null;
    notifyListeners();
  }
}
