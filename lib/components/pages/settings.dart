import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../layout/app_layout.dart';

class SettingOption {
  const SettingOption({
    required this.id,
    required this.label,
    required this.icon,
    this.path,
  });

  final String id;
  final String label;
  final IconData icon;
  final String? path;
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onOptionSelected,
    required this.onLogout,
  });

  final ValueChanged<SettingOption> onOptionSelected;
  final VoidCallback onLogout;

  List<SettingOption> get _options => const [
    SettingOption(id: 'profile', label: 'Edit Profile', icon: LucideIcons.user),
    SettingOption(id: 'privacy', label: 'Privacy', icon: LucideIcons.shield),
    SettingOption(
      id: 'notifications',
      label: 'Notifications',
      icon: LucideIcons.bell,
    ),
    SettingOption(
      id: 'preferences',
      label: 'App Preferences',
      icon: LucideIcons.slidersHorizontal,
    ),
    SettingOption(
      id: 'notes',
      label: 'Study Notes',
      icon: LucideIcons.bookOpen,
      path: '/notes',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      showHeader: false,
      currentRoute: '/home',
      scrollable: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(LucideIcons.arrowLeft),
              ),
              const SizedBox(width: 12),
              Text(
                'Settings',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemBuilder: (context, index) {
                final option = _options[index];
                return GestureDetector(
                  onTap: () => onOptionSelected(option),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: const Color(0x4DFFFFFF),
                      border: Border.all(color: const Color(0x33FFFFFF)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0x33FFFFFF),
                          ),
                          child: Icon(option.icon, color: Colors.black87),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            option.label,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          LucideIcons.chevronRight,
                          color: Color(0xFF9CA3AF),
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: _options.length,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onLogout,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: const Color(0xFFF87171),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            icon: const Icon(LucideIcons.logOut),
            label: Text(
              'Logout',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
