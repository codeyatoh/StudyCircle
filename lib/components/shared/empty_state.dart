import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EmptyStateAction {
  const EmptyStateAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  final Widget icon;
  final String title;
  final String description;
  final EmptyStateAction? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withOpacity(0.4)),
          ),
          alignment: Alignment.center,
          child: icon,
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF6B7280),
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: action!.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5EADAF),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Text(
              action!.label,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ],
    );
  }
}
