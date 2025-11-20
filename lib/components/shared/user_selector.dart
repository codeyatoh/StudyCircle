import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'avatar.dart';

class SelectableUser {
  const SelectableUser({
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

class UserSelector extends StatefulWidget {
  const UserSelector({
    super.key,
    required this.users,
    required this.selectedUserIds,
    required this.onToggleUser,
    this.label = 'Select Users',
    this.placeholder = 'Select users...',
  });

  final List<SelectableUser> users;
  final List<String> selectedUserIds;
  final ValueChanged<String> onToggleUser;
  final String label;
  final String placeholder;

  @override
  State<UserSelector> createState() => _UserSelectorState();
}

class _UserSelectorState extends State<UserSelector>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  String _searchQuery = '';

  List<SelectableUser> get _filteredUsers {
    if (_searchQuery.trim().isEmpty) return widget.users;
    final query = _searchQuery.toLowerCase();
    return widget.users
        .where((user) => user.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final selectionLabel = widget.selectedUserIds.isNotEmpty
        ? '${widget.selectedUserIds.length} ${widget.label.toLowerCase()} selected'
        : widget.placeholder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withOpacity(_expanded ? 0.6 : 0.4),
              border: Border.all(
                color: _expanded
                    ? const Color(0x805EADAF)
                    : Colors.white.withOpacity(0.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectionLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ),
                Icon(
                  _expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: Colors.white.withOpacity(0.6),
              border: Border.all(color: Colors.white.withOpacity(0.5)),
            ),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    hintText: 'Search...',
                    hintStyle: GoogleFonts.poppins(fontSize: 13),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: _filteredUsers.isEmpty
                      ? Center(
                          child: Text(
                            'No users found',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            final selected = widget.selectedUserIds.contains(
                              user.id,
                            );
                            return GestureDetector(
                              onTap: () => widget.onToggleUser(user.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: selected
                                      ? const Color(0x4D5EADAF)
                                      : Colors.white.withOpacity(0.5),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0x805EADAF)
                                        : Colors.white.withOpacity(0.5),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Avatar(
                                      name: user.name,
                                      src: user.avatarUrl,
                                      size: AvatarSize.sm,
                                      gradientIndex: index,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        user.name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (selected)
                                      const Icon(
                                        LucideIcons.check,
                                        color: Color(0xFF0F766E),
                                        size: 18,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemCount: _filteredUsers.length,
                        ),
                ),
              ],
            ),
          ),
          crossFadeState: _expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }
}
