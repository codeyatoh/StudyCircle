import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_button.dart';
import '../layout/app_layout.dart';
import '../ui/modal.dart';

enum ChatType { group, individual }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.status,
    required this.isMe,
  });

  final String id;
  final String senderName;
  final String text;
  final String timestamp;
  final String status; // sent, delivered, seen
  final bool isMe;
}

class ChatSummary {
  const ChatSummary({
    required this.id,
    required this.name,
    required this.type,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.messages,
    this.avatarUrl,
    this.isOnline = false,
  });

  final String id;
  final String name;
  final ChatType type;
  final String lastMessage;
  final String lastMessageTime;
  final int unreadCount;
  final List<ChatMessage> messages;
  final String? avatarUrl;
  final bool isOnline;
}

class FriendSummary {
  const FriendSummary({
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

class ChatsPage extends StatefulWidget {
  const ChatsPage({
    super.key,
    required this.chats,
    required this.friends,
    this.onChatSelected,
    this.onCreateChat,
  });

  final List<ChatSummary> chats;
  final List<FriendSummary> friends;
  final ValueChanged<ChatSummary>? onChatSelected;
  final void Function(String name, List<String> memberIds)? onCreateChat;

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  late List<ChatSummary> _visibleChats;
  late TextEditingController _searchController;
  late List<FriendSummary> _onlineFriends;
  bool _showCreateGroup = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _visibleChats = widget.chats;
    _onlineFriends = widget.friends.where((f) => f.isOnline).toList();
    _searchController.addListener(_handleSearch);
  }

  @override
  void didUpdateWidget(covariant ChatsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chats != widget.chats) {
      _handleSearch();
    }
    if (oldWidget.friends != widget.friends) {
      _onlineFriends = widget.friends.where((f) => f.isOnline).toList();
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearch);
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _visibleChats = widget.chats;
      } else {
        _visibleChats = widget.chats
            .where((chat) => chat.name.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  void _openCreateGroupModal() {
    setState(() => _showCreateGroup = true);
  }

  Icon? _messageStatusIcon(String status, bool isGroup) {
    if (isGroup) return null;
    switch (status) {
      case 'sent':
        return const Icon(
          LucideIcons.check,
          size: 14,
          color: Color(0xFF9CA3AF),
        );
      case 'delivered':
        return const Icon(
          LucideIcons.checkCheck,
          size: 14,
          color: Color(0xFF9CA3AF),
        );
      case 'seen':
        return const Icon(
          LucideIcons.checkCheck,
          size: 14,
          color: Color(0xFF14B8A6),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      showHeader: false,
      currentRoute: '/chats',
      overlays: [
        if (_showCreateGroup)
          Modal(
            isOpen: _showCreateGroup,
            onClose: () => setState(() => _showCreateGroup = false),
            title: 'Create Group Chat',
            size: ModalSize.md,
            child: _CreateGroupForm(
              friends: widget.friends,
              onCreate: widget.onCreateChat,
              onClose: () => setState(() => _showCreateGroup = false),
            ),
          ),
      ],
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Chats',
                  style: GoogleFonts.pacifico(
                    fontSize: 40,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                OutlinedActionButton(
                  icon: LucideIcons.plus,
                  compact: true,
                  onPressed: _showCreateGroup ? null : _openCreateGroupModal,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_onlineFriends.isNotEmpty) ...[
              GlassPanel(
                borderRadius: 24,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Online Now',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 90,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _onlineFriends.length,
                        separatorBuilder: (_, i) => const SizedBox(width: 16),
                        itemBuilder: (context, index) {
                          final friend = _onlineFriends[index];
                          return _OnlineFriendChip(
                            friend: friend,
                            onTap: widget.onChatSelected == null
                                ? null
                                : () {
                                    final chat = widget.chats.firstWhere(
                                      (c) => c.name == friend.name,
                                      orElse: () => widget.chats.first,
                                    );
                                    widget.onChatSelected?.call(chat);
                                  },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],
            GlassSearchBar(controller: _searchController),
            const SizedBox(height: 18),
            if (_visibleChats.isEmpty)
              _EmptyChatsState(query: _searchController.text)
            else
              Column(
                children: _visibleChats
                    .map(
                      (chat) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _ChatListTile(
                          chat: chat,
                          onTap: () => widget.onChatSelected?.call(chat),
                          statusIcon: _messageStatusIcon(
                            chat.messages.isNotEmpty
                                ? chat.messages.last.status
                                : 'sent',
                            chat.type == ChatType.group,
                          ),
                        ),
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

class GlassSearchBar extends StatefulWidget {
  const GlassSearchBar({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<GlassSearchBar> createState() => _GlassSearchBarState();
}

class _GlassSearchBarState extends State<GlassSearchBar> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      child: Focus(
        onFocusChange: (value) => setState(() => _focused = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _focused
                  ? const Color(0x805EADAF)
                  : const Color(0x66FFFFFF),
            ),
            boxShadow: [
              if (_focused)
                BoxShadow(
                  color: const Color(0x1A5EADAF),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: const Color(0x4DFFFFFF),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.search,
                      size: 18,
                      color: Color(0xFF4B5563),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: widget.controller,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: const Color(0xFF1F2937),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search friends or users...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF9CA3AF),
                          ),
                          border: InputBorder.none,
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

class _OnlineFriendChip extends StatelessWidget {
  const _OnlineFriendChip({required this.friend, this.onTap});

  final FriendSummary friend;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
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
              Positioned(
                bottom: -1,
                right: -1,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(color: Color(0x33000000), blurRadius: 4),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 60,
            child: Text(
              friend.name.split(' ').first,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF374151),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatListTile extends StatefulWidget {
  const _ChatListTile({
    required this.chat,
    required this.onTap,
    this.statusIcon,
  });

  final ChatSummary chat;
  final VoidCallback onTap;
  final Icon? statusIcon;

  @override
  State<_ChatListTile> createState() => _ChatListTileState();
}

class _ChatListTileState extends State<_ChatListTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x80FFFFFF)),
            boxShadow: [
              if (_hovered)
                const BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                color: _hovered
                    ? const Color(0x80FFFFFF)
                    : const Color(0x66FFFFFF),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _ChatAvatar(chat: widget.chat),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.chat.name,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1F2937),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                widget.chat.lastMessageTime,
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
                              if (widget.statusIcon != null) ...[
                                widget.statusIcon!,
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: Text(
                                  widget.chat.lastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: const Color(0xFF4B5563),
                                  ),
                                ),
                              ),
                              if (widget.chat.unreadCount > 0) ...[
                                const SizedBox(width: 10),
                                _UnreadBadge(count: widget.chat.unreadCount),
                              ],
                            ],
                          ),
                        ],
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

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({required this.chat});

  final ChatSummary chat;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: chat.avatarUrl != null
                ? Image.network(chat.avatarUrl!, fit: BoxFit.cover)
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0EA5E9), Color(0xFF6366F1)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        chat.name.substring(0, 2).toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (chat.isOnline)
          Positioned(
            bottom: -1,
            right: -1,
            child: Container(
              width: 14,
              height: 14,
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

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEC4899), Color(0xFFEF4444)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4CEC4899),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _EmptyChatsState extends StatelessWidget {
  const _EmptyChatsState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassPanel(
            borderRadius: 999,
            color: const Color(0x66FFFFFF),
            padding: const EdgeInsets.all(16),
            child: const Icon(
              LucideIcons.search,
              size: 28,
              color: Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            query.isEmpty ? 'No chats yet' : 'No chats found',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            query.isEmpty
                ? 'Start a conversation with your friends'
                : 'Try a different search term',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateGroupForm extends StatefulWidget {
  const _CreateGroupForm({
    required this.friends,
    this.onCreate,
    required this.onClose,
  });

  final List<FriendSummary> friends;
  final void Function(String name, List<String> memberIds)? onCreate;
  final VoidCallback onClose;

  @override
  State<_CreateGroupForm> createState() => _CreateGroupFormState();
}

class _CreateGroupFormState extends State<_CreateGroupForm> {
  final TextEditingController _groupNameController = TextEditingController();
  final Set<String> _selectedMembers = <String>{};

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  void _toggleMember(String id) {
    setState(() {
      if (_selectedMembers.contains(id)) {
        _selectedMembers.remove(id);
      } else {
        _selectedMembers.add(id);
      }
    });
  }

  void _handleCreate() {
    if (_groupNameController.text.trim().isEmpty || _selectedMembers.isEmpty) {
      return;
    }
    widget.onCreate?.call(
      _groupNameController.text.trim(),
      _selectedMembers.toList(),
    );
    widget.onClose();
    _groupNameController.clear();
    _selectedMembers.clear();
  }

  @override
  Widget build(BuildContext context) {
    final canCreate =
        _groupNameController.text.trim().isNotEmpty &&
        _selectedMembers.isNotEmpty;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 520),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GlassTextField(
            controller: _groupNameController,
            hintText: 'Enter group name...',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemBuilder: (context, index) {
                final friend = widget.friends[index];
                final selected = _selectedMembers.contains(friend.id);
                return GestureDetector(
                  onTap: () => _toggleMember(friend.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected
                            ? const Color(0x805EADAF)
                            : const Color(0x66FFFFFF),
                      ),
                      color: selected
                          ? const Color(0x4D5EADAF)
                          : const Color(0x66FFFFFF),
                    ),
                    child: Row(
                      children: [
                        _FriendAvatar(friend: friend),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            friend.name,
                            style: GoogleFonts.poppins(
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
              separatorBuilder: (_, i) => const SizedBox(height: 10),
              itemCount: widget.friends.length,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: GlassButton(
              onPressed: canCreate ? _handleCreate : null,
              child: Text(
                'Create Group',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2C5F5F),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.friend});

  final FriendSummary friend;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: ClipOval(
        child: friend.avatarUrl != null
            ? Image.network(friend.avatarUrl!, fit: BoxFit.cover)
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF14B8A6), Color(0xFF0EA5E9)],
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
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    this.child,
    this.color = const Color(0x40FFFFFF),
    this.borderColor = const Color(0x66FFFFFF),
    this.borderWidth = 1.0,
    this.padding,
    this.borderRadius = 30,
    this.blurSigma = 12,
  });

  final Widget? child;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(color: color, padding: padding, child: child),
        ),
      ),
    );
  }
}

class _GlassTextField extends StatelessWidget {
  const _GlassTextField({
    required this.controller,
    required this.hintText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: const Color(0xFF1F2937),
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: GoogleFonts.poppins(color: const Color(0xFF9CA3AF)),
        ),
      ),
    );
  }
}
