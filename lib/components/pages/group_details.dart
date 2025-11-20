import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../common/glass_card.dart';
import '../layout/app_layout.dart';

class GroupMember {
  const GroupMember({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isOnline = false,
  });

  final String id;
  final String name;
  final String? avatarUrl;
  final bool isOnline;
}

class GroupDetailsPage extends StatefulWidget {
  const GroupDetailsPage({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.members,
    required this.availableUsers,
    this.groupAvatarUrl,
    this.onBack,
    this.onRename,
    this.onChangeAvatar,
    this.onRemoveMember,
    this.onAddMembers,
  });

  final String groupId;
  final String groupName;
  final String? groupAvatarUrl;
  final List<GroupMember> members;
  final List<GroupMember> availableUsers;

  final VoidCallback? onBack;
  final ValueChanged<String>? onRename;
  final VoidCallback? onChangeAvatar;
  final ValueChanged<String>? onRemoveMember;
  final ValueChanged<List<String>>? onAddMembers;

  @override
  State<GroupDetailsPage> createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  late TextEditingController _nameController;
  bool _isEditingName = false;
  String? _removalCandidate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.groupName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _openAddMembersDialog() async {
    final selected = await showDialog<List<String>>(
      context: context,
      builder: (context) => _AddMembersDialog(users: widget.availableUsers),
    );
    if (selected == null || selected.isEmpty) return;
    widget.onAddMembers?.call(selected);
  }

  Future<void> _confirmRemoval() async {
    final memberId = _removalCandidate;
    if (memberId == null) return;
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (context) => _ConfirmDialog(
        title: 'Remove Member',
        message: 'Are you sure you want to remove this member from the group?',
        confirmLabel: 'Remove',
      ),
    );
    if (shouldRemove ?? false) {
      widget.onRemoveMember?.call(memberId);
    }
    setState(() => _removalCandidate = null);
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      showHeader: false,
      currentRoute: '/chats',
      child: Column(
        children: [
          _Header(onBack: widget.onBack),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GroupAvatarCard(
                    name: widget.groupName,
                    avatarUrl: widget.groupAvatarUrl,
                    onChangeAvatar: widget.onChangeAvatar,
                  ),
                  const SizedBox(height: 18),
                  _GroupNameCard(
                    controller: _nameController,
                    isEditing: _isEditingName,
                    onStartEditing: () => setState(() => _isEditingName = true),
                    onCancel: () {
                      _nameController.text = widget.groupName;
                      setState(() => _isEditingName = false);
                    },
                    onSave: () {
                      final newName = _nameController.text.trim();
                      if (newName.isNotEmpty && newName != widget.groupName) {
                        widget.onRename?.call(newName);
                      }
                      setState(() => _isEditingName = false);
                    },
                  ),
                  const SizedBox(height: 18),
                  _MembersCard(
                    members: widget.members,
                    onAddMembers: widget.availableUsers.isEmpty
                        ? null
                        : _openAddMembersDialog,
                    onRemoveMember: (member) {
                      setState(() => _removalCandidate = member.id);
                      _confirmRemoval();
                    },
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

class _Header extends StatelessWidget {
  const _Header({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF374151)),
        ),
        const SizedBox(width: 12),
        Text(
          'Group Details',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }
}

class _GroupAvatarCard extends StatelessWidget {
  const _GroupAvatarCard({
    required this.name,
    this.avatarUrl,
    this.onChangeAvatar,
  });

  final String name;
  final String? avatarUrl;
  final VoidCallback? onChangeAvatar;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(60),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: avatarUrl != null
                      ? Image.network(avatarUrl!, fit: BoxFit.cover)
                      : Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              name.substring(0, 2).toUpperCase(),
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(60),
                    onTap: onChangeAvatar,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(60),
                        color: Colors.black.withOpacity(
                          onChangeAvatar == null ? 0 : 0.15,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          LucideIcons.camera,
                          color: onChangeAvatar == null
                              ? Colors.transparent
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupNameCard extends StatelessWidget {
  const _GroupNameCard({
    required this.controller,
    required this.isEditing,
    required this.onStartEditing,
    required this.onCancel,
    required this.onSave,
  });

  final TextEditingController controller;
  final bool isEditing;
  final VoidCallback onStartEditing;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Group Name',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF374151),
                ),
              ),
              if (!isEditing)
                IconButton(
                  onPressed: onStartEditing,
                  icon: const Icon(
                    LucideIcons.pencil,
                    size: 18,
                    color: Color(0xFF6B7280),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (isEditing)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GlassButton(
                  onPressed: onSave,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: const Icon(
                    LucideIcons.check,
                    color: Color(0xFF0F766E),
                  ),
                ),
                const SizedBox(width: 8),
                GlassButton(
                  onPressed: onCancel,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: const Icon(LucideIcons.x, color: Color(0xFFE11D48)),
                ),
              ],
            )
          else
            Text(
              controller.text,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            ),
        ],
      ),
    );
  }
}

class _MembersCard extends StatelessWidget {
  const _MembersCard({
    required this.members,
    this.onAddMembers,
    this.onRemoveMember,
  });

  final List<GroupMember> members;
  final VoidCallback? onAddMembers;
  final ValueChanged<GroupMember>? onRemoveMember;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Members (${members.length})',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF374151),
                  ),
                ),
              ),
              if (onAddMembers != null)
                GlassButton(
                  onPressed: onAddMembers,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.userPlus,
                        size: 16,
                        color: Color(0xFF0F766E),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Add',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F766E),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: members
                .map(
                  (member) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _MemberTile(
                      member: member,
                      onRemove: onRemoveMember,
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

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, this.onRemove});

  final GroupMember member;
  final ValueChanged<GroupMember>? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x66FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x4DFFFFFF)),
      ),
      child: Row(
        children: [
          _MemberAvatar(member: member),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                if (member.isOnline)
                  Text(
                    'Online',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF059669),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              onPressed: () => onRemove!(member),
              icon: const Icon(
                LucideIcons.userMinus,
                size: 18,
                color: Color(0xFFE11D48),
              ),
            ),
        ],
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.member});

  final GroupMember member;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        children: [
          ClipOval(
            child: member.avatarUrl != null
                ? Image.network(member.avatarUrl!, fit: BoxFit.cover)
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0EA5E9), Color(0xFF14B8A6)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        member.name.substring(0, 2).toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
          ),
          if (member.isOnline)
            Positioned(
              bottom: 0,
              right: 0,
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
      ),
    );
  }
}

class _AddMembersDialog extends StatefulWidget {
  const _AddMembersDialog({required this.users});

  final List<GroupMember> users;

  @override
  State<_AddMembersDialog> createState() => _AddMembersDialogState();
}

class _AddMembersDialogState extends State<_AddMembersDialog> {
  final Set<String> _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassCard(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Members',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemBuilder: (context, index) {
                    final user = widget.users[index];
                    final selected = _selected.contains(user.id);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selected.remove(user.id);
                          } else {
                            _selected.add(user.id);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? const Color(0x805EADAF)
                                : const Color(0x4DFFFFFF),
                          ),
                          color: selected
                              ? const Color(0x4D5EADAF)
                              : const Color(0x66FFFFFF),
                        ),
                        child: Row(
                          children: [
                            _MemberAvatar(member: user),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                user.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                            ),
                            if (selected)
                              const Icon(
                                LucideIcons.check,
                                color: Color(0xFF0F766E),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemCount: widget.users.length,
                ),
              ),
              const SizedBox(height: 16),
              GlassButton(
                onPressed: _selected.isEmpty
                    ? null
                    : () => Navigator.pop(context, _selected.toList()),
                child: Text(
                  'Add Members',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2C5F5F),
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

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF4B5563),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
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
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE11D48),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      confirmLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
