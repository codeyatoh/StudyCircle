import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../common/glass_card.dart';
import '../layout/app_layout.dart';
import '../ui/modal.dart';

class StudyGroup {
  const StudyGroup({required this.id, required this.name});

  final String id;
  final String name;
}

class NoteModel {
  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.group,
    required this.createdBy,
    required this.updatedAt,
    this.isArchived = false,
  });

  final String id;
  final String title;
  final String content;
  final StudyGroup group;
  final String createdBy;
  final DateTime updatedAt;
  final bool isArchived;

  NoteModel copyWith({
    String? title,
    String? content,
    StudyGroup? group,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      group: group ?? this.group,
      createdBy: createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key, required this.notes, required this.groups});

  final List<NoteModel> notes;
  final List<StudyGroup> groups;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  late List<NoteModel> _notes;
  String _query = '';
  bool _showArchived = false;
  bool _showCreate = false;
  NoteModel? _selectedNote;
  bool _isEditing = false;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  StudyGroup? _selectedGroup;

  @override
  void initState() {
    super.initState();
    _notes = List<NoteModel>.from(widget.notes);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  List<NoteModel> get _filteredNotes {
    return _notes.where((note) {
      final matchesQuery =
          note.title.toLowerCase().contains(_query) ||
          note.content.toLowerCase().contains(_query);
      final matchesArchived = note.isArchived == _showArchived;
      return matchesQuery && matchesArchived;
    }).toList();
  }

  void _openCreateModal() {
    setState(() {
      _showCreate = true;
      _titleController.clear();
      _contentController.clear();
      _selectedGroup = widget.groups.isNotEmpty ? widget.groups.first : null;
    });
  }

  void _createNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty || _selectedGroup == null) return;
    final note = NoteModel(
      id: UniqueKey().toString(),
      title: title,
      content: content,
      group: _selectedGroup!,
      createdBy: 'You',
      updatedAt: DateTime.now(),
    );
    setState(() {
      _notes = [note, ..._notes];
      _showCreate = false;
    });
  }

  void _startEdit(NoteModel note) {
    setState(() {
      _selectedNote = note;
      _isEditing = true;
      _titleController.text = note.title;
      _contentController.text = note.content;
      _selectedGroup = note.group;
    });
  }

  void _updateNote() {
    final note = _selectedNote;
    if (note == null) return;
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty || _selectedGroup == null) return;
    setState(() {
      _notes = _notes
          .map(
            (n) => n.id == note.id
                ? n.copyWith(
                    title: title,
                    content: content,
                    group: _selectedGroup,
                    updatedAt: DateTime.now(),
                  )
                : n,
          )
          .toList();
      _isEditing = false;
      _selectedNote = null;
    });
  }

  void _toggleArchive(NoteModel note) {
    setState(() {
      _notes = _notes
          .map(
            (n) => n.id == note.id ? n.copyWith(isArchived: !n.isArchived) : n,
          )
          .toList();
      _selectedNote = null;
    });
  }

  void _deleteNote(NoteModel note) {
    setState(() {
      _notes = _notes.where((n) => n.id != note.id).toList();
      _selectedNote = null;
    });
  }

  void _openDetails(NoteModel note) {
    setState(() {
      _selectedNote = note;
      _isEditing = false;
    });
  }

  void _closeDetails() {
    setState(() {
      _selectedNote = null;
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Notes',
      currentRoute: '/home',
      overlays: [
        if (_showCreate)
          Modal(
            isOpen: _showCreate,
            onClose: () => setState(() => _showCreate = false),
            title: 'Create Note',
            size: ModalSize.md,
            child: _NoteForm(
              groups: widget.groups,
              selectedGroup: _selectedGroup,
              titleController: _titleController,
              contentController: _contentController,
              onGroupChanged: (group) => setState(() => _selectedGroup = group),
              onSubmit: _createNote,
            ),
          ),
        if (_selectedNote != null)
          Modal(
            isOpen: _selectedNote != null,
            onClose: _closeDetails,
            title: _isEditing ? 'Edit Note' : _selectedNote!.title,
            size: ModalSize.lg,
            child: _isEditing
                ? _NoteForm(
                    groups: widget.groups,
                    selectedGroup: _selectedNote!.group,
                    titleController: _titleController,
                    contentController: _contentController,
                    onGroupChanged: (group) =>
                        setState(() => _selectedGroup = group),
                    onSubmit: _updateNote,
                  )
                : _NoteDetailsContent(
                    note: _selectedNote!,
                    selectedGroup: _selectedNote!.group,
                    onDelete: () => _deleteNote(_selectedNote!),
                    onToggleArchive: () => _toggleArchive(_selectedNote!),
                    onStartEdit: () => _startEdit(_selectedNote!),
                  ),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SearchBar(
            onChanged: (value) => setState(() => _query = value.toLowerCase()),
            onCreate: _openCreateModal,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _FilterButton(
                label: 'Active',
                selected: !_showArchived,
                onTap: () => setState(() => _showArchived = false),
              ),
              const SizedBox(width: 8),
              _FilterButton(
                label: 'Archived',
                selected: _showArchived,
                onTap: () => setState(() => _showArchived = true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filteredNotes.isEmpty
                ? _EmptyState(
                    showArchived: _showArchived,
                    searchQuery: _query,
                    onCreate: _openCreateModal,
                  )
                : ListView.separated(
                    itemBuilder: (context, index) {
                      final note = _filteredNotes[index];
                      return GestureDetector(
                        onTap: () => _openDetails(note),
                        child: GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      note.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      color: const Color(0x335EADAF),
                                    ),
                                    child: Text(
                                      note.group.name,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF2C5F5F),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                note.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Text(
                                    'By ${note.createdBy}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: const Color(0xFF9CA3AF),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    _formatDate(note.updatedAt),
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: const Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: _filteredNotes.length,
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onChanged, required this.onCreate});

  final ValueChanged<String> onChanged;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0x33FFFFFF),
                ),
                child: TextField(
                  onChanged: onChanged,
                  decoration: InputDecoration(
                    hintText: 'Search notes...',
                    border: InputBorder.none,
                    icon: const Icon(
                      LucideIcons.search,
                      size: 18,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        GlassButton(
          onPressed: onCreate,
          child: Row(
            children: [
              const Icon(LucideIcons.plus, size: 16),
              const SizedBox(width: 8),
              Text(
                'New',
                style: GoogleFonts.poppins(
                  fontSize: 13,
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

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected ? const Color(0xFF5EADAF) : const Color(0x33FFFFFF),
          border: Border.all(
            color: selected ? const Color(0x805EADAF) : const Color(0x4DFFFFFF),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF374151),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.showArchived,
    required this.searchQuery,
    required this.onCreate,
  });

  final bool showArchived;
  final String searchQuery;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final message = searchQuery.isNotEmpty
        ? 'Try a different search term'
        : showArchived
        ? 'Archived notes will appear here'
        : 'Create your first note to get started';
    final title = searchQuery.isNotEmpty
        ? 'No notes found'
        : showArchived
        ? 'No archived notes'
        : 'No notes yet';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.notebook, size: 42, color: Color(0xFF9CA3AF)),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
          if (!showArchived)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: GlassButton(
                onPressed: onCreate,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.plus, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Create Note',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NoteForm extends StatelessWidget {
  const _NoteForm({
    required this.groups,
    required this.selectedGroup,
    required this.titleController,
    required this.contentController,
    required this.onGroupChanged,
    required this.onSubmit,
  });

  final List<StudyGroup> groups;
  final StudyGroup? selectedGroup;
  final TextEditingController titleController;
  final TextEditingController contentController;
  final ValueChanged<StudyGroup?> onGroupChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: 'Title',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<StudyGroup>(
          value: selectedGroup,
          decoration: InputDecoration(
            labelText: 'Study Group',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
          items: groups
              .map(
                (group) =>
                    DropdownMenuItem(value: group, child: Text(group.name)),
              )
              .toList(),
          onChanged: onGroupChanged,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: contentController,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: 'Content',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: GlassButton(
            onPressed: onSubmit,
            child: Center(
              child: Text(
                'Save',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NoteDetailsContent extends StatelessWidget {
  const _NoteDetailsContent({
    required this.note,
    required this.selectedGroup,
    required this.onDelete,
    required this.onToggleArchive,
    required this.onStartEdit,
  });

  final NoteModel note;
  final StudyGroup selectedGroup;
  final VoidCallback onDelete;
  final VoidCallback onToggleArchive;
  final VoidCallback onStartEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: const Color(0x335EADAF),
            border: Border.all(color: const Color(0x4D5EADAF)),
          ),
          child: Text(
            selectedGroup.name,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F766E),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          note.content,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF111827),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Updated',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
                Text(
                  _formatDate(note.updatedAt),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onStartEdit,
                  icon: const Icon(LucideIcons.pencil, size: 16),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: onToggleArchive,
                  icon: Icon(
                    note.isArchived
                        ? LucideIcons.archiveRestore
                        : LucideIcons.archive,
                    size: 16,
                  ),
                  label: Text(note.isArchived ? 'Restore' : 'Archive'),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(LucideIcons.trash, size: 16),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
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
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
