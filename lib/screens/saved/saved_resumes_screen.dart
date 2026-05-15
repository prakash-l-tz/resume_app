import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../models/resume_model.dart';
import '../../providers/resume_provider.dart';
import '../../services/storage_service.dart';
import '../../utils/helpers.dart';

class SavedResumesScreen extends StatefulWidget {
  final bool isEmbedded;
  const SavedResumesScreen({super.key, this.isEmbedded = false});

  @override
  State<SavedResumesScreen> createState() => _SavedResumesScreenState();
}

class _SavedResumesScreenState extends State<SavedResumesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  List<FileSystemEntity> _pdfFiles = [];
  bool _loadingFiles = false;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadPdfs();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResumeProvider>().loadResumes();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPdfs() async {
    setState(() => _loadingFiles = true);
    _pdfFiles = await StorageService.instance.getSavedPdfs();
    if (mounted) setState(() => _loadingFiles = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              title: Text('Saved Resumes',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w600)),
            ),
      body: Column(
        children: [
          if (widget.isEmbedded) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 16, 16, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryStart, AppColors.primaryEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saved Resumes',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700)),
                  Text('Your resume collection',
                      style: GoogleFonts.inter(
                          color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
          ],

          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search resumes...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          // Tab Bar
          TabBar(
            controller: _tabCtrl,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            labelStyle: GoogleFonts.poppins(
                fontSize: 13, fontWeight: FontWeight.w600),
            unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: const [
              Tab(text: 'My Resumes'),
              Tab(text: 'PDF Files'),
            ],
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _ResumeListTab(searchQuery: _searchQuery),
                _PdfFilesTab(
                  files: _pdfFiles,
                  isLoading: _loadingFiles,
                  searchQuery: _searchQuery,
                  onRefresh: _loadPdfs,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumeListTab extends StatelessWidget {
  final String searchQuery;
  const _ResumeListTab({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();
    var resumes = provider.resumes;
    if (searchQuery.isNotEmpty) {
      resumes = resumes
          .where((r) =>
              r.personalInfo.name
                  .toLowerCase()
                  .contains(searchQuery.toLowerCase()) ||
              r.templateTitle
                  .toLowerCase()
                  .contains(searchQuery.toLowerCase()))
          .toList();
    }

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (resumes.isEmpty) {
      return _EmptyState(
        icon: Icons.description_outlined,
        title: searchQuery.isNotEmpty
            ? 'No results found'
            : 'No saved resumes',
        subtitle: searchQuery.isNotEmpty
            ? 'Try a different search'
            : 'Create your first resume from the Home tab',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => provider.loadResumes(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        itemCount: resumes.length,
        itemBuilder: (ctx, i) => _ResumeCard(
          resume: resumes[i],
          index: i,
        ),
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  final ResumeModel resume;
  final int index;

  const _ResumeCard({required this.resume, required this.index});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPdf = resume.savedPdfPath != null &&
        File(resume.savedPdfPath!).existsSync();

    return Animate(
      effects: [
        FadeEffect(duration: 300.ms, delay: (index * 60).ms),
        SlideEffect(
          begin: const Offset(0.1, 0),
          end: Offset.zero,
          duration: 300.ms,
          delay: (index * 60).ms,
        ),
      ],
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            context.read<ResumeProvider>().loadResume(resume);
            Navigator.pushNamed(context, AppConstants.routePreview);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryStart, AppColors.primaryEnd],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.description_rounded,
                      color: Colors.white, size: 26),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resume.personalInfo.name.isEmpty
                            ? 'Untitled Resume'
                            : resume.personalInfo.name,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        resume.templateTitle,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        AppHelpers.formatDate(resume.updatedAt),
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                // Actions
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded,
                      color: isDark ? Colors.white54 : AppColors.textMuted),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  onSelected: (action) =>
                      _handleAction(context, action, resume, hasPdf),
                  itemBuilder: (_) => [
                    _menuItem('edit', Icons.edit_rounded, 'Edit Resume'),
                    _menuItem('preview', Icons.visibility_rounded, 'Preview'),
                    if (hasPdf)
                      _menuItem('open', Icons.open_in_new_rounded, 'Open PDF'),
                    if (hasPdf)
                      _menuItem('share', Icons.share_rounded, 'Share PDF'),
                    _menuItem(
                        'delete', Icons.delete_rounded, 'Delete',
                        isDestructive: true),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label,
      {bool isDestructive = false}) {
    return PopupMenuItem(
      value: value,
      child: Row(children: [
        Icon(icon,
            size: 18,
            color: isDestructive ? AppColors.error : AppColors.textPrimary),
        const SizedBox(width: 10),
        Text(label,
            style: GoogleFonts.inter(
                color: isDestructive ? AppColors.error : AppColors.textPrimary,
                fontSize: 14)),
      ]),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    String action,
    ResumeModel resume,
    bool hasPdf,
  ) async {
    final provider = context.read<ResumeProvider>();
    switch (action) {
      case 'edit':
        provider.loadResume(resume);
        Navigator.pushNamed(context, AppConstants.routeBuilder);
      case 'preview':
        provider.loadResume(resume);
        Navigator.pushNamed(context, AppConstants.routePreview);
      case 'open':
        if (hasPdf) await OpenFilex.open(resume.savedPdfPath!);
      case 'share':
        if (hasPdf) {
          await Share.shareXFiles([XFile(resume.savedPdfPath!)]);
        }
      case 'delete':
        final ok = await AppHelpers.showConfirmDialog(
          context,
          title: 'Delete Resume',
          message:
              'Are you sure you want to delete "${resume.personalInfo.name}" resume?',
          confirmLabel: 'Delete',
          isDestructive: true,
        );
        if (ok && context.mounted) {
          await provider.deleteResume(resume.id);
          AppHelpers.showToast('Resume deleted');
        }
    }
  }
}

class _PdfFilesTab extends StatelessWidget {
  final List<FileSystemEntity> files;
  final bool isLoading;
  final String searchQuery;
  final VoidCallback onRefresh;

  const _PdfFilesTab({
    required this.files,
    required this.isLoading,
    required this.searchQuery,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    var filtered = files;
    if (searchQuery.isNotEmpty) {
      filtered = files
          .where((f) => f.path
              .toLowerCase()
              .contains(searchQuery.toLowerCase()))
          .toList();
    }

    if (filtered.isEmpty) {
      return _EmptyState(
        icon: Icons.picture_as_pdf_outlined,
        title: 'No PDF files',
        subtitle: 'Generate a PDF from the preview screen',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        itemCount: filtered.length,
        itemBuilder: (ctx, i) => _PdfFileCard(file: filtered[i], index: i, onDeleted: onRefresh),
      ),
    );
  }
}

class _PdfFileCard extends StatelessWidget {
  final FileSystemEntity file;
  final int index;
  final VoidCallback onDeleted;

  const _PdfFileCard(
      {required this.file, required this.index, required this.onDeleted});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stat = file.statSync();
    final name = file.path.split('/').last.replaceAll('.pdf', '');
    final size = AppHelpers.formatFileSize(stat.size);
    final modified = AppHelpers.formatDate(stat.modified);

    return Animate(
      effects: [
        FadeEffect(duration: 300.ms, delay: (index * 60).ms),
        SlideEffect(begin: const Offset(0.1, 0), end: Offset.zero, duration: 300.ms, delay: (index * 60).ms),
      ],
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => OpenFilex.open(file.path),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.picture_as_pdf_rounded,
                      color: AppColors.error, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.replaceAll('_', ' '),
                          style: GoogleFonts.poppins(
                              fontSize: 13, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis),
                      Text('$size • $modified',
                          style: GoogleFonts.inter(
                              fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share_rounded,
                          color: AppColors.primary, size: 20),
                      onPressed: () =>
                          Share.shareXFiles([XFile(file.path)]),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.error, size: 20),
                      onPressed: () async {
                        final ok = await AppHelpers.showConfirmDialog(
                          context,
                          title: 'Delete PDF',
                          message: 'Delete this PDF file?',
                          confirmLabel: 'Delete',
                          isDestructive: true,
                        );
                        if (ok) {
                          await StorageService.instance
                              .deletePdf(file.path);
                          onDeleted();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(subtitle,
                style: GoogleFonts.inter(
                    fontSize: 13, color: AppColors.textMuted),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
