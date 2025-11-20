import 'package:flutter/material.dart';

class NoteModel {
  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.groupId,
    required this.createdBy,
    required this.isArchived,
  });

  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String groupId;
  final String createdBy;
  final bool isArchived;

  NoteModel copyWith({
    String? title,
    String? content,
    DateTime? updatedAt,
    bool? isArchived,
    String? groupId,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      groupId: groupId ?? this.groupId,
      createdBy: createdBy,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}

class NotesController extends ChangeNotifier {
  NotesController() {
    _notes = _mockNotes();
  }

  List<NoteModel> _notes = [];

  List<NoteModel> get notes => _notes;

  void addNote({
    required String title,
    required String content,
    required String groupId,
    required String createdBy,
    bool isArchived = false,
  }) {
    final newNote = NoteModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      groupId: groupId,
      createdBy: createdBy,
      isArchived: isArchived,
    );
    _notes = [..._notes, newNote];
    notifyListeners();
  }

  void updateNote(
    String id, {
    String? title,
    String? content,
    String? groupId,
  }) {
    _notes = _notes
        .map(
          (note) => note.id == id
              ? note.copyWith(
                  title: title,
                  content: content,
                  groupId: groupId,
                  updatedAt: DateTime.now(),
                )
              : note,
        )
        .toList();
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes = _notes.where((note) => note.id != id).toList();
    notifyListeners();
  }

  void archiveNote(String id) {
    _notes = _notes
        .map((note) => note.id == id ? note.copyWith(isArchived: true) : note)
        .toList();
    notifyListeners();
  }

  void unarchiveNote(String id) {
    _notes = _notes
        .map((note) => note.id == id ? note.copyWith(isArchived: false) : note)
        .toList();
    notifyListeners();
  }

  List<NoteModel> getNotesByGroup(String groupId) =>
      _notes.where((note) => note.groupId == groupId).toList();

  List<NoteModel> _mockNotes() {
    return [
      NoteModel(
        id: '1',
        title: 'Biology Midterm Review',
        content:
            'Chapter 1-5 covers cellular biology, genetics, and evolution. Focus on the diagrams and case studies.',
        createdAt: DateTime(2023, 9, 15),
        updatedAt: DateTime(2023, 9, 15),
        groupId: '1',
        createdBy: 'Christine Joy Esuan',
        isArchived: false,
      ),
      NoteModel(
        id: '2',
        title: 'Chemistry Formulas',
        content:
            'Important formulas: PV=nRT, E=mc², F=ma. Review periodic table elements and their properties.',
        createdAt: DateTime(2023, 9, 10),
        updatedAt: DateTime(2023, 9, 12),
        groupId: '1',
        createdBy: 'Algeya Enriquez',
        isArchived: false,
      ),
      NoteModel(
        id: '3',
        title: 'History Timeline',
        content:
            'Key events: 1776 - American Revolution, 1789 - French Revolution, 1914-1918 - World War I, 1939-1945 - World War II.',
        createdAt: DateTime(2023, 9, 5),
        updatedAt: DateTime(2023, 9, 5),
        groupId: '2',
        createdBy: 'Rea Mae Millosa',
        isArchived: true,
      ),
    ];
  }
}

class NotesProvider extends InheritedNotifier<NotesController> {
  const NotesProvider({
    super.key,
    required NotesController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static NotesController of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<NotesProvider>();
    assert(provider != null, 'NotesProvider not found');
    return provider!.notifier!;
  }

  @override
  bool updateShouldNotify(covariant InheritedNotifier<NotesController> old) {
    return notifier != old.notifier;
  }
}
