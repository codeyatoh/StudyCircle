import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class UiCard extends StatefulWidget {
  const UiCard({
    super.key,
    required this.child,
    this.onTap,
    this.hoverable = false,
    this.padding = const EdgeInsets.all(20),
    this.backgroundColor = const Color(0xFFFDFEFE),
    this.borderRadius = 24,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool hoverable;
  final EdgeInsets padding;
  final Color backgroundColor;
  final double borderRadius;

  @override
  State<UiCard> createState() => _UiCardState();
}

typedef Card = UiCard;

class _UiCardState extends State<UiCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);

    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: radius,
        border: Border.all(color: const Color(0xFFE4E7EC)),
        boxShadow: [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: widget.hoverable ? 45 : 30,
            spreadRadius: 0,
            offset: Offset(0, widget.hoverable ? 18 : 12),
          ),
          if (widget.hoverable)
            const BoxShadow(
              color: Color(0x1A5EADAF),
              blurRadius: 25,
              offset: Offset(0, 12),
            ),
        ],
      ),
      child: DefaultTextStyle(
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: const Color(0xFF1F2933),
        ),
        child: widget.child,
      ),
    );

    content = AnimatedSlide(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      offset: widget.hoverable && _hovering
          ? const Offset(0, -0.01)
          : Offset.zero,
      child: content,
    );

    content = MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) {
        if (widget.hoverable) setState(() => _hovering = true);
      },
      onExit: (_) {
        if (widget.hoverable) setState(() => _hovering = false);
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 200),
        scale: widget.hoverable && _hovering ? 1.015 : 1,
        curve: Curves.easeOut,
        child: content,
      ),
    );

    if (widget.onTap != null) {
      content = GestureDetector(onTap: widget.onTap, child: content);
    }

    return ClipRRect(borderRadius: radius, child: content);
  }
}
