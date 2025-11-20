import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/avatar_helpers.dart';

enum AvatarSize { xs, sm, md, lg, xl }

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    this.src,
    this.size = AvatarSize.md,
    this.gradientIndex = 0,
    this.borderWidth = 0,
    this.borderColor = Colors.transparent,
  });

  final String? src;
  final String name;
  final AvatarSize size;
  final int gradientIndex;
  final double borderWidth;
  final Color borderColor;

  double get _dimension {
    switch (size) {
      case AvatarSize.xs:
        return 24;
      case AvatarSize.sm:
        return 32;
      case AvatarSize.md:
        return 40;
      case AvatarSize.lg:
        return 48;
      case AvatarSize.xl:
        return 64;
    }
  }

  double get _fontSize {
    switch (size) {
      case AvatarSize.xs:
      case AvatarSize.sm:
        return 12;
      case AvatarSize.md:
        return 14;
      case AvatarSize.lg:
        return 16;
      case AvatarSize.xl:
        return 20;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dimension = _dimension;
    final radius = dimension / 2;
    Widget content;
    final imageProvider = resolveAvatarImage(src);
    if (imageProvider != null) {
      content = ClipOval(
        child: Image(
          image: imageProvider,
          width: dimension,
          height: dimension,
          fit: BoxFit.cover,
        ),
      );
    } else {
      content = Container(
        width: dimension,
        height: dimension,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: getAvatarGradient(gradientIndex),
        ),
        alignment: Alignment.center,
        child: Text(
          getInitials(name),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: _fontSize,
            color: Colors.white,
          ),
        ),
      );
    }
    if (borderWidth > 0) {
      content = Container(
        width: dimension + borderWidth * 2,
        height: dimension + borderWidth * 2,
        padding: EdgeInsets.all(borderWidth),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: ClipOval(child: content),
      );
    }
    return SizedBox(
      width: dimension,
      height: dimension,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}
