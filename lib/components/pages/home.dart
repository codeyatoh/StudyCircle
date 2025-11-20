import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../layout/app_layout.dart';
import '../common/glass_card.dart';
import '../utils/avatar_helpers.dart';

class HomeUserSummary {
  const HomeUserSummary({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isOnline = false,
    this.isStudying = false,
    this.currentSubject,
    this.studyTimeMinutes,
    this.isFriend = false,
  });

  final String id;
  final String name;
  final String? avatarUrl;
  final bool isOnline;
  final bool isStudying;
  final String? currentSubject;
  final int? studyTimeMinutes;
  final bool isFriend;
}

enum StudySessionType { post, challenge }

class SubjectHoursModel {
  const SubjectHoursModel({required this.subject, required this.hours});

  final String subject;
  final double hours;
}

class StudySessionModel {
  const StudySessionModel({
    required this.id,
    required this.userName,
    required this.userAvatar,
    required this.status,
    required this.goal,
    required this.type,
    required this.timestamp,
    required this.likes,
    required this.isLiked,
    required this.isStarred,
    required this.commentsCount,
    this.subject,
    this.hours,
    this.subjects,
    this.progress,
    this.dateRange,
  });

  final String id;
  final String userName;
  final String userAvatar;
  final String status; // Studying, Break, Completed
  final String goal;
  final StudySessionType type;
  final String? subject;
  final double? hours;
  final List<SubjectHoursModel>? subjects;
  final int? progress;
  final String? dateRange;
  final String timestamp;
  final int likes;
  final bool isLiked;
  final bool isStarred;
  final int commentsCount;

  StudySessionModel copyWith({bool? isLiked, bool? isStarred, int? likes}) {
    return StudySessionModel(
      id: id,
      userName: userName,
      userAvatar: userAvatar,
      status: status,
      goal: goal,
      type: type,
      subject: subject,
      hours: hours,
      subjects: subjects,
      progress: progress,
      dateRange: dateRange,
      timestamp: timestamp,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      isStarred: isStarred ?? this.isStarred,
      commentsCount: commentsCount,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.currentUserAvatar,
    required this.currentUserInitials,
    required this.onlineFriends,
    required this.allUsers,
    required this.initialSessions,
    this.unreadNotifications = 0,
    this.onOpenChats,
    this.onOpenNotifications,
    this.onOpenSettings,
    this.onViewProfile,
  });

  final String? currentUserAvatar;
  final String currentUserInitials;
  final List<HomeUserSummary> onlineFriends;
  final List<HomeUserSummary> allUsers;
  final List<StudySessionModel> initialSessions;
  final int unreadNotifications;

  final VoidCallback? onOpenChats;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSettings;
  final void Function(HomeUserSummary user)? onViewProfile;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isSearchOpen = false;
  String _searchQuery = '';
  late TextEditingController _searchController;

  bool _showComposer = false;
  bool _isChallenge = false;

  late List<StudySessionModel> _sessions;
  final Set<String> _expandedPosts = <String>{};
  final Set<String> _expandedComments = <String>{};

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
    _sessions = List<StudySessionModel>.from(widget.initialSessions);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HomeUserSummary> get _filteredUsers {
    if (_searchQuery.trim().isEmpty) return const <HomeUserSummary>[];
    final q = _searchQuery.toLowerCase();
    return widget.allUsers
        .where((u) => u.name.toLowerCase().contains(q))
        .toList();
  }

  List<HomeUserSummary> get _recommendedFriends {
    return widget.allUsers.where((u) => !u.isFriend).take(3).toList();
  }

  LinearGradient _statusGradient(String status) {
    switch (status) {
      case 'Studying':
        return const LinearGradient(
          colors: [Color(0xFFEC4899), Color(0xFFFB7185)],
        );
      case 'Break':
        return const LinearGradient(
          colors: [Color(0xFFFBBF24), Color(0xFFF97316)],
        );
      case 'Completed':
        return const LinearGradient(
          colors: [Color(0xFF4ADE80), Color(0xFF22C55E)],
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF9CA3AF), Color(0xFF6B7280)],
        );
    }
  }

  void _toggleLike(String id) {
    setState(() {
      _sessions = _sessions
          .map(
            (s) => s.id == id
                ? s.copyWith(
                    isLiked: !s.isLiked,
                    likes: s.isLiked ? s.likes - 1 : s.likes + 1,
                  )
                : s,
          )
          .toList();
    });
  }

  void _toggleStar(String id) {
    setState(() {
      _sessions = _sessions
          .map((s) => s.id == id ? s.copyWith(isStarred: !s.isStarred) : s)
          .toList();
    });
  }

  void _toggleExpandSubjects(String id) {
    setState(() {
      if (_expandedPosts.contains(id)) {
        _expandedPosts.remove(id);
      } else {
        _expandedPosts.add(id);
      }
    });
  }

  void _toggleExpandComments(String id) {
    setState(() {
      if (_expandedComments.contains(id)) {
        _expandedComments.remove(id);
      } else {
        _expandedComments.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final onlineFriends = widget.onlineFriends;
    final visibleFriends = onlineFriends.length > 5
        ? onlineFriends.take(5).toList()
        : onlineFriends;
    final remainingCount = onlineFriends.length > visibleFriends.length
        ? onlineFriends.length - visibleFriends.length
        : 0;

    return AppLayout(
      showHeader: false,
      currentRoute: '/home',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            if (_isSearchOpen)
              _buildSearchSection()
            else ...[
              if (onlineFriends.isNotEmpty)
                _OnlineFriendsCard(
                  friends: visibleFriends,
                  remainingCount: remainingCount,
                  onViewAll: () =>
                      widget.onViewProfile?.call(onlineFriends.first),
                  onViewFriend: widget.onViewProfile,
                ),
              const SizedBox(height: 16),
              if (!_showComposer)
                _QuickComposerButton(
                  avatarUrl: widget.currentUserAvatar,
                  initials: widget.currentUserInitials,
                  onTap: () => setState(() => _showComposer = true),
                ),
              if (_showComposer)
                _QuickComposer(
                  isChallenge: _isChallenge,
                  onCancel: () {
                    setState(() {
                      _showComposer = false;
                      _isChallenge = false;
                    });
                  },
                  onToggleChallenge: () =>
                      setState(() => _isChallenge = !_isChallenge),
                  onChangeText: (_) {},
                  onChangeSubject: (_) {},
                  onSubmit: () {
                    // Hook into backend; for now just closes composer.
                    setState(() {
                      _showComposer = false;
                      _isChallenge = false;
                    });
                  },
                  avatarUrl: widget.currentUserAvatar,
                  initials: widget.currentUserInitials,
                ),
              const SizedBox(height: 20),
              Column(
                children: _sessions
                    .map(
                      (session) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _SessionCard(
                          session: session,
                          isExpanded: _expandedPosts.contains(session.id),
                          commentsExpanded: _expandedComments.contains(session.id),
                          statusGradient: _statusGradient(session.status),
                          onToggleSubjects: () =>
                              _toggleExpandSubjects(session.id),
                          onToggleLike: () => _toggleLike(session.id),
                          onToggleStar: () => _toggleStar(session.id),
                          onToggleComments: () => _toggleExpandComments(session.id),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    if (!_isSearchOpen) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Home',
            style: GoogleFonts.pacifico(
              fontSize: 40,
              color: const Color(0xFF1F2937),
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _isSearchOpen = true),
                icon: const Icon(
                  LucideIcons.search,
                  size: 20,
                  color: Color(0xFF374151),
                ),
              ),
              IconButton(
                onPressed: widget.onOpenChats,
                icon: const Icon(
                  LucideIcons.messageCircle,
                  size: 20,
                  color: Color(0xFF374151),
                ),
              ),
              Stack(
                children: [
                  IconButton(
                    onPressed: widget.onOpenNotifications,
                    icon: const Icon(
                      LucideIcons.bell,
                      size: 20,
                      color: Color(0xFF374151),
                    ),
                  ),
                  if (widget.unreadNotifications > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEC4899), Color(0xFFEF4444)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          widget.unreadNotifications > 9
                              ? '9+'
                              : '${widget.unreadNotifications}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              IconButton(
                onPressed: widget.onOpenSettings,
                icon: const Icon(
                  LucideIcons.settings,
                  size: 20,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _GlassSearchBar(
            controller: _searchController,
            hint: 'Search users...',
          ),
        ),
        IconButton(
          onPressed: () {
            setState(() {
              _isSearchOpen = false;
              _searchQuery = '';
              _searchController.clear();
            });
          },
          icon: const Icon(LucideIcons.x, size: 20, color: Color(0xFF374151)),
        ),
      ],
    );
  }

  Widget _buildSearchSection() {
    final results = _filteredUsers;
    if (_searchQuery.trim().isEmpty) {
      final history = const ['Sarah Kim', 'Michael Chen', 'Emily Rodriguez'];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (history.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Recent Searches',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: history
                  .map(
                    (term) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(100),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                LucideIcons.clock,
                                size: 16,
                                color: Color(0xFF4B5563),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                term,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                            ),
                            const Icon(
                              LucideIcons.chevronRight,
                              size: 16,
                              color: Color(0xFF9CA3AF),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (_recommendedFriends.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Recommended Friends',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: _recommendedFriends
                  .map(
                    (user) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _SearchResultTile(
                        user: user,
                        onTap: widget.onViewProfile,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Results for "$_searchQuery"',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        if (results.isEmpty)
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(100),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.search,
                    size: 24,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No users found',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Try a different search term',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: results
                .map(
                  (u) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SearchResultTile(
                      user: u,
                      onTap: widget.onViewProfile,
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _GlassSearchBar extends StatelessWidget {
  const _GlassSearchBar({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0x4DFFFFFF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x66FFFFFF)),
          ),
          child: Row(
            children: [
              const Icon(
                LucideIcons.search,
                size: 18,
                color: Color(0xFF4B5563),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF111827),
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: hint,
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.user, this.onTap});

  final HomeUserSummary user;
  final void Function(HomeUserSummary user)? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap == null ? null : () => onTap!(user),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            _UserAvatar(user: user),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.name,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      if (user.isFriend)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2F1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Friend',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F766E),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (user.isStudying && user.currentSubject != null)
                    Row(
                      children: [
                        Text(
                          'Studying ${user.currentSubject}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                        if (user.studyTimeMinutes != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            '• ${user.studyTimeMinutes}min',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ],
                    )
                  else
                    Text(
                      user.isOnline ? 'Available' : 'Offline',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF6B7280),
                      ),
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

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.user});

  final HomeUserSummary user;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: ClipOval(
            child: user.avatarUrl != null
                ? Image.network(user.avatarUrl!, fit: BoxFit.cover)
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        user.name.substring(0, 2).toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (user.isStudying)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFFEC4899),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          )
        else if (user.isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _OnlineFriendsCard extends StatelessWidget {
  const _OnlineFriendsCard({
    required this.friends,
    required this.remainingCount,
    this.onViewAll,
    this.onViewFriend,
  });

  final List<HomeUserSummary> friends;
  final int remainingCount;
  final VoidCallback? onViewAll;
  final void Function(HomeUserSummary user)? onViewFriend;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Online Friends',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...friends.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: onViewFriend == null ? null : () => onViewFriend!(f),
                    child: _OnlineAvatar(user: f, count: 0),
                  ),
                ),
              ),
              if (remainingCount > 0)
                GestureDetector(
                  onTap: onViewAll,
                  child: _OnlineAvatar.extra(count: remainingCount),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OnlineAvatar extends StatelessWidget {
  const _OnlineAvatar({this.user, required this.count});

  const _OnlineAvatar.extra({required this.count}) : user = null;

  final HomeUserSummary? user;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xE65EADAF),
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '+$count',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    final u = user!;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipOval(
            child: u.avatarUrl != null
                ? Image.network(u.avatarUrl!, fit: BoxFit.cover)
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        u.name.substring(0, 1).toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        Positioned(
          bottom: -1,
          right: -1,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickComposerButton extends StatelessWidget {
  const _QuickComposerButton({
    required this.avatarUrl,
    required this.initials,
    required this.onTap,
  });

  final String? avatarUrl;
  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _CurrentUserAvatar(avatarUrl: avatarUrl, initials: initials),
            const SizedBox(width: 12),
            Text(
              'Share your study progress...',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentUserAvatar extends StatelessWidget {
  const _CurrentUserAvatar({required this.avatarUrl, required this.initials});

  final String? avatarUrl;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final imageProvider = resolveAvatarImage(avatarUrl);
    return SizedBox(
      width: 48,
      height: 48,
      child: ClipOval(
        child: imageProvider != null
            ? Image(image: imageProvider, fit: BoxFit.cover)
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                  ),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _QuickComposer extends StatelessWidget {
  const _QuickComposer({
    required this.isChallenge,
    required this.onCancel,
    required this.onToggleChallenge,
    required this.onChangeText,
    required this.onChangeSubject,
    required this.onSubmit,
    required this.avatarUrl,
    required this.initials,
  });

  final bool isChallenge;
  final VoidCallback onCancel;
  final VoidCallback onToggleChallenge;
  final ValueChanged<String> onChangeText;
  final ValueChanged<String> onChangeSubject;
  final VoidCallback onSubmit;
  final String? avatarUrl;
  final String initials;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CurrentUserAvatar(avatarUrl: avatarUrl, initials: initials),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: TextField(
                    maxLines: 4,
                    minLines: 3,
                    onChanged: onChangeText,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF111827),
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      hintText: isChallenge
                          ? 'Describe your challenge goal...'
                          : 'Share your study goal or progress...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: onChangeSubject,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF111827),
            ),
            decoration: InputDecoration(
              prefixIcon: const Icon(
                LucideIcons.bookOpen,
                size: 18,
                color: Color(0xFF374151),
              ),
              hintText: isChallenge ? 'Primary Subject' : 'Subject',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF9CA3AF),
              ),
              filled: true,
              fillColor: const Color(0x66FFFFFF),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
          ),
          // Challenge-specific fields (expanded when isChallenge is true)
          if (isChallenge) ...[
            const SizedBox(height: 12),
            // Date Range Section
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x1A8B5CF6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0x4D8B5CF6),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.calendar,
                        size: 16,
                        color: Color(0xFF5B21B6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Challenge Duration',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF5B21B6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.calendarDays,
                                size: 14,
                                color: Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Start Date',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        LucideIcons.arrowRight,
                        size: 16,
                        color: Color(0xFF9CA3AF),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.calendarDays,
                                size: 14,
                                color: Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'End Date',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Additional Subjects Section
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x1A8B5CF6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0x4D8B5CF6),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.bookMarked,
                            size: 16,
                            color: Color(0xFF5B21B6),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Additional Subjects',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5B21B6),
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () {
                          // Add another subject field
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(
                          LucideIcons.plus,
                          size: 14,
                          color: Color(0xFF5B21B6),
                        ),
                        label: Text(
                          'Add',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5B21B6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add more subjects to your challenge',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onToggleChallenge,
            icon: Icon(
              LucideIcons.target,
              size: 18,
              color: isChallenge
                  ? const Color(0xFF5B21B6)
                  : const Color(0xFF2C5F5F),
            ),
            label: Text(
              isChallenge ? 'Challenge Mode Active' : 'Make it a Challenge',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isChallenge
                    ? const Color(0xFF5B21B6)
                    : const Color(0xFF2C5F5F),
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 10),
              backgroundColor: isChallenge
                  ? const Color(0x4D8B5CF6)
                  : const Color(0x4D5EADAF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isChallenge
                      ? const Color(0x808B5CF6)
                      : const Color(0x665EADAF),
                  width: isChallenge ? 2 : 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4B5563),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: const Color(0xFF5EADAF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    shadowColor: const Color(0x335EADAF),
                    elevation: 4,
                  ),
                  child: Text(
                    isChallenge ? 'Start Challenge' : 'Post',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.isExpanded,
    required this.commentsExpanded,
    required this.statusGradient,
    required this.onToggleSubjects,
    required this.onToggleLike,
    required this.onToggleStar,
    required this.onToggleComments,
  });

  final StudySessionModel session;
  final bool isExpanded;
  final bool commentsExpanded;
  final LinearGradient statusGradient;
  final VoidCallback onToggleSubjects;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleStar;
  final VoidCallback onToggleComments;

  @override
  Widget build(BuildContext context) {
    final subjects = session.subjects ?? const <SubjectHoursModel>[];
    final showAllSubjects = isExpanded || subjects.length <= 2;
    final visibleSubjects = showAllSubjects
        ? subjects
        : subjects.take(2).toList();

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: ClipOval(
                  child: Image.network(session.userAvatar, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            session.userName,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF111827),
                            ),
                          ),
                        ),
                        Text(
                          session.timestamp,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: statusGradient,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            session.status,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (session.type == StudySessionType.challenge) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Challenge',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE5E7EB),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        session.goal,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (session.type == StudySessionType.post &&
              session.subject != null &&
              session.hours != null)
            _SubjectRow(subject: session.subject!, hours: session.hours!),
          if (session.type == StudySessionType.challenge && subjects.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (session.dateRange != null) ...[
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.calendar,
                        size: 16,
                        color: Color(0xFF4B5563),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        session.dateRange!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF4B5563),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Column(
                  children: visibleSubjects
                      .map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SubjectRow(
                            subject: s.subject,
                            hours: s.hours,
                          ),
                        ),
                      )
                      .toList(),
                ),
                if (subjects.length > 2)
                  TextButton(
                    onPressed: onToggleSubjects,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: const Color(0x265EADAF),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isExpanded
                              ? 'Show Less'
                              : 'See More (${subjects.length - 2} more)',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          LucideIcons.chevronDown,
                          size: 16,
                          color: const Color(0xFF0F766E),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          if (session.progress != null) ...[
            const SizedBox(height: 10),
            _ProgressRow(progress: session.progress!),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionIconButton(
                icon: LucideIcons.messageSquare,
                label: '${session.commentsCount}',
                isFilled: commentsExpanded,
                color: commentsExpanded
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF4B5563),
                onTap: onToggleComments,
              ),
              const SizedBox(width: 10),
              _ActionIconButton(
                icon: LucideIcons.heart,
                label: '${session.likes}',
                isFilled: session.isLiked,
                color: session.isLiked
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF4B5563),
                onTap: onToggleLike,
              ),
              const SizedBox(width: 10),
              _ActionIconButton(
                icon: LucideIcons.star,
                label: '',
                isFilled: session.isStarred,
                color: session.isStarred
                    ? const Color(0xFFEAB308)
                    : const Color(0xFF4B5563),
                onTap: onToggleStar,
              ),
              const Spacer(),
              _ShareMenuButton(),
            ],
          ),
          // Comments Section - Expands when comment button is clicked
          if (commentsExpanded) ...[
            const SizedBox(height: 16),
            _CommentsSection(sessionId: session.id),
          ],
        ],
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.subject, required this.hours});

  final String subject;
  final double hours;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.bookOpen, size: 18, color: Color(0xFF0F766E)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              subject,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            ),
          ),
          const Icon(LucideIcons.clock, size: 16, color: Color(0xFF4B5563)),
          const SizedBox(width: 4),
          Text(
            '${hours}h',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.progress});

  final int progress;

  Color _badgeBorderColor() {
    if (progress < 40) return const Color(0xFFFB7185);
    if (progress < 70) return const Color(0xFFFACC15);
    return const Color(0xFF22C55E);
  }

  LinearGradient _barGradient() {
    if (progress < 40) {
      return const LinearGradient(
        colors: [Color(0xFFFB7185), Color(0xFFFB7185)],
      );
    }
    if (progress < 70) {
      return const LinearGradient(
        colors: [Color(0xFFFACC15), Color(0xFFF97316)],
      );
    }
    return const LinearGradient(colors: [Color(0xFF4ADE80), Color(0xFF22C55E)]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF374151),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0x66FFFFFF),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _badgeBorderColor(), width: 2),
              ),
              child: Text(
                '$progress%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _badgeBorderColor(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              height: 6,
              width: progress.clamp(0, 100).toDouble(),
              decoration: BoxDecoration(
                gradient: _barGradient(),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.label,
    required this.isFilled,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isFilled;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color, fill: isFilled ? 1.0 : 0.0),
          if (label.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ShareMenuButton extends StatelessWidget {
  const _ShareMenuButton();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Row(
        children: [
          Icon(
            LucideIcons.share2,
            size: 20,
            color: const Color(0xFF4B5563),
            fill: 0.0,
          ),
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      elevation: 8,
      offset: const Offset(0, 8),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'share',
          child: Row(
            children: [
              const Icon(
                LucideIcons.share2,
                size: 18,
                color: Color(0xFF10B981),
              ),
              const SizedBox(width: 12),
              Text(
                'Share',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'quote',
          child: Row(
            children: [
              const Icon(
                LucideIcons.quote,
                size: 18,
                color: Color(0xFF6366F1),
              ),
              const SizedBox(width: 12),
              Text(
                'Quote Share',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
      ],
      onSelected: (String value) {
        // Handle share action
        if (value == 'share') {
          // Share functionality
        } else if (value == 'quote') {
          // Quote share functionality
        }
      },
    );
  }
}

class _CommentsSection extends StatelessWidget {
  const _CommentsSection({required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    // Mock comments data  
    final comments = [
      {
        'id': '1',
        'userName': 'Sarah Kim',
        'userAvatar': 'https://i.pravatar.cc/150?img=1',
        'comment': 'Great progress! Keep it up! 🎉',
        'timestamp': '2h ago',
        'replies': [
          {
            'id': 'r1',
            'userName': 'Michael Chen',
            'userAvatar': 'https://i.pravatar.cc/150?img=3',
            'comment': 'Totally agree!',
            'timestamp': '1h ago',
          },
        ],
      },
      {
        'id': '2',
        'userName': 'Emily Rodriguez',
        'userAvatar': 'https://i.pravatar.cc/150?img=5',
        'comment': 'How did you manage to stay focused for so long?',
        'timestamp': '4h ago',
        'replies': [],
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x1A5EADAF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0x4D5EADAF),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.messageSquare,
                size: 16,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 8),
              Text(
                'Comments',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F766E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Comments List
          ...comments.map((comment) => _CommentCard(comment: comment)),
          const SizedBox(height: 12),
          // Add Comment Input
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: TextField(
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF111827),
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      hintText: 'Write a comment...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  // Post comment
                },
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF5EADAF),
                  shape: const CircleBorder(),
                ),
                icon: const Icon(
                  LucideIcons.send,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommentCard extends StatefulWidget {
  const _CommentCard({required this.comment});

  final Map<String, dynamic> comment;

  @override
  State<_CommentCard> createState() => _CommentCardState();
}

class _CommentCardState extends State<_CommentCard> {
  bool _showReplyInput = false;

  @override
  Widget build(BuildContext context) {
    final replies = (widget.comment['replies'] as List?) ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundImage: NetworkImage(widget.comment['userAvatar']),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.comment['userName'],
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.comment['comment'],
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF374151),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          widget.comment['timestamp'],
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(width: 12),
                        TextButton(
                          onPressed: () {
                            setState(() => _showReplyInput = !_showReplyInput);
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Reply',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F766E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Replies
          if (replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 42, top: 8),
              child: Column(
                children: replies.map<Widget>((reply) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundImage: NetworkImage(reply['userAvatar']),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  reply['userName'],
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reply['comment'],
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: const Color(0xFF374151),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reply['timestamp'],
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          // Reply Input
          if (_showReplyInput)
            Padding(
              padding: const EdgeInsets.only(left: 42, top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: TextField(
                        autofocus: true,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF111827),
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          hintText: 'Write a reply...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      // Post reply
                      setState(() => _showReplyInput = false);
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF5EADAF),
                      padding: const EdgeInsets.all(8),
                      minimumSize: const Size(32, 32),
                      shape: const CircleBorder(),
                    ),
                    icon: const Icon(
                      LucideIcons.send,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
