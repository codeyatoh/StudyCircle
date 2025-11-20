import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../common/glass_card.dart';
import '../common/glass_input.dart';
import '../common/logo.dart';
import '../ui/modal.dart';

const Color _authGradientStart = Color(0xFFF7FBFF);
const Color _authGradientEnd = Color(0xFFE4EFF6);
const Color _authButtonColor = Color(0xFFBFDDE2);
const Color _authButtonText = Color(0xFF1F3540);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.onLogin, this.onSignup, this.onForgot});

  final VoidCallback? onLogin;
  final VoidCallback? onSignup;
  final ValueChanged<String>? onForgot;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _forgotOpen = false;
  final TextEditingController _resetEmailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _resetEmailController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    widget.onLogin?.call();
  }

  void _handleForgotSubmit() {
    final email = _resetEmailController.text.trim();
    if (email.isEmpty) return;
    widget.onForgot?.call(email);
    setState(() {
      _forgotOpen = false;
      _resetEmailController.clear();
    });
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
              top: isCompact ? 40 : 80,
              right: isCompact ? 20 : 40,
              child: _BlurCircle(size: isCompact ? 180 : 240),
            ),
            Positioned(
              bottom: isCompact ? 40 : 80,
              left: isCompact ? 20 : 40,
              child: _BlurCircle(size: isCompact ? 220 : 280),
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
                                Text(
                                  'Email',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF374151),
                                  ),
                                ),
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
                                SizedBox(height: isCompact ? 16 : 20),
                                Text(
                                  'Password',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF374151),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GlassInput(
                                  controller: _passwordController,
                                  hintText: 'Enter your password',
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
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () =>
                                        setState(() => _forgotOpen = true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFF5EADAF),
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 0),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      'Forgot Password?',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: double.infinity,
                                  child: GlassButton(
                                    onPressed: _handleLogin,
                                    backgroundColor: _authButtonColor,
                                    borderColor: Colors.transparent,
                                    textColor: _authButtonText,
                                    child: Text(
                                      'Sign In',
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
                        SizedBox(height: isCompact ? 16 : 24),
                        Text(
                          'Don\'t have an account?',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: widget.onSignup,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 0),
                          ),
                          child: Text(
                            'Sign Up',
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
            Modal(
              isOpen: _forgotOpen,
              onClose: () => setState(() => _forgotOpen = false),
              title: 'Reset Password',
              size: ModalSize.sm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your email address and we\'ll send you a link to reset your password.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF4B5563),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Email',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _resetEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      prefixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(
                          LucideIcons.mail,
                          size: 18,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      hintText: 'Enter your email',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFF9CA3AF),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(color: Color(0xFF5EADAF)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                    ),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: GlassButton(
                      onPressed: _handleForgotSubmit,
                      backgroundColor: _authButtonColor,
                      borderColor: Colors.transparent,
                      textColor: _authButtonText,
                      child: Text(
                        'Send Reset Link',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      decoration: BoxDecoration(
        color: const Color(0x2EFFFFFF),
        shape: BoxShape.circle,
      ),
    );
  }
}
