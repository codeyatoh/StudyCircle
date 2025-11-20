import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../common/glass_card.dart';
import '../layout/app_layout.dart';
import '../ui/modal.dart';
import '../utils/avatar_helpers.dart';

enum TaskPriority { low, medium, high }

enum TaskStatus { pending, completed }

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    this.subject,
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
  });

  final String id;
  final String title;
  final String? subject;
  final DateTime? dueDate;
  final TaskPriority priority;
  final TaskStatus status;

  TaskModel copyWith({
    String? id,
    String? title,
    String? subject,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
    );
  }
}

enum PostType { post, challenge, shared, quoteShared }

class SubjectHoursModel {
  const SubjectHoursModel({required this.subject, required this.hours});

  final String subject;
  final double hours;
}

class PostModel {
  const PostModel({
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
    this.sharedComment,
    this.originalPost,
  });

  final String id;
  final PostType type;
  final String goal;
  final String timestamp;
  final int likes;
  final int comments;
  final String? subject;
  final double? hours;
  final List<SubjectHoursModel>? subjects;
  final int? progress;
  final String? dateRange;
  final bool isLiked;
  final bool isStarred;
  final bool isShared;
  final String? sharedComment;
  final PostModel? originalPost;

  PostModel copyWith({bool? isLiked, bool? isStarred, int? likes}) {
    return PostModel(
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
      sharedComment: sharedComment,
      originalPost: originalPost,
    );
  }
}

enum TaskFilter { all, today, week, completed }

class MyPage extends StatefulWidget {
  const MyPage({
    super.key,
    required this.displayName,
    required this.friendCount,
    required this.onlineFriends,
    required this.tasks,
    required this.myPosts,
    required this.sharedPosts,
    this.currentChallenge,
    this.avatarUrl,
    this.bio,
    this.currentStreak = 0,
    this.totalStudyMinutes = 0,
  });

  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final int friendCount;
  final int onlineFriends;
  final int currentStreak;
  final int totalStudyMinutes;
  final List<TaskModel> tasks;
  final List<PostModel> myPosts;
  final List<PostModel> sharedPosts;
  final PostModel? currentChallenge;

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  late List<TaskModel> _tasks;
  late List<PostModel> _myPosts;
  late List<PostModel> _sharedPosts;
  PostModel? _currentChallenge;
  TaskFilter _filter = TaskFilter.all;
  bool _showAddTask = false;
  TaskPriority _newTaskPriority = TaskPriority.medium;
  DateTime? _newTaskDueDate;
  final TextEditingController _taskTitleController = TextEditingController();

  final Set<String> _expandedPosts = <String>{};

  @override
  void initState() {
    super.initState();
    _tasks = List<TaskModel>.from(widget.tasks);
    _myPosts = List<PostModel>.from(widget.myPosts);
    _sharedPosts = List<PostModel>.from(widget.sharedPosts);
    _currentChallenge = widget.currentChallenge;
  }

  @override
  void dispose() {
    _taskTitleController.dispose();
    super.dispose();
  }

  List<TaskModel> get _filteredTasks {
    switch (_filter) {
      case TaskFilter.all:
        return _tasks.where((t) => t.status != TaskStatus.completed).toList();
      case TaskFilter.completed:
        return _tasks.where((t) => t.status == TaskStatus.completed).toList();
      case TaskFilter.today:
        final today = DateTime.now();
        return _tasks.where((task) {
          if (task.dueDate == null) return false;
          final due = task.dueDate!;
          return due.year == today.year &&
              due.month == today.month &&
              due.day == today.day;
        }).toList();
      case TaskFilter.week:
        final now = DateTime.now();
        final weekAhead = now.add(const Duration(days: 7));
        return _tasks.where((task) {
          if (task.dueDate == null) return false;
          final due = task.dueDate!;
          return due.isAfter(now.subtract(const Duration(days: 1))) &&
              due.isBefore(weekAhead);
        }).toList();
    }
  }

  void _toggleTask(TaskModel task) {
    setState(() {
      _tasks = _tasks
          .map(
            (t) => t.id == task.id
                ? t.copyWith(
                    status: t.status == TaskStatus.completed
                        ? TaskStatus.pending
                        : TaskStatus.completed,
                  )
                : t,
          )
          .toList();
    });
  }

  void _deleteTask(TaskModel task) {
    setState(() {
      _tasks = _tasks.where((t) => t.id != task.id).toList();
    });
  }

  void _toggleLike(PostModel post) {
    setState(() {
      final update = (List<PostModel> source) => source
          .map(
            (p) => p.id == post.id
                ? p.copyWith(
                    isLiked: !p.isLiked,
                    likes: p.isLiked ? p.likes - 1 : p.likes + 1,
                  )
                : p,
          )
          .toList();
      _myPosts = update(_myPosts);
      _sharedPosts = update(_sharedPosts);
      if (_currentChallenge?.id == post.id) {
        _currentChallenge = _currentChallenge?.copyWith(
          isLiked: !_currentChallenge!.isLiked,
          likes: _currentChallenge!.isLiked
              ? _currentChallenge!.likes - 1
              : _currentChallenge!.likes + 1,
        );
      }
    });
  }

  void _toggleStar(PostModel post) {
    setState(() {
      final update = (List<PostModel> source) => source
          .map((p) => p.id == post.id ? p.copyWith(isStarred: !p.isStarred) : p)
          .toList();
      _myPosts = update(_myPosts);
      _sharedPosts = update(_sharedPosts);
      if (_currentChallenge?.id == post.id) {
        _currentChallenge = _currentChallenge?.copyWith(
          isStarred: !_currentChallenge!.isStarred,
        );
      }
    });
  }

  void _toggleExpand(String id) {
    setState(() {
      if (_expandedPosts.contains(id)) {
        _expandedPosts.remove(id);
      } else {
        _expandedPosts.add(id);
      }
    });
  }

  void _addTask() {
    final title = _taskTitleController.text.trim();
    if (title.isEmpty) return;
    final newTask = TaskModel(
      id: UniqueKey().toString(),
      title: title,
      dueDate: _newTaskDueDate,
      priority: _newTaskPriority,
    );
    setState(() {
      _tasks = [..._tasks, newTask];
      _taskTitleController.clear();
      _newTaskDueDate = null;
      _newTaskPriority = TaskPriority.medium;
      _showAddTask = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalHours = widget.totalStudyMinutes ~/ 60;
    final totalMinutes = widget.totalStudyMinutes % 60;
    final completedCount = _tasks
        .where((t) => t.status == TaskStatus.completed)
        .length;

    return AppLayout(
      showHeader: false,
      currentRoute: '/mypage',
      overlays: [
        if (_showAddTask)
          Modal(
            isOpen: _showAddTask,
            onClose: () => setState(() => _showAddTask = false),
            title: 'Add Task',
            size: ModalSize.md,
            child: _AddTaskForm(
              controller: _taskTitleController,
              selectedPriority: _newTaskPriority,
              onPriorityChanged: (priority) =>
                  setState(() => _newTaskPriority = priority),
              dueDate: _newTaskDueDate,
              onDateChanged: (date) => setState(() => _newTaskDueDate = date),
              onSubmit: _addTask,
            ),
          ),
      ],
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(),
            const SizedBox(height: 20),
            _ProfileCard(
              name: widget.displayName,
              avatarUrl: widget.avatarUrl,
              bio: widget.bio,
              friendCount: widget.friendCount,
              onlineFriends: widget.onlineFriends,
            ),
            const SizedBox(height: 16),
            _TodaySummary(
              totalHours: totalHours,
              totalMinutes: totalMinutes,
              completedTasks: completedCount,
            ),
            const SizedBox(height: 20),
            _TodoSection(
              tasks: _filteredTasks,
              filter: _filter,
              onFilterChanged: (filter) => setState(() {
                _filter = filter;
              }),
              onToggleTask: _toggleTask,
              onDeleteTask: _deleteTask,
              onAddTask: () => setState(() => _showAddTask = true),
            ),
            if (_currentChallenge != null) ...[
              const SizedBox(height: 20),
              _ChallengeCard(
                post: _currentChallenge!,
                expanded: _expandedPosts.contains(_currentChallenge!.id),
                onToggleExpand: () => _toggleExpand(_currentChallenge!.id),
                onToggleLike: () => _toggleLike(_currentChallenge!),
                onToggleStar: () => _toggleStar(_currentChallenge!),
              ),
            ],
            const SizedBox(height: 20),
            _PostsSection(
              title: 'My Posts',
              posts: _myPosts,
              expandedIds: _expandedPosts,
              onToggleExpand: _toggleExpand,
              onToggleLike: _toggleLike,
              onToggleStar: _toggleStar,
            ),
            const SizedBox(height: 20),
            _PostsSection(
              title: 'Shared Posts',
              posts: _sharedPosts,
              expandedIds: _expandedPosts,
              onToggleExpand: _toggleExpand,
              onToggleLike: _toggleLike,
              onToggleStar: _toggleStar,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Profile',
          style: GoogleFonts.pacifico(
            fontSize: 40,
            color: const Color(0xFF1F2937),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: const Color(0x335EADAF),
            border: Border.all(color: const Color(0x4DFFFFFF)),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.flame, color: Colors.orange.shade400, size: 16),
              const SizedBox(width: 6),
              Text(
                'Streak',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.friendCount,
    required this.onlineFriends,
    this.avatarUrl,
    this.bio,
  });

  final String name;
  final String? avatarUrl;
  final String? bio;
  final int friendCount;
  final int onlineFriends;

  @override
  Widget build(BuildContext context) {
    final avatarImage = resolveAvatarImage(avatarUrl);
    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (avatarImage != null)
            CircleAvatar(radius: 40, backgroundImage: avatarImage)
          else
            CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF14B8A6),
              child: Text(
                name.substring(0, 2).toUpperCase(),
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
          ),
          if (bio != null) ...[
            const SizedBox(height: 8),
            Text(
              bio!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StatPill(label: 'Friends', value: friendCount.toString()),
              const SizedBox(width: 16),
              _StatPill(label: 'Online', value: onlineFriends.toString()),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0x66FFFFFF),
        border: Border.all(color: const Color(0x4DFFFFFF)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.totalHours,
    required this.totalMinutes,
    required this.completedTasks,
  });

  final int totalHours;
  final int totalMinutes;
  final int completedTasks;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool stackVertically = constraints.maxWidth < 360;
        final children = [
          _SummaryItem(
            label: 'Total Study Time',
            value: '${totalHours}h ${totalMinutes}m',
            icon: LucideIcons.clock,
          ),
          _SummaryItem(
            label: 'Tasks Completed',
            value: '$completedTasks',
            icon: LucideIcons.check,
          ),
        ];
        return GlassCard(
          padding: const EdgeInsets.all(20),
          child: stackVertically
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    children.first,
                    const SizedBox(height: 16),
                    children.last,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: children.first),
                    const SizedBox(width: 16),
                    Expanded(child: children.last),
                  ],
                ),
        );
      },
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: Color(0x40FFFFFF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF0F766E)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF6B7280),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodoSection extends StatelessWidget {
  const _TodoSection({
    required this.tasks,
    required this.filter,
    required this.onFilterChanged,
    required this.onToggleTask,
    required this.onDeleteTask,
    required this.onAddTask,
  });

  final List<TaskModel> tasks;
  final TaskFilter filter;
  final ValueChanged<TaskFilter> onFilterChanged;
  final ValueChanged<TaskModel> onToggleTask;
  final ValueChanged<TaskModel> onDeleteTask;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'To-Do List',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            OutlinedActionButton(
              icon: LucideIcons.plus,
              compact: true,
              onPressed: onAddTask,
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: TaskFilter.values.map((item) {
              final isActive = item == filter;
              final labels = {
                TaskFilter.all: 'All',
                TaskFilter.today: 'Today',
                TaskFilter.week: 'This Week',
                TaskFilter.completed: 'Completed',
              };
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    labels[item]!,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  selected: isActive,
                  onSelected: (_) => onFilterChanged(item),
                  selectedColor: const Color(0xFF5EADAF),
                  labelStyle: TextStyle(
                    color: isActive ? Colors.white : const Color(0xFF374151),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (tasks.isEmpty)
          GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  LucideIcons.check,
                  size: 28,
                  color: Color(0xFF9CA3AF),
                ),
                const SizedBox(height: 10),
                Text(
                  'No tasks found',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add your first task to get started',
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
            children: tasks
                .map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TaskCard(
                      task: task,
                      onToggle: () => onToggleTask(task),
                      onDelete: () => onDeleteTask(task),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.high:
        return const Color(0xFFEF4444);
      case TaskPriority.medium:
        return const Color(0xFFFACC15);
      case TaskPriority.low:
        return const Color(0xFF22C55E);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x4DFFFFFF)),
        color: const Color(0x66FFFFFF),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _priorityColor, width: 2),
                color: task.status == TaskStatus.completed
                    ? _priorityColor
                    : Colors.transparent,
              ),
              child: task.status == TaskStatus.completed
                  ? const Icon(LucideIcons.check, size: 14, color: Colors.white)
                  : null,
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
                    color: task.status == TaskStatus.completed
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF111827),
                    decoration: task.status == TaskStatus.completed
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (task.dueDate != null)
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.calendar,
                            size: 12,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatShortDate(task.dueDate!),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    if (task.subject != null) ...[
                      const SizedBox(width: 10),
                      Text(
                        task.subject!,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF0F766E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(LucideIcons.x, size: 18, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.post,
    required this.expanded,
    required this.onToggleExpand,
    required this.onToggleLike,
    required this.onToggleStar,
  });

  final PostModel post;
  final bool expanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Challenge',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _PostContent(
            post: post,
            expanded: expanded,
            onToggleExpand: onToggleExpand,
          ),
          const SizedBox(height: 12),
          _PostActions(
            post: post,
            onToggleLike: onToggleLike,
            onToggleStar: onToggleStar,
          ),
        ],
      ),
    );
  }
}

class _PostsSection extends StatelessWidget {
  const _PostsSection({
    required this.title,
    required this.posts,
    required this.expandedIds,
    required this.onToggleExpand,
    required this.onToggleLike,
    required this.onToggleStar,
  });

  final String title;
  final List<PostModel> posts;
  final Set<String> expandedIds;
  final ValueChanged<String> onToggleExpand;
  final ValueChanged<PostModel> onToggleLike;
  final ValueChanged<PostModel> onToggleStar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Column(
          children: posts
              .map(
                (post) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _PostContent(
                          post: post,
                          expanded: expandedIds.contains(post.id),
                          onToggleExpand: () => onToggleExpand(post.id),
                        ),
                        const SizedBox(height: 12),
                        _PostActions(
                          post: post,
                          onToggleLike: () => onToggleLike(post),
                          onToggleStar: () => onToggleStar(post),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _PostContent extends StatelessWidget {
  const _PostContent({
    required this.post,
    required this.expanded,
    required this.onToggleExpand,
  });

  final PostModel post;
  final bool expanded;
  final VoidCallback onToggleExpand;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.sharedComment != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Text(
              post.sharedComment!,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF374151),
              ),
            ),
          ),
        if (post.sharedComment == null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Text(
              post.goal,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF374151),
              ),
            ),
          ),
        if (post.subject != null || post.hours != null) ...[
          const SizedBox(height: 12),
          _SubjectHoursRow(subject: post.subject!, hours: post.hours ?? 0),
        ],
        if (post.subjects != null && post.subjects!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Column(
            children: post.subjects!
                .take(expanded ? post.subjects!.length : 2)
                .map(
                  (subject) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _SubjectHoursRow(
                      subject: subject.subject,
                      hours: subject.hours,
                    ),
                  ),
                )
                .toList(),
          ),
          if (post.subjects!.length > 2)
            TextButton.icon(
              onPressed: onToggleExpand,
              icon: Icon(
                LucideIcons.chevronDown,
                size: 16,
                color: const Color(0xFF0F766E),
              ),
              label: Text(
                expanded ? 'Show Less' : 'See More',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F766E),
                ),
              ),
            ),
        ],
        if (post.progress != null) ...[
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Progress',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: post.progress!.clamp(0, 100) / 100,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    post.progress! >= 70
                        ? const Color(0xFF22C55E)
                        : post.progress! >= 40
                        ? const Color(0xFFFACC15)
                        : const Color(0xFFEF4444),
                  ),
                  backgroundColor: const Color(0xFFE5E7EB),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SubjectHoursRow extends StatelessWidget {
  const _SubjectHoursRow({required this.subject, required this.hours});

  final String subject;
  final double hours;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.bookOpen,
                size: 16,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 8),
              Text(
                subject,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(LucideIcons.clock, size: 16, color: Color(0xFF6B7280)),
              const SizedBox(width: 4),
              Text(
                '${hours.toStringAsFixed(hours.truncateToDouble() == hours ? 0 : 1)}h',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PostActions extends StatelessWidget {
  const _PostActions({
    required this.post,
    required this.onToggleLike,
    required this.onToggleStar,
  });

  final PostModel post;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionButton(
          icon: LucideIcons.messageSquare,
          label: '${post.comments}',
          color: const Color(0xFF6B7280),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: onToggleLike,
          child: _ActionButton(
            icon: LucideIcons.heart,
            label: '${post.likes}',
            color: post.isLiked
                ? const Color(0xFFEF4444)
                : const Color(0xFF6B7280),
            filled: post.isLiked,
          ),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: onToggleStar,
          child: _ActionButton(
            icon: LucideIcons.star,
            label: '',
            color: post.isStarred
                ? const Color(0xFFFACC15)
                : const Color(0xFF6B7280),
            filled: post.isStarred,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color.withOpacity(0.15) : Colors.transparent,
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ],
    );
  }
}

class _AddTaskForm extends StatelessWidget {
  const _AddTaskForm({
    required this.controller,
    required this.selectedPriority,
    required this.onPriorityChanged,
    required this.dueDate,
    required this.onDateChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final TaskPriority selectedPriority;
  final ValueChanged<TaskPriority> onPriorityChanged;
  final DateTime? dueDate;
  final ValueChanged<DateTime?> onDateChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Task Title',
            labelStyle: GoogleFonts.poppins(fontSize: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Priority',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: TaskPriority.values.map((priority) {
            final isActive = selectedPriority == priority;
            final labels = {
              TaskPriority.low: 'Low',
              TaskPriority.medium: 'Medium',
              TaskPriority.high: 'High',
            };
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => onPriorityChanged(priority),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: isActive
                          ? const Color(0xFF5EADAF)
                          : const Color(0xFFF3F4F6),
                    ),
                    child: Center(
                      child: Text(
                        labels[priority]!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? Colors.white
                              : const Color(0xFF374151),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text(
          'Due Date',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDatePicker(
              context: context,
              initialDate: dueDate ?? now,
              firstDate: now.subtract(const Duration(days: 365)),
              lastDate: now.add(const Duration(days: 365)),
            );
            onDateChanged(picked);
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD1D5DB)),
            ),
            child: Text(
              dueDate == null ? 'Select date' : _formatLongDate(dueDate!),
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: dueDate == null
                    ? const Color(0xFF9CA3AF)
                    : const Color(0xFF111827),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: GlassButton(
            onPressed: onSubmit,
            child: Text(
              'Add Task',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C5F5F),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const List<String> _monthAbbr = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatShortDate(DateTime date) {
  return '${_monthAbbr[date.month - 1]} ${date.day}';
}

String _formatLongDate(DateTime date) {
  return '${_monthAbbr[date.month - 1]} ${date.day}, ${date.year}';
}
