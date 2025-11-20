import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../layout/app_layout.dart';
import '../common/glass_card.dart';

class FriendModel {
  const FriendModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isOnline = false,
    this.isStudying = false,
    this.currentSubject,
    this.studyTimeMinutes,
  });

  final String id;
  final String name;
  final String? avatarUrl;
  final bool isOnline;
  final bool isStudying;
  final String? currentSubject;
  final int? studyTimeMinutes;
}

class FriendsPage extends StatefulWidget {
  const FriendsPage({
    super.key,
    required this.friends,
    this.onNudge,
    this.onViewProfile,
  });

  final List<FriendModel> friends;
  final void Function(FriendModel friend)? onNudge;
  final void Function(FriendModel friend)? onViewProfile;

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  late TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, List<FriendModel>> _buildGroups() {
    final filtered = _searchQuery.trim().isEmpty
        ? widget.friends
        : widget.friends
              .where(
                (f) =>
                    f.name.toLowerCase().contains(_searchQuery.toLowerCase()),
              )
              .toList();

    final Map<String, List<FriendModel>> groups = {};
    for (final friend in filtered) {
      final letter = friend.name.isNotEmpty
          ? friend.name[0].toUpperCase()
          : '#';
      groups.putIfAbsent(letter, () => <FriendModel>[]).add(friend);
    }

    for (final entry in groups.entries) {
      entry.value.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    return Map.fromEntries(
      groups.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupedFriends = _buildGroups();
    final alphabetLetters = groupedFriends.keys.toList();
    final totalFiltered = alphabetLetters.fold<int>(
      0,
      (sum, k) => sum + groupedFriends[k]!.length,
    );

    return AppLayout(
      showHeader: false,
      currentRoute: '/friends',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Friends',
                  style: GoogleFonts.pacifico(
                    fontSize: 40,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                _GlassBadge(
                  label:
                      '$totalFiltered ${totalFiltered == 1 ? 'friend' : 'friends'}',
                ),
              ],
            ),
            const SizedBox(height: 14),
            _GlassSearchBar(controller: _searchController),
            const SizedBox(height: 16),
            if (alphabetLetters.isEmpty)
              _EmptyFriendsState(searchQuery: _searchQuery)
            else
              Column(
                children: alphabetLetters
                    .map(
                      (letter) => _LetterSection(
                        letter: letter,
                        friends: groupedFriends[letter]!,
                        onNudge: widget.onNudge,
                        onViewProfile: widget.onViewProfile,
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _GlassBadge extends StatelessWidget {
  const _GlassBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0x405EADAF),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0x4D5EADAF)),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassSearchBar extends StatefulWidget {
  const _GlassSearchBar({required this.controller});

  final TextEditingController controller;

  @override
  State<_GlassSearchBar> createState() => _GlassSearchBarState();
}

class _GlassSearchBarState extends State<_GlassSearchBar> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      child: Focus(
        onFocusChange: (value) => setState(() => _focused = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _focused
                  ? const Color(0x805EADAF)
                  : const Color(0x66FFFFFF),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: const Color(0x40FFFFFF),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.search,
                      size: 16,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: widget.controller,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: const Color(0xFF1F2937),
                        ),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: 'Search friends...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterSection extends StatelessWidget {
  const _LetterSection({
    required this.letter,
    required this.friends,
    this.onNudge,
    this.onViewProfile,
  });

  final String letter;
  final List<FriendModel> friends;
  final void Function(FriendModel friend)? onNudge;
  final void Function(FriendModel friend)? onViewProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              letter,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
          ),
          Column(
            children: friends
                .map(
                  (friend) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _FriendTile(
                      friend: friend,
                      onNudge: onNudge,
                      onViewProfile: onViewProfile,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _FriendTile extends StatefulWidget {
  const _FriendTile({required this.friend, this.onNudge, this.onViewProfile});

  final FriendModel friend;
  final void Function(FriendModel friend)? onNudge;
  final void Function(FriendModel friend)? onViewProfile;

  @override
  State<_FriendTile> createState() => _FriendTileState();
}

class _FriendTileState extends State<_FriendTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final friend = widget.friend;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onViewProfile == null
            ? null
            : () => widget.onViewProfile!(friend),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          child: GlassCard(
            onTap: widget.onViewProfile == null
                ? null
                : () => widget.onViewProfile!(friend),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _FriendAvatarCircle(friend: friend),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        friend.name,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (friend.isStudying && friend.currentSubject != null)
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xE0E0F2F1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0x4D5EADAF),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.bookOpen,
                                    size: 11,
                                    color: Color(0xFF0F766E),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    friend.currentSubject!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF0F766E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (friend.studyTimeMinutes != null) ...[
                              const SizedBox(width: 6),
                              Text(
                                '${friend.studyTimeMinutes}min',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF4B5563),
                                ),
                              ),
                            ],
                          ],
                        )
                      else
                        Text(
                          friend.isOnline ? 'Available' : 'Offline',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF4B5563),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _NudgeButton(
                  onPressed: widget.onNudge == null
                      ? null
                      : () => widget.onNudge!(friend),
                  friendName: friend.name,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendAvatarCircle extends StatelessWidget {
  const _FriendAvatarCircle({required this.friend});

  final FriendModel friend;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: ClipOval(
            child: friend.avatarUrl != null
                ? Image.network(friend.avatarUrl!, fit: BoxFit.cover)
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        friend.name.substring(0, 2).toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (friend.isStudying)
          Positioned(
            bottom: 1,
            right: 1,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFFEC4899),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 3),
                ],
              ),
            ),
          )
        else if (friend.isOnline)
          Positioned(
            bottom: 1,
            right: 1,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 3),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _NudgeButton extends StatefulWidget {
  const _NudgeButton({this.onPressed, required this.friendName});

  final VoidCallback? onPressed;
  final String friendName;

  @override
  State<_NudgeButton> createState() => _NudgeButtonState();
}

class _NudgeButtonState extends State<_NudgeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0x4DFFFFFF),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0x66FFFFFF)),
              ),
              child: const Icon(
                LucideIcons.hand,
                size: 16,
                color: Color(0xFF374151),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFriendsState extends StatelessWidget {
  const _EmptyFriendsState({required this.searchQuery});

  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0x66FFFFFF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x66FFFFFF)),
            ),
            child: const Center(
              child: Icon(
                LucideIcons.users,
                size: 24,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            searchQuery.trim().isEmpty ? 'No friends yet' : 'No friends found',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            searchQuery.trim().isEmpty
                ? 'Add friends to see them here'
                : 'Try a different search term',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
