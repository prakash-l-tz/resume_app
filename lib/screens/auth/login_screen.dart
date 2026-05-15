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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailCtrl.text, _passwordCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppConstants.routeHome);
    } else if (auth.error != null) {
      AppHelpers.showSnackBar(context, auth.error!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: SizedBox(
              height: size.height - MediaQuery.of(context).padding.top,
              child: Column(
                children: [
                  const SizedBox(height: 48),

                  // Logo & Title
                  Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryStart, AppColors.primaryEnd],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryEnd.withOpacity(0.5),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.description_rounded,
                            color: Colors.white, size: 40),
                      ),
                      const SizedBox(height: 16),
                      Text('Welcome Back!',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700)),
                      Text('Sign in to your account',
                          style: GoogleFonts.inter(
                              color: Colors.white60, fontSize: 14)),
                    ],
                  ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2),

                  const SizedBox(height: 32),

                  // Glass Card Form
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32)),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(32)),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.25)),
                            ),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(28),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildLabel('Email Address'),
                                    CustomTextField(
                                      label: '',
                                      hint: 'Enter your email',
                                      controller: _emailCtrl,
                                      keyboardType:
                                          TextInputType.emailAddress,
                                      validator: AppValidators.email,
                                      prefixIcon: const Icon(
                                          Icons.email_outlined,
                                          color: AppColors.primaryEnd),
                                    ),
                                    const SizedBox(height: 16),

                                    _buildLabel('Password'),
                                    CustomTextField(
                                      label: '',
                                      hint: 'Enter your password',
                                      controller: _passwordCtrl,
                                      obscureText: true,
                                      validator: AppValidators.password,
                                      prefixIcon: const Icon(
                                          Icons.lock_outlined,
                                          color: AppColors.primaryEnd),
                                    ),
                                    const SizedBox(height: 24),

                                    GradientButton(
                                      label: 'Sign In',
                                      isLoading: isLoading,
                                      onPressed: isLoading ? null : _login,
                                      icon: Icons.login_rounded,
                                    ),
                                    const SizedBox(height: 24),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text("Don't have an account? ",
                                            style: GoogleFonts.inter(
                                                color: Colors.white60,
                                                fontSize: 14)),
                                        GestureDetector(
                                          onTap: () => Navigator.pushNamed(
                                              context,
                                              AppConstants.routeSignup),
                                          child: Text('Sign Up',
                                              style: GoogleFonts.poppins(
                                                  color: AppColors.primaryEnd,
                                                  fontSize: 14,
                                                  fontWeight:
                                                      FontWeight.w700)),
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
                    ),
                  ).animate().fadeIn(delay: 200.ms, duration: 500.ms)
                      .slideY(begin: 0.2, delay: 200.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label,
          style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500)),
    );
  }
}
