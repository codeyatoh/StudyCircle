import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class GlassDropdown extends StatefulWidget {
  const GlassDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    required this.options,
    this.placeholder = 'Select an option...',
    this.icon,
    this.maxMenuHeight = 128,
  });

  final String? value;
  final ValueChanged<String> onChanged;
  final List<String> options;
  final String placeholder;
  final Widget? icon;
  final double maxMenuHeight;

  @override
  State<GlassDropdown> createState() => _GlassDropdownState();
}

class _GlassDropdownState extends State<GlassDropdown> {
  final LayerLink _layerLink = LayerLink();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  Size _triggerSize = Size.zero;

  @override
  void dispose() {
    _removeOverlay();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _removeOverlay();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    _triggerSize = renderBox.size;
    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _searchFocus.requestFocus();
      }
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (_isOpen) {
      setState(() => _isOpen = false);
    }
    _searchController.clear();
  }

  void _markOverlayDirty() => _overlayEntry?.markNeedsBuild();

  OverlayEntry _buildOverlay() {
    return OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: _removeOverlay,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            CompositedTransformFollower(
              link: _layerLink,
              offset: Offset(0, _triggerSize.height + 8),
              showWhenUnlinked: false,
              child: Material(
                color: Colors.transparent,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: _isOpen ? 1.0 : 0.0),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, -8 * (1 - value)),
                      child: Opacity(opacity: value, child: child),
                    );
                  },
                  child: Container(
                    width: _triggerSize.width,
                    constraints: BoxConstraints(
                      maxHeight: widget.maxMenuHeight + 58, // header height
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 40,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Search header
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            border: Border(
                              bottom: BorderSide(
                                color: Color(0xFFE5E7EB),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              const Positioned(
                                left: 10,
                                child: Icon(
                                  LucideIcons.search,
                                  size: 14,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              TextField(
                                controller: _searchController,
                                focusNode: _searchFocus,
                                onChanged: (_) {
                                  setState(() {});
                                  _markOverlayDirty();
                                },
                                decoration: InputDecoration(
                                  hintText: 'Search subjects...',
                                  hintStyle: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: const Color(0xFF9CA3AF),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 6,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0x805EADAF),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        // Options list
                        Flexible(
                          child: _OptionsList(
                            options: widget.options,
                            selectedValue: widget.value,
                            searchQuery: _searchController.text,
                            maxHeight: widget.maxMenuHeight,
                            onSelect: (value) {
                              widget.onChanged(value);
                              _removeOverlay();
                            },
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

  @override
  Widget build(BuildContext context) {
    final bool hasValue =
        widget.value != null && widget.value!.trim().isNotEmpty;

    // React colors:
    // Default: rgba(255, 255, 255, 0.4) = 0x66FFFFFF bg, rgba(255, 255, 255, 0.5) border
    // Hover: rgba(255, 255, 255, 0.5) bg, rgba(255, 255, 255, 0.6) border
    // Active: rgba(255, 255, 255, 0.5) bg, rgba(94, 173, 175, 0.5) border

    final Color triggerBg = _isOpen
        ? const Color(0x80FFFFFF) // 0.5 opacity active
        : const Color(0x66FFFFFF); // 0.4 opacity default

    final Color triggerBorder = _isOpen
        ? const Color(0x805EADAF) // rgba(94, 173, 175, 0.5)
        : const Color(0x80FFFFFF); // rgba(255, 255, 255, 0.5)

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: triggerBorder, width: 1),
              boxShadow: _isOpen
                  ? [
                      const BoxShadow(
                        color: Color(0x1A5EADAF),
                        blurRadius: 0,
                        spreadRadius: 2,
                        offset: Offset(0, 0),
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: triggerBg,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      if (widget.icon != null) ...[
                        DefaultTextStyle.merge(
                          style: const TextStyle(
                            color: Color(0xFF374151),
                            fontSize: 14,
                          ),
                          child: IconTheme(
                            data: const IconThemeData(
                              color: Color(0xFF374151),
                              size: 18,
                            ),
                            child: widget.icon!,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          hasValue ? widget.value! : widget.placeholder,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: hasValue
                                ? FontWeight.w500
                                : FontWeight.w400,
                            color: hasValue
                                ? const Color(0xFF1F2937)
                                : const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isOpen ? 0.5 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: const Icon(
                          LucideIcons.chevronDown,
                          size: 18,
                          color: Color(0xFF374151),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionsList extends StatelessWidget {
  const _OptionsList({
    required this.options,
    required this.selectedValue,
    required this.searchQuery,
    required this.maxHeight,
    required this.onSelect,
  });

  final List<String> options;
  final String? selectedValue;
  final String searchQuery;
  final double maxHeight;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final filtered = options
        .where(
          (option) => option.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();

    if (filtered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Text(
            'No subjects found',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF9CA3AF),
            ),
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: filtered.length,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          final option = filtered[index];
          final selected = option == selectedValue;
          return InkWell(
            onTap: () => onSelect(option),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: selected
                  ? const Color(0x405EADAF) // rgba(94, 173, 175, 0.25)
                  : Colors.transparent,
              child: Text(
                option,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
