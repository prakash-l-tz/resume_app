import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../models/resume_model.dart';
import '../../providers/resume_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_header.dart';

class ResumeBuilderScreen extends StatefulWidget {
  const ResumeBuilderScreen({super.key});

  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;
  late List<String> _sections;
  final _formKey = GlobalKey<FormState>();

  // Controllers for personal info
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _linkedinCtrl = TextEditingController();
  final _githubCtrl = TextEditingController();
  final _portfolioCtrl = TextEditingController();

  // Objective
  final _objectiveCtrl = TextEditingController();

  // School Education
  final _s10SchoolCtrl = TextEditingController();
  final _s10GradeCtrl = TextEditingController();
  final _s10YearCtrl = TextEditingController();

  final _s12SchoolCtrl = TextEditingController();
  final _s12GradeCtrl = TextEditingController();
  final _s12YearCtrl = TextEditingController();

  // Education list
  List<Map<String, TextEditingController>> _eduControllers = [];

  // Experience list
  List<Map<String, TextEditingController>> _expControllers = [];
  List<bool> _isCurrentJob = [];

  // Skills
  final _skillCtrl = TextEditingController();
  List<String> _skills = [];

  // Projects
  List<Map<String, TextEditingController>> _projControllers = [];

  // List sections (certifications, achievements, languages, hobbies)
  final _certCtrl = TextEditingController();
  List<String> _certs = [];
  final _achieveCtrl = TextEditingController();
  List<String> _achievements = [];
  final _langCtrl = TextEditingController();
  List<String> _languages = [];
  final _hobbyCtrl = TextEditingController();
  List<String> _hobbies = [];

  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    final template = context.read<ResumeProvider>().currentTemplate;
    _sections = template?.sections ?? [AppConstants.sectionPersonal];
    _addEdu();
    _addExp();
    _addProj();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _linkedinCtrl.dispose();
    _githubCtrl.dispose();
    _portfolioCtrl.dispose();
    _objectiveCtrl.dispose();
    _skillCtrl.dispose();
    _certCtrl.dispose();
    _achieveCtrl.dispose();
    _langCtrl.dispose();
    _hobbyCtrl.dispose();
    _s10SchoolCtrl.dispose();
    _s10GradeCtrl.dispose();
    _s10YearCtrl.dispose();
    _s12SchoolCtrl.dispose();
    _s12GradeCtrl.dispose();
    _s12YearCtrl.dispose();
    _disposeControllerList(_eduControllers);
    _disposeControllerList(_expControllers);
    _disposeControllerList(_projControllers);
    super.dispose();
  }

  void _disposeControllerList(List<Map<String, TextEditingController>> list) {
    for (final m in list) {
      for (final c in m.values) {
        c.dispose();
      }
    }
  }

  void _addEdu() {
    _eduControllers.add({
      'institution': TextEditingController(),
      'degree': TextEditingController(),
      'field': TextEditingController(),
      'startYear': TextEditingController(),
      'endYear': TextEditingController(),
      'grade': TextEditingController(),
    });
  }

  void _addExp() {
    _expControllers.add({
      'company': TextEditingController(),
      'role': TextEditingController(),
      'startDate': TextEditingController(),
      'endDate': TextEditingController(),
      'description': TextEditingController(),
    });
    _isCurrentJob.add(false);
  }

  void _addProj() {
    _projControllers.add({
      'title': TextEditingController(),
      'description': TextEditingController(),
      'technologies': TextEditingController(),
      'link': TextEditingController(),
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: source, maxWidth: 800, imageQuality: 85);
    if (picked == null) return;
    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Photo',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Crop Photo',
          aspectRatioLockEnabled: true,
        ),
      ],
    );
    if (cropped != null && mounted) {
      setState(() => _profileImagePath = cropped.path);
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Select Profile Photo',
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ImageSourceTile(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ImageSourceTile(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _syncToProvider() {
    final provider = context.read<ResumeProvider>();

    final info = PersonalInfo(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      address: _addressCtrl.text,
      profileImagePath: _profileImagePath,
      linkedin: _linkedinCtrl.text.isEmpty ? null : _linkedinCtrl.text,
      github: _githubCtrl.text.isEmpty ? null : _githubCtrl.text,
      portfolio: _portfolioCtrl.text.isEmpty ? null : _portfolioCtrl.text,
    );

    provider.updatePersonalInfo(info);
    provider.updateObjective(_objectiveCtrl.text);

    provider.updateSchool10th(_s10SchoolCtrl.text.isNotEmpty
        ? EducationEntry(
            institution: _s10SchoolCtrl.text,
            grade: _s10GradeCtrl.text,
            endYear: _s10YearCtrl.text,
            degree: '10th Standard',
          )
        : null);

    provider.updateSchool12th(_s12SchoolCtrl.text.isNotEmpty
        ? EducationEntry(
            institution: _s12SchoolCtrl.text,
            grade: _s12GradeCtrl.text,
            endYear: _s12YearCtrl.text,
            degree: '12th Standard',
          )
        : null);

    provider.updateEducation(_eduControllers
        .map((m) => EducationEntry(
              institution: m['institution']!.text,
              degree: m['degree']!.text,
              field: m['field']!.text,
              startYear: m['startYear']!.text,
              endYear: m['endYear']!.text,
              grade: m['grade']!.text.isEmpty ? null : m['grade']!.text,
            ))
        .where((e) => e.institution.isNotEmpty || e.degree.isNotEmpty)
        .toList());

    provider.updateExperience(_expControllers
        .asMap()
        .entries
        .map((entry) {
          final i = entry.key;
          final m = entry.value;
          return ExperienceEntry(
            company: m['company']!.text,
            role: m['role']!.text,
            startDate: m['startDate']!.text,
            endDate: m['endDate']!.text,
            description: m['description']!.text,
            isCurrent: _isCurrentJob[i],
          );
        })
        .where((e) => e.company.isNotEmpty || e.role.isNotEmpty)
        .toList());

    provider.updateSkills(_skills);

    provider.updateProjects(_projControllers
        .map((m) => ProjectEntry(
              title: m['title']!.text,
              description: m['description']!.text,
              technologies: m['technologies']!.text,
              link: m['link']!.text.isEmpty ? null : m['link']!.text,
            ))
        .where((p) => p.title.isNotEmpty)
        .toList());

    provider.updateCertifications(_certs);
    provider.updateAchievements(_achievements);
    provider.updateLanguages(_languages);
    provider.updateHobbies(_hobbies);
  }

  Future<void> _goToPreview() async {
    _syncToProvider();
    final provider = context.read<ResumeProvider>();
    await provider.saveCurrentResume();
    if (mounted) {
      Navigator.pushNamed(context, AppConstants.routePreview);
    }
  }

  void _nextPage() {
    if (_currentPage < _sections.length - 1) {
      _pageCtrl.nextPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut);
    } else {
      _goToPreview();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageCtrl.previousPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final template = context.watch<ResumeProvider>().currentTemplate;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(template?.title ?? 'Resume Builder',
            style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
            onPressed: _goToPreview,
            child: Text('Preview',
                style: GoogleFonts.poppins(
                    color: AppColors.primaryEnd,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressBar(template?.gradientColors),

          // Page indicator
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SmoothPageIndicator(
              controller: _pageCtrl,
              count: _sections.length,
              effect: ExpandingDotsEffect(
                activeDotColor: template?.gradientColors.first ?? AppColors.primary,
                dotColor: Colors.grey.shade300,
                dotHeight: 6,
                dotWidth: 6,
                expansionFactor: 3,
              ),
            ),
          ),

          // Form Pages
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView.builder(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _sections.length,
                itemBuilder: (_, i) => _buildSection(_sections[i]),
              ),
            ),
          ),

          // Navigation Buttons
          _buildNavButtons(template?.gradientColors),
        ],
      ),
    );
  }

  Widget _buildProgressBar(List<Color>? colors) {
    final progress = _sections.isEmpty
        ? 0.0
        : (_currentPage + 1) / _sections.length;
    return Container(
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: Colors.grey.shade200,
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: colors ?? [AppColors.primaryStart, AppColors.primaryEnd]),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildNavButtons(List<Color>? colors) {
    final isLast = _currentPage == _sections.length - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlineGradientButton(
                label: 'Back',
                icon: Icons.arrow_back_rounded,
                onPressed: _prevPage,
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: GradientButton(
              label: isLast ? 'Preview Resume' : 'Next Section',
              icon: isLast
                  ? Icons.visibility_rounded
                  : Icons.arrow_forward_rounded,
              colors: colors,
              onPressed: _nextPage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String section) {
    switch (section) {
      case AppConstants.sectionPersonal:
        return _buildPersonalSection();
      case AppConstants.sectionObjective:
        return _buildObjectiveSection();
      case AppConstants.sectionEducation:
        return _buildEducationSection();
      case AppConstants.sectionExperience:
        return _buildExperienceSection();
      case AppConstants.sectionSkills:
        return _buildSkillsSection();
      case AppConstants.sectionProjects:
        return _buildProjectsSection();
      case AppConstants.sectionCertifications:
        return _buildListSection('Certifications',
            Icons.workspace_premium_rounded, _certCtrl, _certs,
            (v) => setState(() => _certs = v));
      case AppConstants.sectionAchievements:
        return _buildListSection('Achievements',
            Icons.emoji_events_rounded, _achieveCtrl, _achievements,
            (v) => setState(() => _achievements = v));
      case AppConstants.sectionLanguages:
        return _buildListSection('Languages',
            Icons.language_rounded, _langCtrl, _languages,
            (v) => setState(() => _languages = v));
      case AppConstants.sectionHobbies:
        return _buildListSection('Hobbies & Interests',
            Icons.interests_rounded, _hobbyCtrl, _hobbies,
            (v) => setState(() => _hobbies = v));
      default:
        return const SizedBox();
    }
  }

  Widget _buildPersonalSection() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Profile Image Picker
          Center(
            child: GestureDetector(
              onTap: _showImagePicker,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    backgroundImage: _profileImagePath != null
                        ? FileImage(File(_profileImagePath!))
                        : null,
                    child: _profileImagePath == null
                        ? const Icon(Icons.person_rounded,
                            size: 52, color: AppColors.primary)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primaryStart, AppColors.primaryEnd],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn().scale(),
          const SizedBox(height: 20),
          FormSectionCard(
            title: 'Personal Information',
            icon: Icons.person_rounded,
            children: [
              SectionTextField(
                  label: 'Full Name *',
                  hint: 'e.g. John Doe',
                  controller: _nameCtrl,
                  validator: AppValidators.name),
              SectionTextField(
                  label: 'Email Address *',
                  hint: 'john@example.com',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.email),
              SectionTextField(
                  label: 'Phone Number',
                  hint: '+1 234 567 8900',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone),
              SectionTextField(
                  label: 'Address / Location',
                  hint: 'City, State, Country',
                  controller: _addressCtrl),
            ],
          ),
          FormSectionCard(
            title: 'Online Presence',
            icon: Icons.link_rounded,
            children: [
              SectionTextField(
                  label: 'LinkedIn URL',
                  hint: 'linkedin.com/in/username',
                  controller: _linkedinCtrl),
              SectionTextField(
                  label: 'GitHub URL',
                  hint: 'github.com/username',
                  controller: _githubCtrl),
              SectionTextField(
                  label: 'Portfolio / Website',
                  hint: 'yourportfolio.com',
                  controller: _portfolioCtrl),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildObjectiveSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: FormSectionCard(
        title: 'Career Objective',
        icon: Icons.flag_rounded,
        children: [
          Text(
            'Write a compelling 2-3 sentence career objective that highlights your goals and value.',
            style: GoogleFonts.inter(
                fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          SectionTextField(
            label: 'Career Objective',
            hint:
                'A motivated graduate seeking opportunities to apply skills in...',
            controller: _objectiveCtrl,
            maxLines: 5,
          ),
        ],
      ),
    );
  }

  Widget _buildEducationSection() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          FormSectionCard(
            title: '10th Standard',
            icon: Icons.school_outlined,
            children: [
              SectionTextField(
                  label: 'School Name',
                  hint: 'e.g. St. Mary\'s School',
                  controller: _s10SchoolCtrl),
              Row(children: [
                Expanded(
                  child: SectionTextField(
                      label: 'Percentage/CGPA',
                      hint: 'e.g. 92% or 9.5',
                      controller: _s10GradeCtrl),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SectionTextField(
                      label: 'Year of Completion',
                      hint: 'e.g. 2018',
                      controller: _s10YearCtrl,
                      keyboardType: TextInputType.number),
                ),
              ]),
            ],
          ),
          FormSectionCard(
            title: '12th Standard',
            icon: Icons.school_outlined,
            children: [
              SectionTextField(
                  label: 'School Name',
                  hint: 'e.g. St. Xavier\'s School',
                  controller: _s12SchoolCtrl),
              Row(children: [
                Expanded(
                  child: SectionTextField(
                      label: 'Percentage/CGPA',
                      hint: 'e.g. 88% or 8.8',
                      controller: _s12GradeCtrl),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SectionTextField(
                      label: 'Year of Completion',
                      hint: 'e.g. 2020',
                      controller: _s12YearCtrl,
                      keyboardType: TextInputType.number),
                ),
              ]),
            ],
          ),
          ..._eduControllers.asMap().entries.map((entry) {
            final i = entry.key;
            final m = entry.value;
            return FormSectionCard(
              title: 'Education ${_eduControllers.length > 1 ? i + 1 : ''}',
              icon: Icons.school_rounded,
              headerTrailing: i > 0
                  ? IconButton(
                      icon: const Icon(Icons.delete_rounded,
                          color: Colors.white, size: 18),
                      onPressed: () => setState(() {
                        _disposeControllerList([_eduControllers.removeAt(i)]);
                      }),
                    )
                  : null,
              children: [
                SectionTextField(
                    label: 'Institution Name',
                    hint: 'University / College Name',
                    controller: m['institution']!),
                SectionTextField(
                    label: 'Degree / Certificate',
                    hint: 'B.Tech / B.Sc / MBA',
                    controller: m['degree']!),
                SectionTextField(
                    label: 'Field of Study',
                    hint: 'Computer Science / Finance',
                    controller: m['field']!),
                Row(children: [
                  Expanded(
                    child: SectionTextField(
                        label: 'Start Year',
                        hint: '2020',
                        controller: m['startYear']!,
                        keyboardType: TextInputType.number),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SectionTextField(
                        label: 'End Year',
                        hint: '2024',
                        controller: m['endYear']!,
                        keyboardType: TextInputType.number),
                  ),
                ]),
                SectionTextField(
                    label: 'Grade / CGPA (optional)',
                    hint: '8.5 / 10',
                    controller: m['grade']!),
              ],
            );
          }),
          TextButton.icon(
            onPressed: () => setState(_addEdu),
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary),
            label: Text('Add Another Education',
                style: GoogleFonts.poppins(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceSection() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          ..._expControllers.asMap().entries.map((entry) {
            final i = entry.key;
            final m = entry.value;
            return FormSectionCard(
              title: 'Experience ${_expControllers.length > 1 ? i + 1 : ''}',
              icon: Icons.work_rounded,
              headerTrailing: i > 0
                  ? IconButton(
                      icon: const Icon(Icons.delete_rounded,
                          color: Colors.white, size: 18),
                      onPressed: () => setState(() {
                        _disposeControllerList([_expControllers.removeAt(i)]);
                        _isCurrentJob.removeAt(i);
                      }),
                    )
                  : null,
              children: [
                SectionTextField(
                    label: 'Company Name',
                    hint: 'Google, Infosys...',
                    controller: m['company']!),
                SectionTextField(
                    label: 'Role / Position',
                    hint: 'Software Engineer',
                    controller: m['role']!),
                Row(children: [
                  Expanded(
                    child: SectionTextField(
                        label: 'Start Date',
                        hint: 'Jan 2022',
                        controller: m['startDate']!),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SectionTextField(
                        label: 'End Date',
                        hint:
                            _isCurrentJob[i] ? 'Present' : 'Dec 2023',
                        controller: m['endDate']!,
                        enabled: !_isCurrentJob[i]),
                  ),
                ]),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Currently Working Here',
                      style: GoogleFonts.inter(fontSize: 13)),
                  value: _isCurrentJob[i],
                  onChanged: (v) => setState(() {
                    _isCurrentJob[i] = v ?? false;
                    if (v == true) m['endDate']!.text = 'Present';
                  }),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                SectionTextField(
                  label: 'Responsibilities & Achievements',
                  hint: 'Describe what you did and accomplished...',
                  controller: m['description']!,
                  maxLines: 4,
                ),
              ],
            );
          }),
          TextButton.icon(
            onPressed: () => setState(_addExp),
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary),
            label: Text('Add Another Experience',
                style: GoogleFonts.poppins(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: FormSectionCard(
        title: 'Skills',
        icon: Icons.psychology_rounded,
        children: [
          Text('Add skills relevant to the role',
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _skillCtrl,
                  decoration: InputDecoration(
                    hintText: 'Type a skill...',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  onSubmitted: (_) => _addSkill(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addSkill,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_skills.isEmpty)
            Center(
              child: Text('No skills added yet',
                  style: GoogleFonts.inter(color: AppColors.textMuted)),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills
                  .map((s) => Chip(
                        label: Text(s),
                        onDeleted: () =>
                            setState(() => _skills.remove(s)),
                        backgroundColor: AppColors.primary.withOpacity(0.12),
                        labelStyle: const TextStyle(color: AppColors.primary),
                        deleteIconColor: AppColors.primary,
                        side: BorderSide.none,
                      ))
                  .toList(),
            ),
          const SizedBox(height: 16),
          // Quick add common skills
          Text('Quick Add:',
              style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              'Communication',
              'Teamwork',
              'Problem Solving',
              'Leadership',
              'MS Office',
              'Time Management',
            ]
                .map((s) => GestureDetector(
                      onTap: () {
                        if (!_skills.contains(s)) {
                          setState(() => _skills.add(s));
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.primary),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(s,
                            style: GoogleFonts.inter(
                                fontSize: 11, color: AppColors.primary)),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  void _addSkill() {
    final s = _skillCtrl.text.trim();
    if (s.isNotEmpty && !_skills.contains(s)) {
      setState(() => _skills.add(s));
      _skillCtrl.clear();
    }
  }

  Widget _buildProjectsSection() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          ..._projControllers.asMap().entries.map((entry) {
            final i = entry.key;
            final m = entry.value;
            return FormSectionCard(
              title: 'Project ${_projControllers.length > 1 ? i + 1 : ''}',
              icon: Icons.folder_special_rounded,
              headerTrailing: i > 0
                  ? IconButton(
                      icon: const Icon(Icons.delete_rounded,
                          color: Colors.white, size: 18),
                      onPressed: () => setState(() {
                        _disposeControllerList([_projControllers.removeAt(i)]);
                      }),
                    )
                  : null,
              children: [
                SectionTextField(
                    label: 'Project Title',
                    hint: 'E-commerce App / Portfolio Website',
                    controller: m['title']!),
                SectionTextField(
                    label: 'Technologies Used',
                    hint: 'Flutter, Firebase, Node.js',
                    controller: m['technologies']!),
                SectionTextField(
                  label: 'Description',
                  hint: 'What the project does and your role...',
                  controller: m['description']!,
                  maxLines: 3,
                ),
                SectionTextField(
                    label: 'Project Link (optional)',
                    hint: 'github.com/username/project',
                    controller: m['link']!),
              ],
            );
          }),
          TextButton.icon(
            onPressed: () => setState(_addProj),
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary),
            label: Text('Add Another Project',
                style: GoogleFonts.poppins(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection(String title, IconData icon,
      TextEditingController ctrl, List<String> items,
      ValueChanged<List<String>> onUpdate) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: FormSectionCard(
        title: title,
        icon: icon,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  decoration: InputDecoration(
                    hintText: 'Add $title...',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  onSubmitted: (_) {
                    final s = ctrl.text.trim();
                    if (s.isNotEmpty) {
                      onUpdate([...items, s]);
                      ctrl.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final s = ctrl.text.trim();
                  if (s.isNotEmpty) {
                    onUpdate([...items, s]);
                    ctrl.clear();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Center(
              child: Text('Nothing added yet',
                  style: GoogleFonts.inter(color: AppColors.textMuted)),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (_, i) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('${i + 1}',
                        style: GoogleFonts.poppins(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                ),
                title: Text(items[i],
                    style: GoogleFonts.inter(fontSize: 14)),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded,
                      color: AppColors.error, size: 20),
                  onPressed: () {
                    final updated = [...items];
                    updated.removeAt(i);
                    onUpdate(updated);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ImageSourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ImageSourceTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 32),
            const SizedBox(height: 8),
            Text(label,
                style: GoogleFonts.poppins(
                    color: AppColors.primary, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
