import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/avatar_helpers.dart';

// Exact React color values converted to Flutter
const Color _navBackground = Color(0x40FFFFFF); // rgba(255, 255, 255, 0.25)
const Color _navBorder = Color(0x66FFFFFF); // rgba(255, 255, 255, 0.4)
const Color _inactiveColor = Color(0xFF6B7280); // #6B7280 from React
const Color _activeTextColor = Color(0xFF1F2937); // closer to design text
const Color _accentColor = Color(0xFF5EADAF); // #5EADAF

class NavigationItem {
  const NavigationItem({
    required this.id,
    required this.name,
    required this.path,
    this.icon,
    this.useAvatar = false,
    this.color = _accentColor,
  });

  final String id;
  final String name;
  final String path;
  final IconData? icon;
  final bool useAvatar;
  final Color color;
}

class BottomNav extends StatefulWidget {
  const BottomNav({
    super.key,
    required this.currentRoute,
    this.onRouteSelected,
  });

  final String currentRoute;
  final ValueChanged<String>? onRouteSelected;

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  String? _userAvatar;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
  }

  Future<void> _loadAvatar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final avatar = prefs.getString('userProfileAvatar');
      if (avatar != null && avatar.isNotEmpty) {
        setState(() {
          _userAvatar = avatar;
        });
      }
    } catch (error) {
      debugPrint('Error loading avatar: $error');
    }
  }

  List<NavigationItem> get _navigationItems => const [
    NavigationItem(
      id: 'home',
      name: 'Home',
      path: '/home',
      icon: LucideIcons.house,
    ),
    NavigationItem(
      id: 'studyroom',
      name: 'Study Room',
      path: '/studyroom',
      icon: LucideIcons.bookOpen,
    ),
    NavigationItem(
      id: 'friends',
      name: 'Friends',
      path: '/friends',
      icon: LucideIcons.users,
    ),
    NavigationItem(
      id: 'mypage',
      name: 'Profile',
      path: '/mypage',
      icon: LucideIcons.userRound,
      useAvatar: true,
    ),
  ];

  bool _isActive(String path) {
    if (path == '/home') {
      return widget.currentRoute == '/home' ||
          widget.currentRoute == '/dashboard';
    }
    return widget.currentRoute == path;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Padding(
        padding: const EdgeInsets.all(16), // React: p-4
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 512), // max-w-lg
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9999), // rounded-full
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // blur(10px)
                child: Container(
                  decoration: BoxDecoration(
                    color: _navBackground,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: _navBorder, width: 1),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x26000000), // shadow-xl approximation
                        blurRadius: 25,
                        offset: Offset(0, 10),
                        spreadRadius: -5,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ), // closer to mock
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _navigationItems.map((item) {
                      final bool active = _isActive(item.path);
                      final bool showAvatar =
                          item.useAvatar && _userAvatar != null;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _NavButton(
                          item: item,
                          active: active,
                          showAvatar: showAvatar,
                          avatarUrl: _userAvatar,
                          onTap: () => _handleNavigation(item.path),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleNavigation(String path) {
    if (_isActive(path)) return;
    if (widget.onRouteSelected != null) {
      widget.onRouteSelected!(path);
    } else if (mounted) {
      Navigator.of(context).pushReplacementNamed(path);
    }
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.showAvatar,
    required this.onTap,
    this.avatarUrl,
  });

  final NavigationItem item;
  final bool active;
  final bool showAvatar;
  final String? avatarUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // React: backgroundColor: active ? `${item.color}40` : 'transparent'
    final Color backgroundColor = active
        ? item.color.withValues(alpha: 0.2) // subtle pill
        : Colors.transparent;

    // React: color: active ? '#000000' : '#6B7280'
    final Color foregroundColor = active ? _activeTextColor : _inactiveColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(9999),
          // React glass-active border
          border: active
              ? Border.all(
                  color: const Color(0x4DFFFFFF), // rgba(255, 255, 255, 0.3)
                  width: 1,
                )
              : null,
        ),
        padding: EdgeInsets.symmetric(
          vertical: 10, // React: py-2.5
          horizontal: active ? 16 : 12,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon or Avatar
            if (showAvatar && avatarUrl != null)
              _NavAvatar(url: avatarUrl!, color: foregroundColor)
            else if (item.icon != null)
              Icon(item.icon, size: 20, color: foregroundColor)
            else
              Icon(LucideIcons.circle, size: 18, color: foregroundColor),

            // Label (only when active)
            if (active) ...[
              const SizedBox(width: 8), // React: gap-2
              Flexible(
                child: Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    fontSize: 12, // React: text-xs
                    fontWeight: FontWeight.w500, // React: font-medium
                    color: foregroundColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavAvatar extends StatelessWidget {
  const _NavAvatar({required this.url, required this.color});

  final String url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final provider = resolveAvatarImage(url);
    if (provider == null) {
      return Icon(LucideIcons.userRound, size: 18, color: color);
    }
    return Container(
      width: 24, // React: nav-avatar width: 24px
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color,
          width: 2, // React: border: 2px solid currentColor
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image(image: provider, fit: BoxFit.cover),
    );
  }
}
