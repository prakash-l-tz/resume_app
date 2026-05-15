import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/helpers.dart';

class SettingsScreen extends StatelessWidget {
  final bool isEmbedded;
  const SettingsScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: isEmbedded
          ? null
          : AppBar(
              title: Text('Settings',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w600)),
            ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header for embedded mode
          if (isEmbedded)
            SliverToBoxAdapter(
              child: Builder(
                builder: (ctx) => Container(
                padding: EdgeInsets.fromLTRB(
                    24, MediaQuery.of(ctx).padding.top + 16, 24, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryStart, AppColors.primaryEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Settings',
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700)),
                          Text('Manage your preferences',
                              style: GoogleFonts.inter(
                                  color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Icon(Icons.settings_rounded,
                        color: Colors.white54, size: 32),
                  ],
                ),
              ),
            ),
            ),

          // User Profile Card
          SliverToBoxAdapter(
            child: _ProfileCard(
              name: user?.name ?? 'Guest',
              email: user?.email ?? '',
              isDark: isDark,
            ).animate().fadeIn(duration: 400.ms),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),

                // Appearance Section
                _SectionLabel('Appearance'),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.dark_mode_rounded,
                      title: 'Dark Mode',
                      subtitle: themeProvider.isDark ? 'On' : 'Off',
                      trailing: Switch(
                        value: themeProvider.isDark,
                        onChanged: (_) => themeProvider.toggleDarkMode(),
                      ),
                    ),
                    _Divider(),
                    _SettingsTile(
                      icon: Icons.palette_rounded,
                      title: 'Theme',
                      subtitle: 'Purple Gradient',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showThemeDialog(context, themeProvider),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Resume Settings Section
                _SectionLabel('Resume'),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.folder_rounded,
                      title: 'Storage Location',
                      subtitle: 'Documents/Resume App',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppHelpers.showToast(
                          'PDFs are saved in Documents/Resume App folder'),
                    ),
                    _Divider(),
                    _SettingsTile(
                      icon: Icons.download_rounded,
                      title: 'Default PDF Quality',
                      subtitle: 'High Quality',
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // About Section
                _SectionLabel('About'),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: 'App Version',
                      subtitle: '${AppConstants.appName} v${AppConstants.appVersion}',
                    ),
                    _Divider(),
                    _SettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppHelpers.showToast('Privacy Policy'),
                    ),
                    _Divider(),
                    _SettingsTile(
                      icon: Icons.description_outlined,
                      title: 'Terms of Service',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppHelpers.showToast('Terms of Service'),
                    ),
                    _Divider(),
                    _SettingsTile(
                      icon: Icons.star_outline_rounded,
                      title: 'Rate the App',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppHelpers.showToast('Thank you for your feedback!'),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Account Section
                _SectionLabel('Account'),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.logout_rounded,
                      title: 'Sign Out',
                      iconColor: AppColors.warning,
                      onTap: () => _signOut(context),
                    ),
                    _Divider(),
                    _SettingsTile(
                      icon: Icons.delete_forever_rounded,
                      title: 'Delete Account',
                      subtitle: 'This action cannot be undone',
                      iconColor: AppColors.error,
                      textColor: AppColors.error,
                      onTap: () => _deleteAccount(context),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Center(
                  child: Text(
                    '© 2024 ${AppConstants.appName}. All rights reserved.',
                    style: GoogleFonts.inter(
                        fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, ThemeProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Select Theme',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ThemeTile('Light Mode', Icons.light_mode_rounded, ThemeMode.light,
                provider),
            _ThemeTile('Dark Mode', Icons.dark_mode_rounded, ThemeMode.dark,
                provider),
            _ThemeTile(
                'System Default', Icons.auto_mode_rounded, ThemeMode.system,
                provider),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final ok = await AppHelpers.showConfirmDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (ok && context.mounted) {
      final navigator = Navigator.of(context);
      await context.read<AuthProvider>().logout();
      navigator.pushReplacementNamed(AppConstants.routeLogin);
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final ok = await AppHelpers.showConfirmDialog(
      context,
      title: 'Delete Account',
      message:
          'This will permanently delete your account and all data. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (ok && context.mounted) {
      final navigator = Navigator.of(context);
      await context.read<AuthProvider>().deleteAccount();
      navigator.pushReplacementNamed(AppConstants.routeLogin);
    }
  }
}

class _ThemeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final ThemeMode mode;
  final ThemeProvider provider;

  const _ThemeTile(this.label, this.icon, this.mode, this.provider);

  @override
  Widget build(BuildContext context) {
    final isSelected = provider.themeMode == mode;
    return ListTile(
      leading: Icon(icon,
          color: isSelected ? AppColors.primary : AppColors.textMuted),
      title: Text(label, style: GoogleFonts.inter(fontSize: 14)),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
          : null,
      onTap: () {
        provider.setThemeMode(mode);
        Navigator.pop(context);
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final bool isDark;

  const _ProfileCard(
      {required this.name, required this.email, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1535), Color(0xFF252339)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryEnd.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primaryEnd.withOpacity(0.3),
            child: Text(
              AppHelpers.getInitials(name),
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                Text(email,
                    style: GoogleFonts.inter(
                        color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primaryEnd.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primaryEnd.withOpacity(0.3)),
            ),
            child: Text('Free Plan',
                style: GoogleFonts.poppins(
                    color: AppColors.primaryEnd,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;

  const _SettingsCard({required this.children, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color? iconColor;
  final Color? textColor;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.iconColor,
    this.textColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: (iconColor ?? AppColors.primary).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textColor ??
              (isDark ? Colors.white : AppColors.textPrimary),
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style:
                  GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted))
          : null,
      trailing: trailing,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 60,
      color: Colors.grey.withOpacity(0.1),
    );
  }
}
