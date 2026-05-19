import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/resume_model.dart';
import 'storage_service.dart';

class PdfService {
  static PdfService? _instance;
  PdfService._();
  static PdfService get instance => _instance ??= PdfService._();

  static const PdfColor _primary = PdfColor.fromInt(0xFF6C3BDB);
  static const PdfColor _secondary = PdfColor.fromInt(0xFF9C5BF5);
  static const PdfColor _dark = PdfColor.fromInt(0xFF1A1535);
  static const PdfColor _gray = PdfColor.fromInt(0xFF6B7280);
  static const PdfColor _light = PdfColor.fromInt(0xFFF3F4F6);
  static const PdfColor _white = PdfColor.fromInt(0xFFFFFFFF);

  Future<File> generateAndSave(ResumeModel resume) async {
    final pdf = await _buildPdf(resume);
    final bytes = await pdf.save();
    return _saveToFile(bytes, resume);
  }

  Future<Uint8List> generateBytes(ResumeModel resume) async {
    final pdf = await _buildPdf(resume);
    return pdf.save();
  }

  Future<pw.Document> _buildPdf(ResumeModel resume) async {
    final doc = pw.Document();
    final info = resume.personalInfo;

    pw.MemoryImage? profileImage;
    if (info.profileImagePath != null) {
      final file = File(info.profileImagePath!);
      if (await file.exists()) {
        profileImage = pw.MemoryImage(await file.readAsBytes());
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (ctx) => [
          _buildHeader(info, profileImage),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (resume.objective.isNotEmpty) _buildObjective(resume.objective),
                _buildEducationSection(resume),
                if (resume.experience.isNotEmpty) _buildExperience(resume.experience),
                if (resume.skills.isNotEmpty) _buildSkills(resume.skills),
                if (resume.projects.isNotEmpty) _buildProjects(resume.projects),
                if (resume.certifications.isNotEmpty)
                  _buildListSection('Certifications', null, resume.certifications),
                if (resume.achievements.isNotEmpty)
                  _buildListSection('Achievements', null, resume.achievements),
                if (resume.languages.isNotEmpty)
                  _buildTagsSection('Languages', resume.languages),
                if (resume.hobbies.isNotEmpty)
                  _buildTagsSection('Hobbies & Interests', resume.hobbies),
                _buildSignature(resume),
              ],
            ),
          ),
        ],
      ),
    );
    return doc;
  }

  pw.Widget _buildEducationSection(ResumeModel resume) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Education'),
        if (resume.school10th != null) _buildEducationCard(resume.school10th!),
        if (resume.school12th != null) _buildEducationCard(resume.school12th!),
        ...resume.education.map((e) => _buildEducationCard(e)),
      ],
    );
  }

  pw.Widget _buildEducationCard(EducationEntry e) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          left: const pw.BorderSide(color: _primary, width: 3),
        ),
        color: _light,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(e.degree,
                  style: pw.TextStyle(
                      fontSize: 11, fontWeight: pw.FontWeight.bold, color: _dark)),
              pw.Text(e.endYear,
                  style: const pw.TextStyle(fontSize: 9, color: _gray)),
            ],
          ),
          pw.Text(e.institution,
              style: const pw.TextStyle(fontSize: 10, color: _gray)),
          if (e.field.isNotEmpty)
            pw.Text(e.field,
                style: const pw.TextStyle(fontSize: 9, color: _gray)),
          if (e.grade?.isNotEmpty == true)
            pw.Text('Percentage/CGPA: ${e.grade}',
                style: pw.TextStyle(
                    fontSize: 9,
                    color: _primary,
                    fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  pw.Widget _buildSignature(ResumeModel resume) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 40, bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Divider(color: _dark, thickness: 1, indent: 300),
          pw.SizedBox(height: 5),
          pw.Text('Signature / Name',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _dark)),
          pw.Text(resume.personalInfo.name,
              style: const pw.TextStyle(fontSize: 9, color: _gray)),
        ],
      ),
    );
  }

  pw.Widget _buildHeader(PersonalInfo info, pw.MemoryImage? image) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(32),
      decoration: const pw.BoxDecoration(
        gradient: pw.LinearGradient(
          colors: [_primary, _secondary],
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
        ),
      ),
      child: pw.Row(
        children: [
          if (image != null) ...[
            pw.ClipOval(
              child: pw.Image(image, width: 80, height: 80, fit: pw.BoxFit.cover),
            ),
            pw.SizedBox(width: 20),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  info.name.isEmpty ? 'Your Name' : info.name,
                  style: pw.TextStyle(
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                    color: _white,
                  ),
                ),
                pw.SizedBox(height: 8),
                if (info.email.isNotEmpty)
                  _headerContact('✉  ${info.email}'),
                if (info.phone.isNotEmpty)
                  _headerContact('📞  ${info.phone}'),
                if (info.address.isNotEmpty)
                  _headerContact('📍  ${info.address}'),
                pw.Row(
                  children: [
                    if (info.linkedin?.isNotEmpty == true)
                      _headerLink('LinkedIn', info.linkedin!),
                    if (info.github?.isNotEmpty == true)
                      _headerLink('GitHub', info.github!),
                    if (info.portfolio?.isNotEmpty == true)
                      _headerLink('Portfolio', info.portfolio!),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _headerContact(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 10, color: _white),
      ),
    );
  }

  pw.Widget _headerLink(String label, String url) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(right: 12, top: 4),
      child: pw.Text(
        '$label: $url',
        style: const pw.TextStyle(
            fontSize: 9, color: PdfColor.fromInt(0xFFDDD6FE)),
      ),
    );
  }

  pw.Widget _sectionTitle(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 16),
        pw.Text(
          title.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
            color: _primary,
            letterSpacing: 1.5,
          ),
        ),
        pw.Container(
          margin: const pw.EdgeInsets.only(top: 4, bottom: 12),
          height: 2,
          color: _primary,
        ),
      ],
    );
  }

  pw.Widget _buildObjective(String objective) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Career Objective'),
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: _light,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Text(
            objective,
            style: const pw.TextStyle(fontSize: 10, color: _dark, lineSpacing: 4),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildEducation(List<EducationEntry> education) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Education'),
        ...education.map((e) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: const pw.BorderSide(color: _primary, width: 3),
                ),
                color: _light,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(e.degree,
                          style: pw.TextStyle(
                              fontSize: 11, fontWeight: pw.FontWeight.bold, color: _dark)),
                      pw.Text('${e.startYear} – ${e.endYear}',
                          style: const pw.TextStyle(fontSize: 9, color: _gray)),
                    ],
                  ),
                  pw.Text(e.institution,
                      style: const pw.TextStyle(fontSize: 10, color: _gray)),
                  if (e.field.isNotEmpty)
                    pw.Text(e.field,
                        style: const pw.TextStyle(fontSize: 9, color: _gray)),
                  if (e.grade?.isNotEmpty == true)
                    pw.Text('Percentage/CGPA: ${e.grade}',
                        style: pw.TextStyle(
                            fontSize: 9,
                            color: _primary,
                            fontWeight: pw.FontWeight.bold)),
                ],
              ),
            )),
      ],
    );
  }

  pw.Widget _buildExperience(List<ExperienceEntry> experience) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Work Experience'),
        ...experience.map((e) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 12),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(e.role,
                          style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold,
                              color: _dark)),
                      pw.Text(
                          e.isCurrent
                              ? '${e.startDate} – Present'
                              : '${e.startDate} – ${e.endDate}',
                          style: const pw.TextStyle(fontSize: 9, color: _gray)),
                    ],
                  ),
                  pw.Text(e.company,
                      style: pw.TextStyle(
                          fontSize: 10,
                          color: _primary,
                          fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  if (e.description.isNotEmpty)
                    pw.Text(e.description,
                        style: const pw.TextStyle(fontSize: 9, color: _gray, lineSpacing: 3)),
                ],
              ),
            )),
      ],
    );
  }

  pw.Widget _buildSkills(List<String> skills) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Skills'),
        pw.Wrap(
          spacing: 8,
          runSpacing: 6,
          children: skills
              .map((s) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: pw.BoxDecoration(
                      color: _primary,
                      borderRadius: pw.BorderRadius.circular(20),
                    ),
                    child: pw.Text(s,
                        style: const pw.TextStyle(
                            fontSize: 9, color: _white)),
                  ))
              .toList(),
        ),
      ],
    );
  }

  pw.Widget _buildProjects(List<ProjectEntry> projects) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Projects'),
        ...projects.map((p) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: _light,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(p.title,
                      style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: _dark)),
                  if (p.technologies.isNotEmpty)
                    pw.Text('Tech: ${p.technologies}',
                        style: const pw.TextStyle(fontSize: 9, color: _primary)),
                  pw.SizedBox(height: 4),
                  pw.Text(p.description,
                      style: const pw.TextStyle(fontSize: 9, color: _gray, lineSpacing: 3)),
                ],
              ),
            )),
      ],
    );
  }

  pw.Widget _buildListSection(String title, Object? icon, List<String> items) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle(title),
        ...items.map((item) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                children: [
                  pw.Container(
                    width: 6,
                    height: 6,
                    margin: const pw.EdgeInsets.only(right: 8, top: 2),
                    decoration: pw.BoxDecoration(
                      color: _primary,
                      shape: pw.BoxShape.circle,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(item,
                        style: const pw.TextStyle(fontSize: 10, color: _dark)),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  pw.Widget _buildTagsSection(String title, List<String> items) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle(title),
        pw.Wrap(
          spacing: 8,
          runSpacing: 6,
          children: items
              .map((s) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: pw.BoxDecoration(
                      border: const pw.Border.fromBorderSide(
                          pw.BorderSide(color: _primary)),
                      borderRadius: pw.BorderRadius.circular(20),
                    ),
                    child: pw.Text(s,
                        style: const pw.TextStyle(
                            fontSize: 9, color: _primary)),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Future<File> _saveToFile(Uint8List bytes, ResumeModel resume) async {
    final dir = await StorageService.instance.getResumeAppDir();
    final name = resume.personalInfo.name.isEmpty
        ? 'resume'
        : resume.personalInfo.name.toLowerCase().replaceAll(' ', '_');
    final date = DateFormat('yyyyMMdd').format(DateTime.now());
    final fileName = 'resume_${name}_$date.pdf';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file;
  }
}
