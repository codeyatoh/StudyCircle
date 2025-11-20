import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum LogoSize { small, medium, large }

class Logo extends StatelessWidget {
  const Logo({super.key, this.size = LogoSize.medium, this.showText = true});

  final LogoSize size;
  final bool showText;

  double get _imageSize {
    switch (size) {
      case LogoSize.small:
        return 72;
      case LogoSize.medium:
        return 96;
      case LogoSize.large:
        return 128;
    }
  }

  TextStyle get _textStyle {
    switch (size) {
      case LogoSize.small:
        return GoogleFonts.pacifico(fontSize: 32);
      case LogoSize.medium:
        return GoogleFonts.pacifico(fontSize: 40);
      case LogoSize.large:
        return GoogleFonts.pacifico(fontSize: 52);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: _imageSize,
          height: _imageSize,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0x2E000000),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.network(
              'https://uploadthingy.s3.us-west-1.amazonaws.com/mJSHS5JELgLzgsokovYapu/StudyCircle.png',
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return _LogoFallback(icon: LucideIcons.loader);
              },
              errorBuilder: (context, error, stackTrace) =>
                  const _LogoFallback(icon: LucideIcons.graduationCap),
            ),
          ),
        ),
        if (showText)
          Text(
            'Study Circle',
            style: _textStyle.copyWith(
              color: const Color(0xFF1F2937),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

class _LogoFallback extends StatelessWidget {
  const _LogoFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE0F2F1),
      child: Center(
        child: Icon(icon, color: const Color(0xFF0F766E), size: 32),
      ),
    );
  }
}
