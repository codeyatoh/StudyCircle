import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../common/glass_card.dart';
import '../common/glass_input.dart';
import '../common/logo.dart';

const Color _authGradientStart = Color(0xFFF7FBFF);
const Color _authGradientEnd = Color(0xFFE4EFF6);
const Color _authButtonColor = Color(0xFFBFDDE2);
const Color _authButtonText = Color(0xFF1F3540);

class SignupPage extends StatefulWidget {
  const SignupPage({super.key, this.onSignup, this.onLogin});

  final VoidCallback? onSignup;
  final VoidCallback? onLogin;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSignup() {
    widget.onSignup?.call();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isCompact = size.width < 640;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_authGradientStart, _authGradientEnd],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: isCompact ? 60 : 100,
              right: isCompact ? 24 : 40,
              child: _BlurCircle(size: isCompact ? 200 : 260),
            ),
            Positioned(
              bottom: isCompact ? 60 : 100,
              left: isCompact ? 24 : 40,
              child: _BlurCircle(size: isCompact ? 240 : 300),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 20 : 32,
                    vertical: isCompact ? 24 : 36,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Logo(size: LogoSize.medium, showText: true),
                        SizedBox(height: isCompact ? 16 : 20),
                        Text(
                          'Join StudyCircle and start tracking your study time',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF4B5563),
                          ),
                        ),
                        SizedBox(height: isCompact ? 20 : 28),
                        GlassCard(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 20 : 28,
                            vertical: isCompact ? 22 : 30,
                          ),
                          child: Form(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Label('Full Name'),
                                const SizedBox(height: 8),
                                GlassInput(
                                  controller: _nameController,
                                  hintText: 'Enter your full name',
                                  keyboardType: TextInputType.name,
                                  leadingIcon: const Icon(
                                    LucideIcons.user,
                                    size: 18,
                                  ),
                                ),
                                SizedBox(height: isCompact ? 14 : 18),
                                _Label('Email'),
                                const SizedBox(height: 8),
                                GlassInput(
                                  controller: _emailController,
                                  hintText: 'Enter your email',
                                  keyboardType: TextInputType.emailAddress,
                                  leadingIcon: const Icon(
                                    LucideIcons.mail,
                                    size: 18,
                                  ),
                                ),
                                SizedBox(height: isCompact ? 14 : 18),
                                _Label('Password'),
                                const SizedBox(height: 8),
                                GlassInput(
                                  controller: _passwordController,
                                  hintText: 'Create a password',
                                  obscureText: !_showPassword,
                                  leadingIcon: const Icon(
                                    LucideIcons.lock,
                                    size: 18,
                                  ),
                                  trailingIcon: Icon(
                                    _showPassword
                                        ? LucideIcons.eyeOff
                                        : LucideIcons.eye,
                                    size: 18,
                                  ),
                                  onTrailingTap: () => setState(
                                    () => _showPassword = !_showPassword,
                                  ),
                                ),
                                SizedBox(height: isCompact ? 14 : 18),
                                _Label('Confirm Password'),
                                const SizedBox(height: 8),
                                GlassInput(
                                  controller: _confirmPasswordController,
                                  hintText: 'Confirm your password',
                                  obscureText: !_showConfirmPassword,
                                  leadingIcon: const Icon(
                                    LucideIcons.lock,
                                    size: 18,
                                  ),
                                  trailingIcon: Icon(
                                    _showConfirmPassword
                                        ? LucideIcons.eyeOff
                                        : LucideIcons.eye,
                                    size: 18,
                                  ),
                                  onTrailingTap: () => setState(
                                    () => _showConfirmPassword =
                                        !_showConfirmPassword,
                                  ),
                                ),
                                SizedBox(height: isCompact ? 18 : 22),
                                SizedBox(
                                  width: double.infinity,
                                  child: GlassButton(
                                    onPressed: _handleSignup,
                                    backgroundColor: _authButtonColor,
                                    borderColor: Colors.transparent,
                                    textColor: _authButtonText,
                                    child: Text(
                                      'Create Account',
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: isCompact ? 18 : 24),
                        Text(
                          'Already have an account?',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: widget.onLogin,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 0),
                          ),
                          child: Text(
                            'Sign In',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5EADAF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF374151),
      ),
    );
  }
}

class _BlurCircle extends StatelessWidget {
  const _BlurCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0x2EFFFFFF),
        shape: BoxShape.circle,
      ),
    );
  }
}
