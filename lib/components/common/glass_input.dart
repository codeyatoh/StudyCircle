import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GlassInput extends StatefulWidget {
  const GlassInput({
    super.key,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.onChanged,
    this.leadingIcon,
    this.trailingIcon,
    this.onTrailingTap,
    this.obscureText = false,
    this.enabled = true,
    this.textInputAction,
    this.required = false,
  });

  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final VoidCallback? onTrailingTap;
  final bool obscureText;
  final bool enabled;
  final TextInputAction? textInputAction;
  final bool required;

  @override
  State<GlassInput> createState() => _GlassInputState();
}

class _GlassInputState extends State<GlassInput> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // React component exact colors:
    // background: rgba(255, 255, 255, 0.35) = 0x59FFFFFF
    // focus background: rgba(255, 255, 255, 0.45) = 0x73FFFFFF
    // border: rgba(255, 255, 255, 0.5) = 0x80FFFFFF
    // focus border: rgba(255, 255, 255, 0.7) = 0xB3FFFFFF

    final Color background = _isFocused
        ? const Color(0x73FFFFFF) // 0.45 opacity
        : const Color(0x59FFFFFF); // 0.35 opacity

    final Color borderColor = _isFocused
        ? const Color(0xB3FFFFFF) // 0.7 opacity
        : const Color(0x80FFFFFF); // 0.5 opacity

    final Color iconColor = const Color(0xFF6B7280); // text-gray-500

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16), // rounded-2xl
        border: Border.all(color: borderColor, width: 1),
        boxShadow: _isFocused
            ? [
                const BoxShadow(
                  color: Color(0x1A5EADAF), // ring-[#5EADAF] ring-opacity-50
                  blurRadius: 0,
                  spreadRadius: 2,
                  offset: Offset(0, 0),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            color: background,
            child: Row(
              children: [
                // Leading icon with proper spacing: left-3 sm:left-4 = 12px/16px
                if (widget.leadingIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 14, right: 0),
                    child: IconTheme(
                      data: IconThemeData(color: iconColor, size: 20),
                      child: widget.leadingIcon!,
                    ),
                  ),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    onChanged: widget.onChanged,
                    obscureText: widget.obscureText,
                    keyboardType: widget.keyboardType,
                    enabled: widget.enabled,
                    textInputAction: widget.textInputAction,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: const Color(0xFF1F2937), // text-gray-800
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 15,
                        color: const Color(0xFF6B7280), // placeholder-gray-500
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      // React: py-3 sm:py-3.5 = 12px/14px vertical
                      // React: pl-10 sm:pl-12 = 40px/48px left (with icon), pl-3 sm:pl-4 = 12px/16px (without)
                      // React: pr-10 sm:pr-12 = 40px/48px right (with toggle), pr-3 sm:pr-4 = 12px/16px (without)
                      contentPadding: EdgeInsets.only(
                        left: widget.leadingIcon != null ? 8 : 14,
                        right: widget.trailingIcon != null ? 8 : 14,
                        top: 14,
                        bottom: 14,
                      ),
                    ),
                  ),
                ),
                // Trailing icon with proper spacing: right-3 sm:right-4 = 12px/16px
                if (widget.trailingIcon != null)
                  InkWell(
                    onTap: widget.onTrailingTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 0, right: 14),
                      child: IconTheme(
                        data: IconThemeData(color: iconColor, size: 20),
                        child: widget.trailingIcon!,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
