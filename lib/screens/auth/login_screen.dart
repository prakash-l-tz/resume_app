import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';
import '../../utils/helpers.dart';
import '../../widgets/gradient_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.login(_emailCtrl.text, _passwordCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppConstants.routeHome);
    } else if (auth.error != null) {
      AppHelpers.showSnackBar(context, auth.error!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size      = MediaQuery.of(context).size;
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0B1E),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Decorative background orbs ────────────────────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: _GlowOrb(size: 260,
                color: AppColors.primaryStart.withValues(alpha: 0.32)),
          ),
          Positioned(
            top: 100,
            left: -80,
            child: _GlowOrb(size: 200,
                color: AppColors.primaryEnd.withValues(alpha: 0.18)),
          ),
          Positioned(
            top: size.height * 0.30,
            right: 16,
            child: _GlowOrb(size: 90,
                color: AppColors.secondary.withValues(alpha: 0.22)),
          ),

          // ── Main content ──────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // -- Branding top --
                Expanded(
                  flex: 42,
                  child: _BrandingSection()
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: -0.15, duration: 600.ms,
                          curve: Curves.easeOut),
                ),

                // -- White form card --
                Expanded(
                  flex: 58,
                  child: _FormCard(
                    formKey: _formKey,
                    emailCtrl: _emailCtrl,
                    passwordCtrl: _passwordCtrl,
                    obscurePassword: _obscurePassword,
                    onToggleObscure: () => setState(
                        () => _obscurePassword = !_obscurePassword),
                    isLoading: isLoading,
                    onLogin: _login,
                  ).animate()
                      .fadeIn(delay: 250.ms, duration: 500.ms)
                      .slideY(begin: 0.18, delay: 250.ms, duration: 500.ms,
                          curve: Curves.easeOut),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Branding section (logo + name + tagline)
// ─────────────────────────────────────────────────────────────────────────────

class _BrandingSection extends StatelessWidget {
  const _BrandingSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Outer glow ring + icon box
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryEnd.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
              ),
              // Inner icon box
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryStart, AppColors.primaryEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryEnd.withValues(alpha: 0.55),
                      blurRadius: 28,
                      spreadRadius: 0,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.description_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // App name
          Text(
            AppConstants.appName,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),

          const SizedBox(height: 6),

          // Tagline
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Text(
              AppConstants.appTagline,
              style: GoogleFonts.inter(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 12,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Form card (white bottom sheet)
// ─────────────────────────────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final bool isLoading;
  final VoidCallback onLogin;

  const _FormCard({
    required this.formKey,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.isLoading,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 28,
          right: 28,
          top: 32,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E3F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Heading
              Text(
                'Welcome back',
                style: GoogleFonts.poppins(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ).animate().fadeIn(delay: 350.ms, duration: 400.ms)
                  .slideX(begin: -0.1, delay: 350.ms),

              const SizedBox(height: 4),

              Text(
                'Sign in to continue building your career',
                style: GoogleFonts.inter(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ).animate().fadeIn(delay: 420.ms, duration: 400.ms),

              const SizedBox(height: 28),

              // Email field
              _FieldLabel('Email Address')
                  .animate()
                  .fadeIn(delay: 480.ms, duration: 400.ms),
              _AuthField(
                controller: emailCtrl,
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: AppValidators.email,
                textInputAction: TextInputAction.next,
              ).animate().fadeIn(delay: 500.ms, duration: 400.ms)
                  .slideY(begin: 0.1, delay: 500.ms),

              const SizedBox(height: 20),

              // Password label row with forgot password
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _FieldLabel('Password')
                      .animate()
                      .fadeIn(delay: 560.ms, duration: 400.ms),
                  GestureDetector(
                    onTap: () => AppHelpers.showToast(
                        'Password reset not available in offline mode'),
                    child: Text(
                      'Forgot password?',
                      style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ).animate().fadeIn(delay: 560.ms, duration: 400.ms),
                ],
              ),

              const SizedBox(height: 8),

              _AuthField(
                controller: passwordCtrl,
                hint: '••••••••',
                icon: Icons.lock_outline_rounded,
                obscureText: obscurePassword,
                onToggleObscure: onToggleObscure,
                validator: AppValidators.password,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => onLogin(),
              ).animate().fadeIn(delay: 580.ms, duration: 400.ms)
                  .slideY(begin: 0.1, delay: 580.ms),

              const SizedBox(height: 32),

              // Sign In button
              GradientButton(
                label: 'Sign In',
                isLoading: isLoading,
                onPressed: isLoading ? null : onLogin,
                icon: Icons.arrow_forward_rounded,
                height: 56,
              ).animate().fadeIn(delay: 640.ms, duration: 400.ms)
                  .slideY(begin: 0.1, delay: 640.ms),

              const SizedBox(height: 28),

              // Divider
              Row(children: [
                Expanded(
                    child: Divider(
                        color: const Color(0xFFEBEAF5), thickness: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or',
                      style: GoogleFonts.inter(
                          color: AppColors.textMuted, fontSize: 12)),
                ),
                Expanded(
                    child: Divider(
                        color: const Color(0xFFEBEAF5), thickness: 1)),
              ]).animate().fadeIn(delay: 700.ms, duration: 400.ms),

              const SizedBox(height: 20),

              // Sign Up link
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "New here?  ",
                      style: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(
                          context, AppConstants.routeSignup),
                      child: Text(
                        'Create an account',
                        style: GoogleFonts.poppins(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 720.ms, duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.onToggleObscure,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      style: GoogleFonts.inter(
        fontSize: 15,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(
          color: AppColors.textMuted,
          fontSize: 14,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
        ),
        suffixIcon: onToggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                onPressed: onToggleObscure,
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF7F6FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xFFEBEAF5), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 16),
        errorStyle: GoogleFonts.inter(fontSize: 11),
      ),
    );
  }
}
