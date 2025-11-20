import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../common/glass_card.dart';
import '../layout/app_layout.dart';

class UserInfoDetails {
  const UserInfoDetails({
    required this.name,
    required this.avatarUrl,
    this.bio,
    this.isOnline = false,
    this.isStudying = false,
    this.currentSubject,
    this.studyTimeMinutes,
    this.mutualSubjects = const [],
  });

  final String name;
  final String? avatarUrl;
  final String? bio;
  final bool isOnline;
  final bool isStudying;
  final String? currentSubject;
  final int? studyTimeMinutes;
  final List<String> mutualSubjects;
}

class UserInfoPage extends StatelessWidget {
  const UserInfoPage({
    super.key,
    required this.user,
    required this.onBack,
    this.onViewProfile,
    this.onMute,
    this.onBlock,
  });

  final UserInfoDetails user;
  final VoidCallback onBack;
  final VoidCallback? onViewProfile;
  final VoidCallback? onMute;
  final VoidCallback? onBlock;

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      showHeader: false,
      currentRoute: '/chats',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(LucideIcons.arrowLeft),
                ),
                Text('User Info', style: GoogleFonts.pacifico(fontSize: 32)),
              ],
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                children: [
                  if (user.avatarUrl != null)
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(user.avatarUrl!),
                    )
                  else
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: const Color(0xFF0EA5E9),
                      child: Text(
                        user.name.substring(0, 2).toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (user.bio != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      user.bio!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (user.isStudying && user.currentSubject != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: const Color(0xFFE0F2F1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.bookOpen,
                            size: 14,
                            color: Color(0xFF0F766E),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Studying ${user.currentSubject}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F766E),
                            ),
                          ),
                          if (user.studyTimeMinutes != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              '${user.studyTimeMinutes}min',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: const Color(0xFF0F766E),
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  else
                    Text(
                      user.isOnline ? 'Available' : 'Offline',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: user.isOnline
                            ? const Color(0xFF10B981)
                            : const Color(0xFF9CA3AF),
                      ),
                    ),
                  const SizedBox(height: 14),
                  GlassButton(
                    onPressed: onViewProfile,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.user, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'View Profile',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (user.mutualSubjects.isNotEmpty)
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mutual Subjects',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: user.mutualSubjects
                          .map(
                            (subject) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: const Color(0xFFE0F2F1),
                              ),
                              child: Text(
                                subject,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F766E),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Options',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _OptionButton(
                    icon: LucideIcons.bellOff,
                    label: 'Mute notifications',
                    onTap: onMute,
                  ),
                  const SizedBox(height: 10),
                  _OptionButton(
                    icon: LucideIcons.shield,
                    label: 'Block user',
                    color: const Color(0xFFE11D48),
                    onTap: onBlock,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.icon,
    required this.label,
    this.color = const Color(0xFF374151),
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0x4DFFFFFF),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
