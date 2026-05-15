import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/constants.dart';

class TemplateModel {
  final String id;
  final String title;
  final String category;
  final String description;
  final List<Color> gradientColors;
  final IconData icon;
  final List<String> sections;
  final String previewTag;

  const TemplateModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.gradientColors,
    required this.icon,
    required this.sections,
    required this.previewTag,
  });
}

class ResumeTemplates {
  static const List<String> categories = [
    'All',
    'Student',
    'Fresher',
    'Professional',
    'Tech',
    'Creative',
  ];

  static final List<TemplateModel> templates = [
    TemplateModel(
      id: AppConstants.templateCollege,
      title: 'College Student',
      category: 'Student',
      description: 'Perfect for undergraduate students showcasing academics & projects',
      gradientColors: AppColors.templateGradients[0],
      icon: Icons.school_rounded,
      previewTag: 'Academic',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionEducation,
        AppConstants.sectionSkills,
        AppConstants.sectionProjects,
        AppConstants.sectionCertifications,
        AppConstants.sectionLanguages,
        AppConstants.sectionHobbies,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateInternship,
      title: 'Internship Resume',
      category: 'Student',
      description: 'Tailored for internship applications with focused skill sets',
      gradientColors: AppColors.templateGradients[1],
      icon: Icons.work_outline_rounded,
      previewTag: 'Internship',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionSkills,
        AppConstants.sectionProjects,
        AppConstants.sectionAchievements,
        AppConstants.sectionEducation,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateFresher,
      title: 'Fresher Resume',
      category: 'Fresher',
      description: 'Ideal for fresh graduates entering the job market',
      gradientColors: AppColors.templateGradients[2],
      icon: Icons.person_add_rounded,
      previewTag: 'Entry Level',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionEducation,
        AppConstants.sectionSkills,
        AppConstants.sectionProjects,
        AppConstants.sectionCertifications,
        AppConstants.sectionAchievements,
        AppConstants.sectionLanguages,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateOffice,
      title: 'Office Job Resume',
      category: 'Professional',
      description: 'Structured format for corporate and office positions',
      gradientColors: AppColors.templateGradients[3],
      icon: Icons.business_center_rounded,
      previewTag: 'Corporate',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionExperience,
        AppConstants.sectionSkills,
        AppConstants.sectionEducation,
        AppConstants.sectionCertifications,
        AppConstants.sectionAchievements,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateDeveloper,
      title: 'Software Developer',
      category: 'Tech',
      description: 'Tech-focused with GitHub, portfolio & tech stack highlights',
      gradientColors: AppColors.templateGradients[4],
      icon: Icons.code_rounded,
      previewTag: 'Tech',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionSkills,
        AppConstants.sectionExperience,
        AppConstants.sectionProjects,
        AppConstants.sectionEducation,
        AppConstants.sectionCertifications,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateHR,
      title: 'HR Resume',
      category: 'Professional',
      description: 'Human resources focused with leadership & communication skills',
      gradientColors: AppColors.templateGradients[5],
      icon: Icons.people_rounded,
      previewTag: 'HR',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionExperience,
        AppConstants.sectionSkills,
        AppConstants.sectionEducation,
        AppConstants.sectionCertifications,
        AppConstants.sectionAchievements,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateTeacher,
      title: 'Teacher Resume',
      category: 'Professional',
      description: 'Education-oriented with teaching philosophy & curriculum focus',
      gradientColors: AppColors.templateGradients[6],
      icon: Icons.cast_for_education_rounded,
      previewTag: 'Education',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionExperience,
        AppConstants.sectionEducation,
        AppConstants.sectionSkills,
        AppConstants.sectionCertifications,
        AppConstants.sectionAchievements,
        AppConstants.sectionLanguages,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateDesigner,
      title: 'Designer Resume',
      category: 'Creative',
      description: 'Creative layout highlighting design portfolio & tools',
      gradientColors: AppColors.templateGradients[7],
      icon: Icons.palette_rounded,
      previewTag: 'Creative',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionSkills,
        AppConstants.sectionExperience,
        AppConstants.sectionProjects,
        AppConstants.sectionEducation,
        AppConstants.sectionCertifications,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateMarketing,
      title: 'Marketing Resume',
      category: 'Professional',
      description: 'Marketing & sales focused with campaign & analytics highlights',
      gradientColors: AppColors.templateGradients[8],
      icon: Icons.trending_up_rounded,
      previewTag: 'Marketing',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionExperience,
        AppConstants.sectionSkills,
        AppConstants.sectionAchievements,
        AppConstants.sectionEducation,
        AppConstants.sectionCertifications,
      ],
    ),
    TemplateModel(
      id: AppConstants.templateProfessional,
      title: 'Professional Resume',
      category: 'Professional',
      description: 'Executive-level polished resume for senior professionals',
      gradientColors: AppColors.templateGradients[9],
      icon: Icons.star_rounded,
      previewTag: 'Executive',
      sections: [
        AppConstants.sectionPersonal,
        AppConstants.sectionObjective,
        AppConstants.sectionExperience,
        AppConstants.sectionSkills,
        AppConstants.sectionEducation,
        AppConstants.sectionCertifications,
        AppConstants.sectionAchievements,
        AppConstants.sectionLanguages,
      ],
    ),
  ];

  static TemplateModel? findById(String id) {
    try {
      return templates.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<TemplateModel> filterByCategory(String category) {
    if (category == 'All') return templates;
    return templates.where((t) => t.category == category).toList();
  }
}
