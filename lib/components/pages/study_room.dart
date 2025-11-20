import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../common/glass_card.dart';
import '../layout/app_layout.dart';
import '../ui/modal.dart';

class StudyFriend {
  const StudyFriend({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isOnline = false,
    this.currentSubject,
  });

  final String id;
  final String name;
  final String? avatarUrl;
  final bool isOnline;
  final String? currentSubject;
}

class StudyTimerModel {
  const StudyTimerModel({
    required this.id,
    required this.subject,
    required this.color,
    required this.category,
    required this.scheduleDays,
    required this.scheduleTime,
    this.description,
    this.totalMinutes = 0,
    this.isHost = false,
    this.assignedFriends = const [],
  });

  final String id;
  final String subject;
  final Color color;
  final String category;
  final List<String> scheduleDays;
  final String scheduleTime;
  final String? description;
  final int totalMinutes;
  final bool isHost;
  final List<StudyFriend> assignedFriends;

  StudyTimerModel copyWith({
    String? subject,
    Color? color,
    String? category,
    List<String>? scheduleDays,
    String? scheduleTime,
    String? description,
    int? totalMinutes,
    bool? isHost,
    List<StudyFriend>? assignedFriends,
  }) {
    return StudyTimerModel(
      id: id,
      subject: subject ?? this.subject,
      color: color ?? this.color,
      category: category ?? this.category,
      scheduleDays: scheduleDays ?? this.scheduleDays,
      scheduleTime: scheduleTime ?? this.scheduleTime,
      description: description ?? this.description,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      isHost: isHost ?? this.isHost,
      assignedFriends: assignedFriends ?? this.assignedFriends,
    );
  }
}

class StudyRoomPage extends StatefulWidget {
  const StudyRoomPage({
    super.key,
    required this.timers,
    required this.friends,
    this.onOpenTimer,
  });

  final List<StudyTimerModel> timers;
  final List<StudyFriend> friends;
  final ValueChanged<StudyTimerModel>? onOpenTimer;

  @override
  State<StudyRoomPage> createState() => _StudyRoomPageState();
}

class _StudyRoomPageState extends State<StudyRoomPage> {
  late List<StudyTimerModel> _timers;
  bool _showCreate = false;
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _durationController = TextEditingController(
    text: '60',
  );
  Color _selectedColor = const Color(0xFF5EADAF);
  String _selectedCategory = 'Reading';
  final Set<String> _selectedDays = {'M', 'W'};

  @override
  void initState() {
    super.initState();
    _timers = _initialTimers();
  }

  @override
  void didUpdateWidget(covariant StudyRoomPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.timers, widget.timers) &&
        widget.timers.isNotEmpty) {
      setState(() => _timers = List<StudyTimerModel>.from(widget.timers));
    }
  }

  List<StudyTimerModel> _initialTimers() {
    if (widget.timers.isNotEmpty) {
      return List<StudyTimerModel>.from(widget.timers);
    }
    return [
      StudyTimerModel(
        id: 'bio',
        subject: 'Biology',
        color: const Color(0xFF3B82F6),
        category: 'Reading',
        scheduleDays: const ['Mon', 'Thu'],
        scheduleTime: '7:00 PM',
        description: 'Cell division sprint with Sarah & team',
        totalMinutes: 120,
        assignedFriends: widget.friends.take(3).toList(),
      ),
      StudyTimerModel(
        id: 'math',
        subject: 'Mathematics',
        color: const Color(0xFF06B6D4),
        category: 'Homework',
        scheduleDays: const ['Tue', 'Fri'],
        scheduleTime: '5:30 PM',
        description: 'Algebra problem set grind',
        totalMinutes: 90,
        assignedFriends: widget.friends.skip(1).take(3).toList(),
      ),
      StudyTimerModel(
        id: 'history',
        subject: 'History',
        color: const Color(0xFF8B5CF6),
        category: 'Revision',
        scheduleDays: const ['Wed'],
        scheduleTime: '6:00 PM',
        totalMinutes: 60,
        assignedFriends: widget.friends.take(2).toList(),
      ),
      StudyTimerModel(
        id: 'physics',
        subject: 'Physics',
        color: const Color(0xFFFACC15),
        category: 'Practice',
        scheduleDays: const ['Mon', 'Wed', 'Fri'],
        scheduleTime: '8:00 PM',
        description: 'Dynamics live session',
        totalMinutes: 80,
        isHost: true,
        assignedFriends: widget.friends.take(3).toList(),
      ),
    ];
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _openCreate() {
    setState(() {
      _showCreate = true;
      _subjectController.clear();
      _descriptionController.clear();
      _durationController.text = '60';
      _selectedColor = const Color(0xFF5EADAF);
      _selectedCategory = 'Reading';
      _selectedDays
        ..clear()
        ..addAll(['M', 'W']);
    });
  }

  void _createTimer() {
    final subject = _subjectController.text.trim();
    if (subject.isEmpty || _selectedDays.isEmpty) return;
    final minutes = int.tryParse(_durationController.text) ?? 60;
    final timer = StudyTimerModel(
      id: UniqueKey().toString(),
      subject: subject,
      color: _selectedColor,
      category: _selectedCategory,
      scheduleDays: _selectedDays.toList(),
      scheduleTime: '7:00 PM',
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      totalMinutes: minutes,
      isHost: true,
    );
    setState(() {
      _timers = [timer, ..._timers];
      _showCreate = false;
    });
  }

  void _deleteTimer(StudyTimerModel timer) {
    setState(() {
      _timers = _timers.where((t) => t.id != timer.id).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      showHeader: false,
      currentRoute: '/studyroom',
      overlays: [
        if (_showCreate)
          Modal(
            isOpen: _showCreate,
            onClose: () => setState(() => _showCreate = false),
            title: 'Create Study Room',
            size: ModalSize.lg,
            child: _CreateTimerForm(
              subjectController: _subjectController,
              descriptionController: _descriptionController,
              durationController: _durationController,
              selectedColor: _selectedColor,
              selectedCategory: _selectedCategory,
              selectedDays: _selectedDays,
              onColorChanged: (color) => setState(() => _selectedColor = color),
              onCategoryChanged: (category) =>
                  setState(() => _selectedCategory = category),
              onToggleDay: (day) => setState(() {
                if (_selectedDays.contains(day)) {
                  _selectedDays.remove(day);
                } else {
                  _selectedDays.add(day);
                }
              }),
              onSubmit: _createTimer,
            ),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Study Room',
                style: GoogleFonts.pacifico(
                  fontSize: 36,
                  color: const Color(0xFF1F2937),
                ),
              ),
              OutlinedActionButton(
                icon: LucideIcons.plus,
                compact: true,
                onPressed: _openCreate,
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_timers.isEmpty)
            _EmptyState(
              onCreate: _openCreate,
              message: 'Create your first study room to start tracking time.',
            )
          else
            Column(
              children: [
                for (int i = 0; i < _timers.length; i++) ...[
                  if (i > 0) const SizedBox(height: 14),
                  _TimerCard(
                    timer: _timers[i],
                    onOpen: widget.onOpenTimer,
                    onDelete: _deleteTimer,
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.friends});

  final List<StudyFriend> friends;

  @override
  Widget build(BuildContext context) {
    if (friends.isEmpty) {
      return Text(
        'No members yet',
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: const Color(0xFF9CA3AF),
        ),
      );
    }
    final display = friends.take(3).toList();
    final remaining = friends.length - display.length;
    final stackWidth = max<double>(36, (display.length - 1) * 24 + 36);

    return Row(
      children: [
        SizedBox(
          width: stackWidth,
          height: 36,
          child: Stack(
            children: display
                .asMap()
                .entries
                .map(
                  (entry) => Positioned(
                    left: entry.key * 24,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundImage: entry.value.avatarUrl != null
                            ? NetworkImage(entry.value.avatarUrl!)
                            : null,
                        child: entry.value.avatarUrl == null
                            ? Text(
                                entry.value.name.substring(0, 2).toUpperCase(),
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(width: 12),
        if (remaining > 0)
          Text(
            '+$remaining more',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B7280),
            ),
          ),
      ],
    );
  }
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({required this.timer, required this.onDelete, this.onOpen});

  final StudyTimerModel timer;
  final ValueChanged<StudyTimerModel>? onOpen;
  final void Function(StudyTimerModel) onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Show future scope message
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                const Icon(
                  LucideIcons.clock,
                  color: Color(0xFF5EADAF),
                ),
                const SizedBox(width: 12),
                Text(
                  'Coming Soon',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            content: Text(
              'This feature is for future scope only. Stay tuned for updates!',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF6B7280),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'OK',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF5EADAF),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: GlassCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: timer.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    timer.subject,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (timer.isHost)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: const Color(0xFFFDE68A),
                    ),
                    child: Text(
                      'Host',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () => onDelete(timer),
                  icon: const Icon(LucideIcons.trash, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              timer.category,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF6B7280),
              ),
            ),
            if (timer.description != null) ...[
              const SizedBox(height: 6),
              Text(
                timer.description!,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF4B5563),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  LucideIcons.calendar,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Text(
                  '${timer.scheduleDays.join(', ')} • ${timer.scheduleTime}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _AvatarStack(friends: timer.assignedFriends),
          ],
        ),
      ),
    );
  }
}

class _CreateTimerForm extends StatelessWidget {
  const _CreateTimerForm({
    required this.subjectController,
    required this.descriptionController,
    required this.durationController,
    required this.selectedColor,
    required this.selectedCategory,
    required this.selectedDays,
    required this.onColorChanged,
    required this.onCategoryChanged,
    required this.onToggleDay,
    required this.onSubmit,
  });

  final TextEditingController subjectController;
  final TextEditingController descriptionController;
  final TextEditingController durationController;
  final Color selectedColor;
  final String selectedCategory;
  final Set<String> selectedDays;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onToggleDay;
  final VoidCallback onSubmit;

  static const _colors = [
    Color(0xFF5EADAF),
    Color(0xFF6366F1),
    Color(0xFFF97316),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
  ];

  static const _categories = ['Reading', 'Homework', 'Revision', 'Practice'];
  static const _days = ['M', 'T', 'W', 'Th', 'F', 'Sa', 'Su'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: subjectController,
          decoration: InputDecoration(
            labelText: 'Subject',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: descriptionController,
          decoration: InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Category',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _categories
              .map(
                (category) => ChoiceChip(
                  label: Text(category),
                  selected: selectedCategory == category,
                  onSelected: (_) => onCategoryChanged(category),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        Text(
          'Schedule Days',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _days
              .map(
                (day) => ChoiceChip(
                  label: Text(day),
                  selected: selectedDays.contains(day),
                  onSelected: (_) => onToggleDay(day),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: durationController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Duration (minutes)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Room Color',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: _colors
              .map(
                (color) => GestureDetector(
                  onTap: () => onColorChanged(color),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(
                        color: selectedColor == color
                            ? const Color(0xFF111827)
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: GlassButton(
            onPressed: onSubmit,
            child: Center(
              child: Text(
                'Create Room',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate, required this.message});

  final VoidCallback onCreate;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            LucideIcons.graduationCap,
            size: 40,
            color: Color(0xFF9CA3AF),
          ),
          const SizedBox(height: 12),
          Text(
            'No study rooms yet',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 16),
          GlassButton(
            onPressed: onCreate,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.plus, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Create Room',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
