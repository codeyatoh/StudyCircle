import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum ButtonVariant { primary, secondary, outline }

enum ButtonSize { sm, md, lg }

class Button extends StatefulWidget {
  const Button({
    super.key,
    required this.child,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.md,
    this.fullWidth = false,
    this.onPressed,
    this.disabled = false,
  });

  final Widget child;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool fullWidth;
  final VoidCallback? onPressed;
  final bool disabled;

  @override
  State<Button> createState() => _ButtonState();
}

class _ButtonState extends State<Button> {
  static const _primaryColor = Color(0xFF5EADAF);
  static const _secondaryColor = Color(0xFF8B5CF6);
  static const _pressDuration = Duration(milliseconds: 120);
  static const _hoverDuration = Duration(milliseconds: 220);

  bool _hovering = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(widget.variant, hovering: _hovering);
    final textColor = widget.disabled
        ? _withOpacity(style.foreground, 0.55)
        : style.foreground;
    final padding = _paddingFor(widget.size);
    final fontSize = _fontSizeFor(widget.size);

    Widget button = AnimatedContainer(
      duration: _hoverDuration,
      curve: Curves.easeInOut,
      padding: padding,
      decoration: BoxDecoration(
        color: widget.disabled
            ? _withOpacity(style.background, 0.5)
            : style.background,
        borderRadius: BorderRadius.circular(18),
        border: style.border,
        boxShadow: widget.disabled ? [] : style.shadows,
      ),
      child: DefaultTextStyle(
        style: GoogleFonts.poppins(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
        child: IconTheme(
          data: IconThemeData(color: textColor, size: fontSize + 2),
          child: widget.child,
        ),
      ),
    );

    button = AnimatedScale(
      duration: _pressDuration,
      scale: _pressed ? 0.97 : 1,
      curve: Curves.easeOut,
      child: button,
    );

    button = MouseRegion(
      cursor: widget.disabled || widget.onPressed == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() {
        _hovering = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: widget.disabled || widget.onPressed == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapCancel: widget.disabled
            ? null
            : () => setState(() => _pressed = false),
        onTapUp: widget.disabled
            ? null
            : (_) {
                setState(() => _pressed = false);
                widget.onPressed?.call();
              },
        child: button,
      ),
    );

    if (widget.fullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return Semantics(button: true, enabled: !widget.disabled, child: button);
  }

  _ButtonStyle _resolveStyle(ButtonVariant variant, {required bool hovering}) {
    switch (variant) {
      case ButtonVariant.primary:
        return _ButtonStyle(
          background: hovering
              ? _withOpacity(_primaryColor, 0.9)
              : _primaryColor,
          foreground: Colors.white,
          border: Border.all(color: _primaryColor, width: 1.6),
          shadows: const [
            BoxShadow(
              color: Color(0x335EADAF),
              blurRadius: 30,
              offset: Offset(0, 18),
            ),
            BoxShadow(
              color: Color(0x1A5EADAF),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        );
      case ButtonVariant.secondary:
        return _ButtonStyle(
          background: hovering
              ? _withOpacity(_secondaryColor, 0.92)
              : _secondaryColor,
          foreground: Colors.white,
          border: Border.all(color: _secondaryColor, width: 1.5),
          shadows: const [
            BoxShadow(
              color: Color(0x338B5CF6),
              blurRadius: 35,
              offset: Offset(0, 12),
            ),
            BoxShadow(
              color: Color(0x118B5CF6),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        );
      case ButtonVariant.outline:
        final background = hovering ? _primaryColor : Colors.transparent;
        final foreground = hovering ? Colors.white : _primaryColor;
        return _ButtonStyle(
          background: background,
          foreground: foreground,
          border: Border.all(color: _primaryColor, width: 2),
          shadows: hovering
              ? const [
                  BoxShadow(
                    color: Color(0x335EADAF),
                    blurRadius: 30,
                    offset: Offset(0, 18),
                  ),
                ]
              : const [],
        );
    }
  }

  EdgeInsets _paddingFor(ButtonSize size) {
    switch (size) {
      case ButtonSize.sm:
        return const EdgeInsets.symmetric(horizontal: 18, vertical: 10);
      case ButtonSize.md:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 13);
      case ButtonSize.lg:
        return const EdgeInsets.symmetric(horizontal: 28, vertical: 16);
    }
  }

  double _fontSizeFor(ButtonSize size) {
    switch (size) {
      case ButtonSize.sm:
        return 13;
      case ButtonSize.md:
        return 14.5;
      case ButtonSize.lg:
        return 16;
    }
  }
}

class _ButtonStyle {
  const _ButtonStyle({
    required this.background,
    required this.foreground,
    required this.border,
    required this.shadows,
  });

  final Color background;
  final Color foreground;
  final Border border;
  final List<BoxShadow> shadows;
}

Color _withOpacity(Color color, double opacity) {
  final clamped = opacity.clamp(0.0, 1.0).toDouble();
  return color.withValues(alpha: clamped);
}
