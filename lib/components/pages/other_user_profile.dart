import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../utils/avatar_helpers.dart';

class SubjectHours {
  const SubjectHours({required this.subject, required this.hours});

  final String subject;
  final double hours;
}

class OriginalPost {
  const OriginalPost({
    required this.userName,
    required this.userAvatar,
    required this.goal,
    this.subject,
    this.hours,
    this.subjects,
    this.progress,
    this.dateRange,
  });

  final String userName;
  final String userAvatar;
  final String goal;
  final String? subject;
  final double? hours;
  final List<SubjectHours>? subjects;
  final int? progress;
  final String? dateRange;
}

class OtherUserPost {
  const OtherUserPost({
    required this.id,
    required this.type,
    required this.goal,
    required this.timestamp,
    required this.likes,
    required this.comments,
    this.subject,
    this.hours,
    this.subjects,
    this.progress,
    this.dateRange,
    this.isLiked = false,
    this.isStarred = false,
    this.isShared = false,
    this.originalPost,
    this.sharedComment,
  });

  final String id;
  final String type;
  final String goal;
  final String timestamp;
  final int likes;
  final int comments;
  final String? subject;
  final double? hours;
  final List<SubjectHours>? subjects;
  final int? progress;
  final String? dateRange;
  final bool isLiked;
  final bool isStarred;
  final bool isShared;
  final OriginalPost? originalPost;
  final String? sharedComment;

  OtherUserPost copyWith({int? likes, bool? isLiked, bool? isStarred}) {
    return OtherUserPost(
      id: id,
      type: type,
      goal: goal,
      timestamp: timestamp,
      likes: likes ?? this.likes,
      comments: comments,
      subject: subject,
      hours: hours,
      subjects: subjects,
      progress: progress,
      dateRange: dateRange,
      isLiked: isLiked ?? this.isLiked,
      isStarred: isStarred ?? this.isStarred,
      isShared: isShared,
      originalPost: originalPost,
      sharedComment: sharedComment,
    );
  }
}

class CompletedTask {
  const CompletedTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.completedAt,
  });

  final String id;
  final String title;
  final String subject;
  final String completedAt;
}

class OtherUserProfilePage extends StatefulWidget {
  const OtherUserProfilePage({
    super.key,
    required this.name,
    this.avatarUrl,
    required this.posts,
    required this.completedTasks,
    required this.onBack,
    this.isOnline = true,
    this.isStudying = false,
    this.currentSubject,
    this.studyTimeMinutes,
    this.bio,
    this.mutualFriends = 3,
    this.totalStudyHours = 72,
    this.weeklyHours = 15,
    this.currentStreak = 8,
  });

  final String name;
  final String? avatarUrl;
  final List<OtherUserPost> posts;
  final List<CompletedTask> completedTasks;
  final VoidCallback onBack;
  final bool isOnline;
  final bool isStudying;
  final String? currentSubject;
  final int? studyTimeMinutes;
  final String? bio;
  final int mutualFriends;
  final int totalStudyHours;
  final int weeklyHours;
  final int currentStreak;

  @override
  State<OtherUserProfilePage> createState() => _OtherUserProfilePageState();
}

class _OtherUserProfilePageState extends State<OtherUserProfilePage> {
  bool _isFriend = false;
  late List<OtherUserPost> _posts;
  final Set<String> _expandedPostIds = <String>{};

  @override
  void initState() {
    super.initState();
    _posts = List<OtherUserPost>.from(widget.posts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildProfileHeader(),
                const SizedBox(height: 20),
                _buildStudyProgress(),
                const SizedBox(height: 20),
                _buildPostsSection(),
                const SizedBox(height: 12),
                _buildTasksSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleLike(String id) {
    setState(() {
      _posts = _posts
          .map(
            (post) => post.id == id
                ? post.copyWith(
                    isLiked: !post.isLiked,
                    likes: post.isLiked ? post.likes - 1 : post.likes + 1,
                  )
                : post,
          )
          .toList();
    });
  }

  void _toggleStar(String id) {
    setState(() {
      _posts = _posts
          .map(
            (post) => post.id == id
                ? post.copyWith(isStarred: !post.isStarred)
                : post,
          )
          .toList();
    });
  }

  void _toggleExpand(String id) {
    setState(() {
      if (_expandedPostIds.contains(id)) {
        _expandedPostIds.remove(id);
      } else {
        _expandedPostIds.add(id);
      }
    });
  }

  Color _progressColor(int progress) {
    if (progress < 40) return const Color(0xFFF87171);
    if (progress < 70) return const Color(0xFFFBBF24);
    return const Color(0xFF4ADE80);
  }

  Color _progressBorderColor(int progress) {
    if (progress < 40) return const Color(0xFFFCA5A5);
    if (progress < 70) return const Color(0xFFFDE68A);
    return const Color(0xFF86EFAC);
  }

  List<Color> _progressGradient(int progress) {
    if (progress < 40) {
      return const [Color(0xFFF87171), Color(0xFFFB7185)];
    }
    if (progress < 70) {
      return const [Color(0xFFFBBF24), Color(0xFFF59E0B)];
    }
    return const [Color(0xFF4ADE80), Color(0xFF10B981)];
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            children: [
              GestureDetector(
                onTap: widget.onBack,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.transparent,
                  ),
                  child: const Icon(
                    LucideIcons.arrowLeft,
                    size: 20,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Profile',
                style: GoogleFonts.pacifico(
                  fontSize: 36,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
          ),
          child: Column(
            children: [
              Stack(
                children: [
                  _buildAvatar(),
                  if (widget.isStudying)
                    _buildStatusDot(const Color(0xFFEC4899))
                  else if (widget.isOnline)
                    _buildStatusDot(const Color(0xFF10B981)),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                widget.name,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              if (widget.isStudying && widget.currentSubject != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF5EADAF).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.bookOpen,
                        size: 12,
                        color: Color(0xFF0F766E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Studying ${widget.currentSubject}${_formatStudyTime(widget.studyTimeMinutes)}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F766E),
                        ),
                      ),
                    ],
                  ),
                ),
              if (widget.bio != null && widget.bio!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  widget.bio!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFF6B7280),
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildProfileStat('35', 'Friends'),
                  Container(
                    width: 1,
                    height: 32,
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    color: const Color(0xFFD1D5DB),
                  ),
                  _buildProfileStat('${widget.mutualFriends}', 'Mutual'),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: _isFriend
                          ? LucideIcons.userCheck
                          : LucideIcons.userPlus,
                      label: _isFriend ? 'Friends' : 'Add Friend',
                      onTap: () => setState(() => _isFriend = !_isFriend),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionButton(
                      icon: LucideIcons.hand,
                      label: 'Nudge',
                      isSecondary: true,
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final provider = resolveAvatarImage(widget.avatarUrl);
    final decoration = BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 4),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      gradient: provider == null
          ? const LinearGradient(
              colors: [Color(0xFF2DD4BF), Color(0xFF06B6D4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
    );
    return Container(
      width: 96,
      height: 96,
      decoration: decoration,
      child: ClipOval(
        child: provider != null
            ? Image(image: provider, fit: BoxFit.cover)
            : Center(
                child: Text(
                  _initialsFor(widget.name),
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStatusDot(Color color) {
    return Positioned(
      bottom: 4,
      right: 4,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isSecondary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isSecondary ? Colors.white : const Color(0xFF0F766E),
          border: Border.all(
            color: isSecondary
                ? const Color(0xFF0F766E).withOpacity(0.3)
                : Colors.transparent,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSecondary ? const Color(0xFF0F766E) : Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSecondary ? const Color(0xFF0F766E) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudyProgress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Study Progress'),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.4)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          title: 'Total Hours',
                          value: '${widget.totalStudyHours}h',
                          subtitle: 'Lifetime tracking',
                          icon: LucideIcons.flag,
                          color: const Color(0xFF0F766E),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'This Week',
                          value: '${widget.weeklyHours}h',
                          subtitle: 'Weekly focus',
                          icon: LucideIcons.activity,
                          color: const Color(0xFF6366F1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'Streak',
                          value: '${widget.currentStreak}d',
                          subtitle: 'On a roll!',
                          icon: LucideIcons.flame,
                          color: const Color(0xFFF97316),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.sparkles,
                        size: 16,
                        color: Color(0xFF0F766E),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Keeping a ${widget.currentStreak}-day streak. Amazing consistency!',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF0F766E),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        color: color.withOpacity(0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: color.withOpacity(0.5)),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color.darken(0.1),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF111827),
            ),
          ),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Recent Posts'),
        const SizedBox(height: 12),
        if (_posts.isEmpty)
          _buildEmptyState('No activity yet. Check back soon!')
        else
          ..._posts.map(
            (post) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildPostCard(post),
            ),
          ),
      ],
    );
  }

  Widget _buildTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Completed Tasks'),
        const SizedBox(height: 12),
        if (widget.completedTasks.isEmpty)
          _buildEmptyState('No completed tasks yet.')
        else
          ...widget.completedTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildCompletedTaskCard(task),
            ),
          ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF111827),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        color: Colors.white,
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.inbox, size: 20, color: Color(0xFF9CA3AF)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(OtherUserPost post) {
    final subjects = post.subjects ?? const <SubjectHours>[];
    final isExpanded = _expandedPostIds.contains(post.id);
    final visibleSubjects = isExpanded
        ? subjects
        : subjects.take(2).toList(growable: false);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF0FDF4),
                      border: Border.all(color: const Color(0xFF86EFAC)),
                    ),
                    child: const Icon(
                      LucideIcons.target,
                      size: 18,
                      color: Color(0xFF059669),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.type == 'quote' ? 'Quote' : 'Study Post',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        Text(
                          post.timestamp,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (post.isShared)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: const Color(0xFFEEF2FF),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.repeat,
                            size: 14,
                            color: Color(0xFF6366F1),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Shared',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF6366F1),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                post.goal,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                  height: 1.5,
                ),
              ),
              if (post.sharedComment != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFF5F3FF),
                  ),
                  child: Text(
                    post.sharedComment!,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF4C1D95),
                    ),
                  ),
                ),
              ],
              if (post.isShared && post.originalPost != null) ...[
                const SizedBox(height: 12),
                _buildOriginalPostPreview(post.originalPost!),
              ],
              if (post.subject != null) ...[
                const SizedBox(height: 14),
                _buildSubjectBadge(post.subject!, post.hours ?? 0),
              ],
              if (subjects.isNotEmpty) ...[
                const SizedBox(height: 14),
                Column(
                  children: [
                    for (final subject in visibleSubjects) ...[
                      _buildSubjectBadge(subject.subject, subject.hours),
                      const SizedBox(height: 10),
                    ],
                    if (subjects.length > 2)
                      GestureDetector(
                        onTap: () => _toggleExpand(post.id),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: const Color(0xFFE0F2F1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isExpanded
                                    ? 'Show less'
                                    : 'See more (${subjects.length - 2} more)',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F766E),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                isExpanded
                                    ? LucideIcons.chevronUp
                                    : LucideIcons.chevronDown,
                                size: 16,
                                color: const Color(0xFF0F766E),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (post.progress != null) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF374151),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _progressBorderColor(post.progress!),
                        ),
                      ),
                      child: Text(
                        '${post.progress}%',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _progressColor(post.progress!),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(color: const Color(0xFFE5E7EB)),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: post.progress!.clamp(0, 100) / 100,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _progressGradient(post.progress!),
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildActionIcon(
                    icon: LucideIcons.messageSquare,
                    count: post.comments,
                    color: const Color(0xFF6B7280),
                    onTap: () {},
                  ),
                  const SizedBox(width: 16),
                  _buildActionIcon(
                    icon: LucideIcons.heart,
                    count: post.likes,
                    color: post.isLiked
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF6B7280),
                    filled: post.isLiked,
                    onTap: () => _toggleLike(post.id),
                  ),
                  const SizedBox(width: 16),
                  _buildActionIcon(
                    icon: LucideIcons.star,
                    color: post.isStarred
                        ? const Color(0xFFFACC15)
                        : const Color(0xFF6B7280),
                    filled: post.isStarred,
                    onTap: () => _toggleStar(post.id),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOriginalPostPreview(OriginalPost original) {
    final provider = resolveAvatarImage(original.userAvatar);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundImage: provider,
                backgroundColor: const Color(0xFF0F766E),
                child: provider == null
                    ? Text(
                        _initialsFor(original.userName),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Text(
                original.userName,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            original.goal,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectBadge(String subject, double hours) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        color: const Color(0xFFF9FAFB),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.bookOpen, size: 16, color: Color(0xFF0F766E)),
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
          const SizedBox(width: 8),
          Row(
            children: [
              const Icon(LucideIcons.clock, size: 14, color: Color(0xFF6B7280)),
              const SizedBox(width: 4),
              Text(
                _formatHours(hours),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon({
    required IconData icon,
    int? count,
    required Color color,
    bool filled = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? color.withOpacity(0.2) : Colors.transparent,
              border: Border.all(color: color.withOpacity(0.4)),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          if (count != null) ...[
            const SizedBox(width: 6),
            Text(
              '$count',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletedTaskCard(CompletedTask task) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFCCF5F3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.check,
                  size: 20,
                  color: Color(0xFF0F766E),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: const Color(0xFFE0F2F1),
                          ),
                          child: Text(
                            task.subject,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F766E),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '• ${task.completedAt}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initialsFor(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '?';
    if (trimmed.length == 1) return trimmed.toUpperCase();
    final parts = trimmed.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String _formatHours(double hours) {
    if (hours == hours.truncateToDouble()) {
      return '${hours.toInt()}h';
    }
    return '${hours.toStringAsFixed(1)}h';
  }

  String _formatStudyTime(int? minutes) {
    if (minutes == null || minutes <= 0) return '';
    return ' • ${minutes}min';
  }
}

extension on Color {
  Color darken(double amount) {
    assert(amount >= 0 && amount <= 1);
    final f = 1 - amount;
    return Color.fromARGB(
      alpha,
      (red * f).round(),
      (green * f).round(),
      (blue * f).round(),
    );
  }
}
