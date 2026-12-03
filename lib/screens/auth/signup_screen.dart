// ─── Sign Up Screen (No Department Selection) ────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _nameCtrl       = TextEditingController();
  final _studentIdCtrl  = TextEditingController();
  final _emailCtrl      = TextEditingController();
  final _passwordCtrl   = TextEditingController();
  final _phoneCtrl      = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _studentIdCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = context.read<AuthService>();
    final error = await authService.signUpWithEmail(
      name:      _nameCtrl.text.trim(),
      studentId: _studentIdCtrl.text.trim(),
      email:     _emailCtrl.text.trim(),
      password:  _passwordCtrl.text.trim(),
      phone:     _phoneCtrl.text.trim().isNotEmpty ? _phoneCtrl.text.trim() : null,
    );

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:         Text(error, style: GoogleFonts.poppins()),
          backgroundColor: AppColors.redCard,
          behavior:        SnackBarBehavior.floating,
          shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:         Text('Account created successfully! Please login.', style: GoogleFonts.poppins()),
        backgroundColor: AppColors.greenCard,
        behavior:        SnackBarBehavior.floating,
        shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 36),

                // ── Title ─────────────────────────────────────────────────────
                Text(
                  'Student Registration',
                  style: GoogleFonts.poppins(
                    fontSize:   24,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Create your secure student account',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color:    AppColors.textGrey,
                  ),
                ),

                const SizedBox(height: 24),

                // ── Full Name ─────────────────────────────────────────────────
                CustomTextField(
                  hint:       'Full Name',
                  prefixIcon: Icons.person_outline_rounded,
                  controller: _nameCtrl,
                  validator:  (v) =>
                      v == null || v.trim().isEmpty ? 'Full name is required' : null,
                ),

                const SizedBox(height: 12),

                // ── Student ID / Reg No ───────────────────────────────────────
                CustomTextField(
                  hint:       'Student ID / Registration No (e.g. 0101)',
                  prefixIcon: Icons.badge_outlined,
                  controller: _studentIdCtrl,
                  validator:  (v) =>
                      v == null || v.trim().isEmpty ? 'Student ID / Reg No is required' : null,
                ),

                const SizedBox(height: 12),

                // ── Email ─────────────────────────────────────────────────────
                CustomTextField(
                  hint:        'University / Personal Email',
                  prefixIcon:  Icons.email_outlined,
                  controller:  _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator:   (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // ── Password ──────────────────────────────────────────────────
                CustomTextField(
                  hint:       'Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  controller: _passwordCtrl,
                  validator:  (v) {
                    if (v == null || v.trim().isEmpty) return 'Password is required';
                    if (v.length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // ── Phone (Optional) ──────────────────────────────────────────
                CustomTextField(
                  hint:        'Phone Number (Optional)',
                  prefixIcon:  Icons.phone_outlined,
                  controller:  _phoneCtrl,
                  keyboardType: TextInputType.phone,
                ),

                const SizedBox(height: 24),

                // ── Sign Up Button ────────────────────────────────────────────
                PrimaryButton(
                  text:      'REGISTER AS STUDENT',
                  isLoading: authService.isLoading,
                  onPressed: _signUp,
                ),

                const SizedBox(height: 20),

                // ── Already have account ──────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already registered? ',
                      style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        'Login',
                        style: GoogleFonts.poppins(
                          fontSize:   13,
                          color:      AppColors.primaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
