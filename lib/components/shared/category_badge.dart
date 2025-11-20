import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

typedef Category = String;

const Map<Category, Color> _bgColors = {
  'Homework': Color(0xFFE0F2FE),
  'Reading': Color(0xFFEDE9FE),
  'Revision': Color(0xFFD1FAE5),
  'Practice': Color(0xFFFFEDD5),
};

const Map<Category, Color> _textColors = {
  'Homework': Color(0xFF1D4ED8),
  'Reading': Color(0xFF6D28D9),
  'Revision': Color(0xFF047857),
  'Practice': Color(0xFFC2410C),
};

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.category,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });

  final Category category;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final background = _bgColors[category] ?? const Color(0xFFE5E7EB);
    final textColor = _textColors[category] ?? const Color(0xFF374151);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        category,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
