import 'dart:ui';

import 'package:flutter/material.dart';

class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
    this.backgroundColor,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool interactive = widget.onTap != null;

    // Match typical glass card styling from design system
    // Background: rgba(255, 255, 255, 0.98) = 0xFAFFFFFF
    // Border: rgba(229, 238, 247, 1) = 0xFFE5EEF7
    final Color backgroundColor =
        widget.backgroundColor ?? const Color(0xFAFFFFFF);
    final Color borderColor = widget.borderColor ?? const Color(0xFFE5EEF7);

    // Shadow values matching design system
    // Normal: 0 12px 14px rgba(15, 23, 42, 0.1) = 0x190F172A
    // Hovered: 0 18px 26px rgba(15, 23, 42, 0.1)
    final double blurRadius = _isHovered && interactive ? 26.0 : 14.0;
    final Offset shadowOffset = Offset(
      0,
      _isHovered && interactive ? 18.0 : 12.0,
    );

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: [
        BoxShadow(
          color: const Color(0x190F172A),
          blurRadius: blurRadius,
          offset: shadowOffset,
        ),
      ],
    );

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: decoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            color: backgroundColor,
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
    );

    return MouseRegion(
      cursor: interactive ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: interactive ? (_) => setState(() => _isHovered = true) : null,
      onExit: interactive ? (_) => setState(() => _isHovered = false) : null,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          scale: interactive && _isHovered ? 1.01 : 1.0,
          child: card,
        ),
      ),
    );
  }
}
