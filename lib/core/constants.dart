class AppConstants {
  static const String appName    = 'Resume App';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Build Your Career Story';
  static const String resumeFolder = 'Resume App';

  // SharedPreferences keys
  static const String prefThemeMode        = 'theme_mode';
  static const String prefCurrentUserEmail = 'current_user_email';
  static const String prefIsLoggedIn       = 'is_logged_in';

  // Hive box names
  static const String boxUsers    = 'users';
  static const String boxResumes  = 'resumes';
  static const String boxSettings = 'settings';

  // Template IDs
  static const String templateCollege      = 'college_student';
  static const String templateInternship   = 'internship';
  static const String templateFresher      = 'fresher';
  static const String templateOffice       = 'office_job';
  static const String templateDeveloper    = 'software_developer';
  static const String templateHR           = 'hr';
  static const String templateTeacher      = 'teacher';
  static const String templateDesigner     = 'designer';
  static const String templateMarketing    = 'marketing';
  static const String templateProfessional = 'professional';

  // Section keys
  static const String sectionPersonal       = 'personal';
  static const String sectionObjective      = 'objective';
  static const String sectionEducation      = 'education';
  static const String sectionExperience     = 'experience';
  static const String sectionSkills         = 'skills';
  static const String sectionProjects       = 'projects';
  static const String sectionCertifications = 'certifications';
  static const String sectionLanguages      = 'languages';
  static const String sectionHobbies        = 'hobbies';
  static const String sectionAchievements   = 'achievements';

  // Routes
  static const String routeSplash   = '/';
  static const String routeLogin    = '/login';
  static const String routeSignup   = '/signup';
  static const String routeHome     = '/home';
  static const String routeBuilder  = '/builder';
  static const String routePreview  = '/preview';
  static const String routeSaved    = '/saved';
  static const String routeSettings = '/settings';
}
