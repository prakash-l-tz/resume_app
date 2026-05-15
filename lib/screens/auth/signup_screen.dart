import 'dart:ui';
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
import '../../widgets/custom_text_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _agreed = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      AppHelpers.showToast('Please agree to Terms & Privacy Policy',
          isError: true);
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.signup(
        _nameCtrl.text, _emailCtrl.text, _passwordCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppConstants.routeHome);
    } else if (auth.error != null) {
      AppHelpers.showSnackBar(context, auth.error!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Create Account',
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700)),
                          Text('Start building your resume today',
                              style: GoogleFonts.inter(
                                  color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                // Form Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.25)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: 'Full Name',
                                  hint: 'Enter your full name',
                                  controller: _nameCtrl,
                                  validator: AppValidators.name,
                                  prefixIcon: const Icon(Icons.person_outline_rounded,
                                      color: AppColors.primaryEnd),
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  label: 'Email Address',
                                  hint: 'Enter your email',
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: AppValidators.email,
                                  prefixIcon: const Icon(Icons.email_outlined,
                                      color: AppColors.primaryEnd),
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  label: 'Password',
                                  hint: 'Min. 6 characters',
                                  controller: _passwordCtrl,
                                  obscureText: true,
                                  validator: AppValidators.password,
                                  prefixIcon: const Icon(Icons.lock_outlined,
                                      color: AppColors.primaryEnd),
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  label: 'Confirm Password',
                                  hint: 'Re-enter password',
                                  controller: _confirmCtrl,
                                  obscureText: true,
                                  validator: (v) => AppValidators.confirmPassword(
                                      v, _passwordCtrl.text),
                                  prefixIcon: const Icon(Icons.lock_outline_rounded,
                                      color: AppColors.primaryEnd),
                                  textInputAction: TextInputAction.done,
                                ),
                                const SizedBox(height: 16),

                                // Terms checkbox
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _agreed,
                                      onChanged: (v) =>
                                          setState(() => _agreed = v ?? false),
                                      activeColor: AppColors.primaryEnd,
                                      side: const BorderSide(
                                          color: Colors.white54),
                                    ),
                                    Expanded(
                                      child: Text.rich(
                                        TextSpan(children: [
                                          TextSpan(
                                              text: 'I agree to the ',
                                              style: GoogleFonts.inter(
                                                  color: Colors.white60,
                                                  fontSize: 12)),
                                          TextSpan(
                                              text: 'Terms of Service',
                                              style: GoogleFonts.inter(
                                                  color: AppColors.primaryEnd,
                                                  fontSize: 12,
                                                  fontWeight:
                                                      FontWeight.w600)),
                                          TextSpan(
                                              text: ' and ',
                                              style: GoogleFonts.inter(
                                                  color: Colors.white60,
                                                  fontSize: 12)),
                                          TextSpan(
                                              text: 'Privacy Policy',
                                              style: GoogleFonts.inter(
                                                  color: AppColors.primaryEnd,
                                                  fontSize: 12,
                                                  fontWeight:
                                                      FontWeight.w600)),
                                        ]),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                GradientButton(
                                  label: 'Create Account',
                                  isLoading: isLoading,
                                  onPressed: isLoading ? null : _signup,
                                  icon: Icons.person_add_rounded,
                                ),
                                const SizedBox(height: 20),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Already have an account? ',
                                        style: GoogleFonts.inter(
                                            color: Colors.white60,
                                            fontSize: 14)),
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: Text('Sign In',
                                          style: GoogleFonts.poppins(
                                              color: AppColors.primaryEnd,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 500.ms)
                    .slideY(begin: 0.2, delay: 200.ms),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
