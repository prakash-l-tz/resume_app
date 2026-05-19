import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_filex/open_filex.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_colors.dart';
import '../../models/resume_model.dart';
import '../../providers/resume_provider.dart';
import '../../services/pdf_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/gradient_button.dart';

class ResumePreviewScreen extends StatefulWidget {
  const ResumePreviewScreen({super.key});

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  bool _isGenerating = false;
  String? _savedPath;

  Future<void> _generatePdf() async {
    setState(() => _isGenerating = true);
    try {
      final path = await context.read<ResumeProvider>().generatePdf();
      if (path != null && mounted) {
        setState(() => _savedPath = path);
        AppHelpers.showSnackBar(
          context,
          'PDF saved successfully!',
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => OpenFilex.open(path),
          ),
        );
      } else if (mounted) {
        AppHelpers.showToast('Failed to generate PDF', isError: true);
      }
    } catch (e) {
      if (mounted) AppHelpers.showToast(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _printResume() async {
    final resume = context.read<ResumeProvider>().currentResume;
    if (resume == null) return;
    final bytes = await PdfService.instance.generateBytes(resume);
    await Printing.layoutPdf(onLayout: (_) => bytes);
  }

  Future<void> _shareResume() async {
    if (_savedPath == null) {
      await _generatePdf();
      if (_savedPath == null) return;
    }
    await Share.shareXFiles([XFile(_savedPath!)],
        subject: 'My Resume - ${context.read<ResumeProvider>().currentResume?.personalInfo.name}');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();
    final resume = provider.currentResume;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (resume == null) {
      return const Scaffold(body: Center(child: Text('No resume loaded')));
    }

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : const Color(0xFFE8E6F0),
      body: Column(
        children: [
          // ── Gradient header ────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(
                16, MediaQuery.of(context).padding.top + 12, 16, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryStart, AppColors.primaryEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                // Back button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 16),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resume Preview',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        resume.personalInfo.name.isEmpty
                            ? 'Your Resume'
                            : resume.personalInfo.name,
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Print
                _HeaderAction(
                  icon: Icons.print_rounded,
                  onTap: _printResume,
                  tooltip: 'Print',
                ),
                const SizedBox(width: 8),
                // Share
                _HeaderAction(
                  icon: Icons.share_rounded,
                  onTap: _shareResume,
                  tooltip: 'Share',
                ),
              ],
            ),
          ),
          // A4 Preview
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Container(
                  width: 360,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: _A4ResumeView(resume: resume),
                ),
              ).animate().fadeIn(duration: 400.ms),
            ),
          ),

          // Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              children: [
                if (_savedPath != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.success, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Saved: ${AppHelpers.pdfFileName(_savedPath!)}',
                            style: GoogleFonts.inter(
                                fontSize: 12, color: AppColors.success),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () => OpenFilex.open(_savedPath!),
                          child: Text('Open',
                              style: GoogleFonts.poppins(
                                  color: AppColors.primaryEnd, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: OutlineGradientButton(
                        label: 'Share',
                        icon: Icons.share_rounded,
                        onPressed: _shareResume,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        label: _savedPath == null
                            ? 'Download PDF'
                            : 'Re-Download PDF',
                        icon: Icons.download_rounded,
                        isLoading: _isGenerating,
                        onPressed: _isGenerating ? null : _generatePdf,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _HeaderAction(
      {required this.icon, required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _A4ResumeView extends StatelessWidget {
  final ResumeModel resume;

  const _A4ResumeView({required this.resume});

  @override
  Widget build(BuildContext context) {
    final info = resume.personalInfo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryStart, AppColors.primaryEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              if (info.profileImagePath != null &&
                  File(info.profileImagePath!).existsSync()) ...[
                ClipOval(
                  child: Image.file(File(info.profileImagePath!),
                      width: 64, height: 64, fit: BoxFit.cover),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.name.isEmpty ? 'Your Name' : info.name,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (info.email.isNotEmpty)
                      _HeaderDetail(Icons.email_outlined, info.email),
                    if (info.phone.isNotEmpty)
                      _HeaderDetail(Icons.phone_outlined, info.phone),
                    if (info.address.isNotEmpty)
                      _HeaderDetail(Icons.location_on_outlined, info.address),
                    Row(children: [
                      if (info.linkedin?.isNotEmpty == true)
                        _LinkChip('LinkedIn'),
                      if (info.github?.isNotEmpty == true)
                        _LinkChip('GitHub'),
                      if (info.portfolio?.isNotEmpty == true)
                        _LinkChip('Portfolio'),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Body
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (resume.objective.isNotEmpty) ...[
                _SectionTitle('Career Objective'),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(resume.objective,
                      style: GoogleFonts.inter(fontSize: 11, height: 1.5)),
                ),
                const SizedBox(height: 12),
              ],
              _buildEducationSection(resume),
              if (resume.experience.isNotEmpty) ...[
                _SectionTitle('Experience'),
                ...resume.experience.map((e) => _ExpCard(e)),
              ],
              if (resume.skills.isNotEmpty) ...[
                _SectionTitle('Skills'),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: resume.skills
                      .map((s) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(s,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],
              if (resume.projects.isNotEmpty) ...[
                _SectionTitle('Projects'),
                ...resume.projects.map((p) => _ProjectCard(p)),
              ],
              if (resume.certifications.isNotEmpty) ...[
                _SectionTitle('Certifications'),
                ...resume.certifications.map((c) => _BulletItem(c)),
                const SizedBox(height: 8),
              ],
              if (resume.achievements.isNotEmpty) ...[
                _SectionTitle('Achievements'),
                ...resume.achievements.map((a) => _BulletItem(a)),
                const SizedBox(height: 8),
              ],
              if (resume.languages.isNotEmpty) ...[
                _SectionTitle('Languages'),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: resume.languages
                      .map((l) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              border:
                                  Border.all(color: AppColors.primary),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(l,
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 10)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],
              if (resume.hobbies.isNotEmpty) ...[
                _SectionTitle('Interests'),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: resume.hobbies
                      .map((h) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(h,
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 10)),
                          ))
                      .toList(),
                ),
              ],
              _buildSignature(resume),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEducationSection(ResumeModel resume) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('Education'),
        if (resume.school10th != null) _EduCard(resume.school10th!),
        if (resume.school12th != null) _EduCard(resume.school12th!),
        ...resume.education.map((e) => _EduCard(e)),
      ],
    );
  }

  Widget _buildSignature(ResumeModel resume) {
    return Container(
      margin: const EdgeInsets.only(top: 40, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Divider(color: AppColors.textPrimary, thickness: 1, indent: 200),
          const SizedBox(height: 5),
          Text('Signature / Name',
              style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold)),
          Text(resume.personalInfo.name,
              style: GoogleFonts.inter(fontSize: 9, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(),
            style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: 1.2)),
        Container(height: 1.5, color: AppColors.primary, margin: const EdgeInsets.symmetric(vertical: 4)),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _HeaderDetail extends StatelessWidget {
  final IconData icon;
  final String text;
  const _HeaderDetail(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 10),
          const SizedBox(width: 4),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: Colors.white70, fontSize: 9),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _LinkChip extends StatelessWidget {
  final String label;
  const _LinkChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6, top: 3),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 8)),
    );
  }
}

class _EduCard extends StatelessWidget {
  final EducationEntry e;
  const _EduCard(this.e);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        border: const Border(left: BorderSide(color: AppColors.primary, width: 3)),
        color: AppColors.primary.withOpacity(0.04),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
              child: Text(e.degree,
                  style: GoogleFonts.poppins(
                      fontSize: 11, fontWeight: FontWeight.w600))),
          Text('${e.startYear}–${e.endYear}',
              style: GoogleFonts.inter(
                  fontSize: 9, color: AppColors.textSecondary)),
        ]),
        Text(e.institution,
            style: GoogleFonts.inter(
                fontSize: 10, color: AppColors.textSecondary)),
        if (e.field.isNotEmpty)
          Text(e.field,
              style: GoogleFonts.inter(
                  fontSize: 9, color: AppColors.textMuted)),
        if (e.grade?.isNotEmpty == true)
          Text('Percentage/CGPA: ${e.grade}',
              style: GoogleFonts.inter(
                  fontSize: 9, color: AppColors.primary,
                  fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _ExpCard extends StatelessWidget {
  final ExperienceEntry e;
  const _ExpCard(this.e);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
              child: Text(e.role,
                  style: GoogleFonts.poppins(
                      fontSize: 11, fontWeight: FontWeight.w600))),
          Text(e.isCurrent ? '${e.startDate}–Present' : '${e.startDate}–${e.endDate}',
              style: GoogleFonts.inter(
                  fontSize: 9, color: AppColors.textSecondary)),
        ]),
        Text(e.company,
            style: GoogleFonts.poppins(
                fontSize: 10, color: AppColors.primary,
                fontWeight: FontWeight.w500)),
        if (e.description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(e.description,
                style: GoogleFonts.inter(fontSize: 9, height: 1.4,
                    color: AppColors.textSecondary)),
          ),
      ]),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectEntry p;
  const _ProjectCard(this.p);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.title,
            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
        if (p.technologies.isNotEmpty)
          Text('Tech: ${p.technologies}',
              style: GoogleFonts.inter(
                  fontSize: 9, color: AppColors.primary)),
        if (p.description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(p.description,
                style: GoogleFonts.inter(fontSize: 9, height: 1.4,
                    color: AppColors.textSecondary)),
          ),
      ]),
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  const _BulletItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Container(
          width: 5,
          height: 5,
          margin: const EdgeInsets.only(right: 8, top: 1),
          decoration: const BoxDecoration(
              color: AppColors.primary, shape: BoxShape.circle),
        ),
        Expanded(
            child: Text(text,
                style: GoogleFonts.inter(fontSize: 10))),
      ]),
    );
  }
}
