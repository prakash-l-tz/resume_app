import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../core/constants.dart';
import '../models/resume_model.dart';
import 'hive_service.dart';

class StorageService {
  static StorageService? _instance;
  StorageService._();
  static StorageService get instance => _instance ??= StorageService._();

  // ── Resume CRUD (delegates to HiveService) ──────────────────────────────────

  List<ResumeModel> getAllResumes() => HiveService.instance.getAllResumes();

  Future<void> saveResume(ResumeModel resume) {
    resume.updatedAt = DateTime.now();
    return HiveService.instance.saveResume(resume);
  }

  Future<void> deleteResume(String id) => HiveService.instance.deleteResume(id);

  ResumeModel? getResume(String id) => HiveService.instance.getResume(id);

  // ── PDF file operations ─────────────────────────────────────────────────────

  Future<Directory> getResumeAppDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir  = Directory('${base.path}/${AppConstants.resumeFolder}');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<List<FileSystemEntity>> getSavedPdfs() async {
    final dir = await getResumeAppDir();
    if (!await dir.exists()) return [];
    return dir.listSync().where((f) => f.path.endsWith('.pdf')).toList()
      ..sort((a, b) =>
          b.statSync().modified.compareTo(a.statSync().modified));
  }

  Future<void> deletePdf(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  Future<bool> renamePdf(String oldPath, String newName) async {
    try {
      final dir     = await getResumeAppDir();
      final newPath = '${dir.path}/$newName.pdf';
      await File(oldPath).rename(newPath);
      return true;
    } catch (_) {
      return false;
    }
  }
}
