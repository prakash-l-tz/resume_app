import 'dart:convert';

class PersonalInfo {
  String name;
  String email;
  String phone;
  String address;
  String? profileImagePath;
  String? linkedin;
  String? github;
  String? portfolio;
  String? website;

  PersonalInfo({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.profileImagePath,
    this.linkedin,
    this.github,
    this.portfolio,
    this.website,
  });

  factory PersonalInfo.fromMap(Map<String, dynamic> m) => PersonalInfo(
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        phone: m['phone'] ?? '',
        address: m['address'] ?? '',
        profileImagePath: m['profileImagePath'],
        linkedin: m['linkedin'],
        github: m['github'],
        portfolio: m['portfolio'],
        website: m['website'],
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'profileImagePath': profileImagePath,
        'linkedin': linkedin,
        'github': github,
        'portfolio': portfolio,
        'website': website,
      };
}

class EducationEntry {
  String institution;
  String degree;
  String field;
  String startYear;
  String endYear;
  String? grade;

  EducationEntry({
    this.institution = '',
    this.degree = '',
    this.field = '',
    this.startYear = '',
    this.endYear = '',
    this.grade,
  });

  factory EducationEntry.fromMap(Map<String, dynamic> m) => EducationEntry(
        institution: m['institution'] ?? '',
        degree: m['degree'] ?? '',
        field: m['field'] ?? '',
        startYear: m['startYear'] ?? '',
        endYear: m['endYear'] ?? '',
        grade: m['grade'],
      );

  Map<String, dynamic> toMap() => {
        'institution': institution,
        'degree': degree,
        'field': field,
        'startYear': startYear,
        'endYear': endYear,
        'grade': grade,
      };
}

class ExperienceEntry {
  String company;
  String role;
  String startDate;
  String endDate;
  String description;
  bool isCurrent;

  ExperienceEntry({
    this.company = '',
    this.role = '',
    this.startDate = '',
    this.endDate = '',
    this.description = '',
    this.isCurrent = false,
  });

  factory ExperienceEntry.fromMap(Map<String, dynamic> m) => ExperienceEntry(
        company: m['company'] ?? '',
        role: m['role'] ?? '',
        startDate: m['startDate'] ?? '',
        endDate: m['endDate'] ?? '',
        description: m['description'] ?? '',
        isCurrent: m['isCurrent'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'company': company,
        'role': role,
        'startDate': startDate,
        'endDate': endDate,
        'description': description,
        'isCurrent': isCurrent,
      };
}

class ProjectEntry {
  String title;
  String description;
  String technologies;
  String? link;

  ProjectEntry({
    this.title = '',
    this.description = '',
    this.technologies = '',
    this.link,
  });

  factory ProjectEntry.fromMap(Map<String, dynamic> m) => ProjectEntry(
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        technologies: m['technologies'] ?? '',
        link: m['link'],
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'technologies': technologies,
        'link': link,
      };
}

class ResumeModel {
  String id;
  String templateId;
  String templateTitle;
  PersonalInfo personalInfo;
  String objective;
  EducationEntry? school10th;
  EducationEntry? school12th;
  List<EducationEntry> education;
  List<ExperienceEntry> experience;
  List<String> skills;
  List<ProjectEntry> projects;
  List<String> certifications;
  List<String> achievements;
  List<String> languages;
  List<String> hobbies;
  DateTime createdAt;
  DateTime updatedAt;
  String? savedPdfPath;

  ResumeModel({
    required this.id,
    required this.templateId,
    required this.templateTitle,
    PersonalInfo? personalInfo,
    this.objective = '',
    this.school10th,
    this.school12th,
    List<EducationEntry>? education,
    List<ExperienceEntry>? experience,
    List<String>? skills,
    List<ProjectEntry>? projects,
    List<String>? certifications,
    List<String>? achievements,
    List<String>? languages,
    List<String>? hobbies,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.savedPdfPath,
  })  : personalInfo = personalInfo ?? PersonalInfo(),
        education = education ?? [],
        experience = experience ?? [],
        skills = skills ?? [],
        projects = projects ?? [],
        certifications = certifications ?? [],
        achievements = achievements ?? [],
        languages = languages ?? [],
        hobbies = hobbies ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory ResumeModel.fromJson(String jsonStr) {
    final m = json.decode(jsonStr) as Map<String, dynamic>;
    return ResumeModel(
      id: m['id'] ?? '',
      templateId: m['templateId'] ?? '',
      templateTitle: m['templateTitle'] ?? '',
      personalInfo: PersonalInfo.fromMap(
          m['personalInfo'] as Map<String, dynamic>? ?? {}),
      objective: m['objective'] ?? '',
      school10th: m['school10th'] != null
          ? EducationEntry.fromMap(m['school10th'] as Map<String, dynamic>)
          : null,
      school12th: m['school12th'] != null
          ? EducationEntry.fromMap(m['school12th'] as Map<String, dynamic>)
          : null,
      education: (m['education'] as List? ?? [])
          .map((e) => EducationEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      experience: (m['experience'] as List? ?? [])
          .map((e) => ExperienceEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      skills: List<String>.from(m['skills'] ?? []),
      projects: (m['projects'] as List? ?? [])
          .map((e) => ProjectEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      certifications: List<String>.from(m['certifications'] ?? []),
      achievements: List<String>.from(m['achievements'] ?? []),
      languages: List<String>.from(m['languages'] ?? []),
      hobbies: List<String>.from(m['hobbies'] ?? []),
      createdAt:
          DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt:
          DateTime.tryParse(m['updatedAt'] ?? '') ?? DateTime.now(),
      savedPdfPath: m['savedPdfPath'],
    );
  }

  String toJson() => json.encode({
        'id': id,
        'templateId': templateId,
        'templateTitle': templateTitle,
        'personalInfo': personalInfo.toMap(),
        'objective': objective,
        'school10th': school10th?.toMap(),
        'school12th': school12th?.toMap(),
        'education': education.map((e) => e.toMap()).toList(),
        'experience': experience.map((e) => e.toMap()).toList(),
        'skills': skills,
        'projects': projects.map((e) => e.toMap()).toList(),
        'certifications': certifications,
        'achievements': achievements,
        'languages': languages,
        'hobbies': hobbies,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'savedPdfPath': savedPdfPath,
      });
}
