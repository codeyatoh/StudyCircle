import 'package:flutter/material.dart';

enum TimerCategory { homework, reading, revision, practice }

class StudyTimer {
  StudyTimer({
    required this.id,
    required this.subject,
    required this.color,
    required this.totalTime,
    required this.isRunning,
    required this.order,
    this.category = TimerCategory.reading,
    this.description,
    this.schedule,
    this.isHost = false,
    this.assignedFriends = const [],
  });

  final String id;
  final String subject;
  final Color color;
  final int totalTime;
  final bool isRunning;
  final int order;
  final TimerCategory category;
  final String? description;
  final TimerSchedule? schedule;
  final bool isHost;
  final List<String> assignedFriends;

  StudyTimer copyWith({
    String? subject,
    Color? color,
    int? totalTime,
    bool? isRunning,
    int? order,
    TimerCategory? category,
    String? description,
    TimerSchedule? schedule,
    bool? isHost,
    List<String>? assignedFriends,
  }) {
    return StudyTimer(
      id: id,
      subject: subject ?? this.subject,
      color: color ?? this.color,
      totalTime: totalTime ?? this.totalTime,
      isRunning: isRunning ?? this.isRunning,
      order: order ?? this.order,
      category: category ?? this.category,
      description: description ?? this.description,
      schedule: schedule ?? this.schedule,
      isHost: isHost ?? this.isHost,
      assignedFriends: assignedFriends ?? this.assignedFriends,
    );
  }
}

class TimerSchedule {
  const TimerSchedule({required this.days, required this.time});

  final List<String> days;
  final String time;
}

class TimersController extends ChangeNotifier {
  TimersController() {
    _timers = _mockTimers();
  }

  List<StudyTimer> _timers = [];

  List<StudyTimer> get timers =>
      _timers..sort((a, b) => a.order.compareTo(b.order));

  void addTimer({
    required String subject,
    required Color color,
    TimerCategory category = TimerCategory.reading,
    String? description,
    TimerSchedule? schedule,
    bool isHost = false,
    List<String> assignedFriends = const [],
  }) {
    final timer = StudyTimer(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: subject,
      color: color,
      totalTime: 0,
      isRunning: false,
      order: _timers.length,
      category: category,
      description: description,
      schedule: schedule,
      isHost: isHost,
      assignedFriends: assignedFriends,
    );
    _timers = [..._timers, timer];
    notifyListeners();
  }

  void updateTimer(String id, StudyTimer Function(StudyTimer) updater) {
    _timers = _timers
        .map((timer) => timer.id == id ? updater(timer) : timer)
        .toList();
    notifyListeners();
  }

  void deleteTimer(String id) {
    _timers = _timers.where((timer) => timer.id != id).toList();
    notifyListeners();
  }

  void reorderTimers(List<StudyTimer> ordered) {
    for (var i = 0; i < ordered.length; i++) {
      ordered[i] = ordered[i].copyWith(order: i);
    }
    _timers = List.from(ordered);
    notifyListeners();
  }

  void startTimer(String id) {
    _timers = _timers
        .map(
          (timer) => timer.id == id
              ? timer.copyWith(isRunning: true)
              : timer.copyWith(isRunning: false),
        )
        .toList();
    notifyListeners();
  }

  void stopTimer(String id, {int elapsedSeconds = 0}) {
    _timers = _timers
        .map(
          (timer) => timer.id == id
              ? timer.copyWith(
                  isRunning: false,
                  totalTime: timer.totalTime + elapsedSeconds,
                )
              : timer,
        )
        .toList();
    notifyListeners();
  }

  StudyTimer? getActiveTimer() {
    for (final timer in _timers) {
      if (timer.isRunning) return timer;
    }
    return null;
  }

  List<StudyTimer> _mockTimers() {
    return [
      StudyTimer(
        id: '1',
        subject: 'Biology',
        color: const Color(0xFF3B82F6),
        totalTime: 7200,
        isRunning: false,
        order: 0,
        category: TimerCategory.reading,
        schedule: const TimerSchedule(days: ['Mon', 'Thu'], time: '7:00 PM'),
      ),
      StudyTimer(
        id: '2',
        subject: 'Mathematics',
        color: const Color(0xFF06B6D4),
        totalTime: 5400,
        isRunning: false,
        order: 1,
        category: TimerCategory.homework,
        schedule: const TimerSchedule(days: ['Tue', 'Fri'], time: '5:30 PM'),
      ),
      StudyTimer(
        id: '3',
        subject: 'History',
        color: const Color(0xFF8B5CF6),
        totalTime: 3600,
        isRunning: false,
        order: 2,
        category: TimerCategory.revision,
        schedule: const TimerSchedule(days: ['Wed'], time: '6:00 PM'),
      ),
      StudyTimer(
        id: '4',
        subject: 'Physics',
        color: const Color(0xFF10B981),
        totalTime: 4800,
        isRunning: false,
        order: 3,
        category: TimerCategory.practice,
        schedule: const TimerSchedule(
          days: ['Mon', 'Wed', 'Fri'],
          time: '8:00 PM',
        ),
        isHost: true,
      ),
    ];
  }
}

class TimersProvider extends InheritedNotifier<TimersController> {
  const TimersProvider({
    super.key,
    required TimersController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static TimersController of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<TimersProvider>();
    assert(provider != null, 'TimersProvider not found');
    return provider!.notifier!;
  }

  @override
  bool updateShouldNotify(covariant InheritedNotifier<TimersController> old) {
    return notifier != old.notifier;
  }
}
