import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum GlassButtonVariant { primary, secondary }

class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = GlassButtonVariant.primary,
    this.isDisabled = false,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
    this.backgroundColor,
    this.borderColor,
    this.textColor,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final GlassButtonVariant variant;
  final bool isDisabled;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleHover(bool value) {
    if (!mounted) return;
    setState(() => _isHovered = value);
  }

  void _handleTap(bool value) {
    if (!mounted) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = !widget.isDisabled && widget.onPressed != null;
    final bool elevate = enabled && (_isHovered || _isPressed);
    final Color borderColorPrimary = const Color(
      0x665EADAF,
    ); // rgba(94,173,175,0.4)
    final Color borderColorSecondary = const Color(
      0x66FFFFFF,
    ); // rgba(255,255,255,0.4)

    final Color backgroundPrimary = elevate
        ? const Color(0x665EADAF)
        : const Color(0x4C5EADAF);
    final Color backgroundSecondary = elevate
        ? const Color(0x66FFFFFF)
        : const Color(0x4CFFFFFF);

    final double translationY = enabled
        ? (_isPressed ? 2.0 : (_isHovered ? -2.0 : 0.0))
        : 0.0;

    final Color resolvedBackground =
        widget.backgroundColor ??
        (widget.variant == GlassButtonVariant.primary
            ? backgroundPrimary
            : backgroundSecondary);
    final Color resolvedBorder =
        widget.borderColor ??
        (widget.variant == GlassButtonVariant.primary
            ? borderColorPrimary
            : borderColorSecondary);

    final decoration = BoxDecoration(
      color: resolvedBackground,
      border: Border.all(color: resolvedBorder, width: 1),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: elevate ? const Color(0x2E000000) : const Color(0x1F000000),
          blurRadius: elevate ? 30 : 18,
          offset: Offset(0, elevate ? 12 : 8),
        ),
      ],
    );

    final Widget buttonChild = DefaultTextStyle.merge(
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color:
            widget.textColor ??
            (widget.variant == GlassButtonVariant.primary
                ? const Color(0xFF2C5F5F)
                : const Color(0xFF4A5568)),
      ),
      child: widget.child,
    );

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0.0, translationY, 0.0),
      decoration: decoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: widget.padding,
            child: Center(child: buttonChild),
          ),
        ),
      ),
    );

    return MouseRegion(
      onEnter: (_) => _handleHover(true),
      onExit: (_) => _handleHover(false),
      child: GestureDetector(
        onTapDown: enabled ? (_) => _handleTap(true) : null,
        onTapUp: enabled
            ? (_) {
                _handleTap(false);
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: enabled ? () => _handleTap(false) : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: enabled ? 1.0 : 0.5,
          child: button,
        ),
      ),
    );
  }
}

class OutlinedActionButton extends StatefulWidget {
  const OutlinedActionButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.label,
    this.compact = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? label;
  final bool compact;

  bool get _iconOnly => label == null;

  @override
  State<OutlinedActionButton> createState() => _OutlinedActionButtonState();
}

class _OutlinedActionButtonState extends State<OutlinedActionButton> {
  bool _hovered = false;
  bool _pressed = false;

  void _setHovered(bool value) {
    if (!mounted) return;
    setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (!mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final double scale = _pressed ? 0.96 : (_hovered ? 1.02 : 1.0);
    final borderRadius = BorderRadius.circular(10);
    final baseColor = const Color(0x33FFFFFF);
    final borderColor = Colors.black;

    Widget icon = Icon(widget.icon, size: 18, color: const Color(0xFF111827));

    if (!widget._iconOnly) {
      icon = Padding(padding: const EdgeInsets.only(right: 8), child: icon);
    }

    final label = widget.label != null
        ? Text(
            widget.label!,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF111827),
            ),
          )
        : null;

    final padding = widget.compact
        ? const EdgeInsets.all(10)
        : const EdgeInsets.symmetric(horizontal: 16, vertical: 10);

    final inner = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [icon, if (label != null) label],
    );

    final button = AnimatedScale(
      duration: const Duration(milliseconds: 180),
      scale: enabled ? scale : 1.0,
      curve: Curves.easeOut,
      child: Container(
        width: widget.compact ? 46 : null,
        height: widget.compact ? 46 : null,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              padding: padding,
              color: baseColor,
              alignment: Alignment.center,
              child: inner,
            ),
          ),
        ),
      ),
    );

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: GestureDetector(
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled
            ? (_) {
                _setPressed(false);
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: Opacity(opacity: enabled ? 1 : 0.5, child: button),
      ),
    );
  }
}
