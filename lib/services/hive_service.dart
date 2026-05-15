import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants.dart';
import '../models/user_model.dart';
import '../models/resume_model.dart';

/// Central Hive database manager. All boxes are opened once at startup.
class HiveService {
  static HiveService? _instance;
  HiveService._();
  static HiveService get instance => _instance ??= HiveService._();

  late Box _users;
  late Box _resumes;
  late Box _settings;

  Future<void> init() async {
    _users    = await Hive.openBox(AppConstants.boxUsers);
    _resumes  = await Hive.openBox(AppConstants.boxResumes);
    _settings = await Hive.openBox(AppConstants.boxSettings);
  }

  // ── Users ──────────────────────────────────────────────────────────────────

  Future<void> saveUser(UserModel user) =>
      _users.put(user.email.toLowerCase(), user.toJson());

  UserModel? getUser(String email) {
    final raw = _users.get(email.toLowerCase());
    if (raw == null) return null;
    return UserModel.fromJson(raw as String);
  }

  bool userExists(String email) =>
      _users.containsKey(email.toLowerCase());

  Future<void> updateUser(UserModel user) => saveUser(user);

  Future<void> deleteUser(String email) =>
      _users.delete(email.toLowerCase());

  // ── Resumes ────────────────────────────────────────────────────────────────

  List<ResumeModel> getAllResumes() {
    return _resumes.values
        .map((v) => ResumeModel.fromJson(v as String))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> saveResume(ResumeModel resume) =>
      _resumes.put(resume.id, resume.toJson());

  Future<void> deleteResume(String id) => _resumes.delete(id);

  ResumeModel? getResume(String id) {
    final raw = _resumes.get(id);
    if (raw == null) return null;
    return ResumeModel.fromJson(raw as String);
  }

  // ── Settings ───────────────────────────────────────────────────────────────

  dynamic getSetting(String key, {dynamic defaultValue}) =>
      _settings.get(key, defaultValue: defaultValue);

  Future<void> setSetting(String key, dynamic value) =>
      _settings.put(key, value);

  Future<void> clearAllUserData() async {
    await _resumes.clear();
    await _settings.clear();
  }
}
