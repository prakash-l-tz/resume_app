import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/resume_model.dart';
import '../models/template_model.dart';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';

class ResumeProvider extends ChangeNotifier {
  List<ResumeModel> _resumes = [];
  ResumeModel? _currentResume;
  TemplateModel? _currentTemplate;
  bool _isLoading = false;
  String? _error;

  List<ResumeModel> get resumes => List.unmodifiable(_resumes);
  ResumeModel? get currentResume => _currentResume;
  TemplateModel? get currentTemplate => _currentTemplate;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadResumes() async {
    _isLoading = true;
    notifyListeners();
    try {
      _resumes = StorageService.instance.getAllResumes();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void startNewResume(TemplateModel template) {
    _currentTemplate = template;
    _currentResume = ResumeModel(
      id: const Uuid().v4(),
      templateId: template.id,
      templateTitle: template.title,
    );
    notifyListeners();
  }

  void loadResume(ResumeModel resume) {
    _currentResume = resume;
    _currentTemplate = ResumeTemplates.findById(resume.templateId);
    notifyListeners();
  }

  void updatePersonalInfo(PersonalInfo info) {
    if (_currentResume == null) return;
    _currentResume!.personalInfo = info;
    notifyListeners();
  }

  void updateObjective(String text) {
    if (_currentResume == null) return;
    _currentResume!.objective = text;
    notifyListeners();
  }

  void updateSchool10th(EducationEntry? entry) {
    if (_currentResume == null) return;
    _currentResume!.school10th = entry;
    notifyListeners();
  }

  void updateSchool12th(EducationEntry? entry) {
    if (_currentResume == null) return;
    _currentResume!.school12th = entry;
    notifyListeners();
  }

  void updateEducation(List<EducationEntry> list) {
    if (_currentResume == null) return;
    _currentResume!.education = list;
    notifyListeners();
  }

  void updateExperience(List<ExperienceEntry> list) {
    if (_currentResume == null) return;
    _currentResume!.experience = list;
    notifyListeners();
  }

  void updateSkills(List<String> list) {
    if (_currentResume == null) return;
    _currentResume!.skills = list;
    notifyListeners();
  }

  void updateProjects(List<ProjectEntry> list) {
    if (_currentResume == null) return;
    _currentResume!.projects = list;
    notifyListeners();
  }

  void updateCertifications(List<String> list) {
    if (_currentResume == null) return;
    _currentResume!.certifications = list;
    notifyListeners();
  }

  void updateAchievements(List<String> list) {
    if (_currentResume == null) return;
    _currentResume!.achievements = list;
    notifyListeners();
  }

  void updateLanguages(List<String> list) {
    if (_currentResume == null) return;
    _currentResume!.languages = list;
    notifyListeners();
  }

  void updateHobbies(List<String> list) {
    if (_currentResume == null) return;
    _currentResume!.hobbies = list;
    notifyListeners();
  }

  Future<bool> saveCurrentResume() async {
    if (_currentResume == null) return false;
    try {
      await StorageService.instance.saveResume(_currentResume!);
      final idx = _resumes.indexWhere((r) => r.id == _currentResume!.id);
      if (idx >= 0) {
        _resumes[idx] = _currentResume!;
      } else {
        _resumes.insert(0, _currentResume!);
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> generatePdf() async {
    if (_currentResume == null) return null;
    _isLoading = true;
    notifyListeners();
    try {
      final file =
          await PdfService.instance.generateAndSave(_currentResume!);
      _currentResume!.savedPdfPath = file.path;
      await StorageService.instance.saveResume(_currentResume!);
      notifyListeners();
      return file.path;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteResume(String id) async {
    await StorageService.instance.deleteResume(id);
    _resumes.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void clearCurrent() {
    _currentResume = null;
    _currentTemplate = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
