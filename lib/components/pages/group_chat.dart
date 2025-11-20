import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../layout/app_layout.dart';

class GroupChatMessage {
  const GroupChatMessage({
    required this.id,
    required this.senderName,
    required this.senderAvatar,
    required this.text,
    required this.timestamp,
    required this.isMe,
    required this.status,
  });

  final String id;
  final String senderName;
  final String? senderAvatar;
  final String text;
  final String timestamp;
  final bool isMe;
  final String status; // sent, delivered, seen
}

class GroupChatPage extends StatefulWidget {
  const GroupChatPage({
    super.key,
    required this.chatId,
    required this.chatName,
    this.chatAvatar,
    this.memberCount = 0,
    this.initialMessages = const <GroupChatMessage>[],
    this.onBack,
    this.onOpenDetails,
    this.onSendMessage,
  });

  final String chatId;
  final String chatName;
  final String? chatAvatar;
  final int memberCount;
  final List<GroupChatMessage> initialMessages;
  final VoidCallback? onBack;
  final VoidCallback? onOpenDetails;
  final void Function(String chatId, String text)? onSendMessage;

  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}

class _GroupChatPageState extends State<GroupChatPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<GroupChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List<GroupChatMessage>.from(widget.initialMessages);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSend() {
    final raw = _textController.text;
    if (raw.trim().isEmpty) return;

    final newMessage = GroupChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderName: 'You',
      senderAvatar: null,
      text: raw.trim(),
      timestamp: 'Just now',
      isMe: true,
      status: 'sent',
    );

    setState(() {
      _messages = List<GroupChatMessage>.from(_messages)..add(newMessage);
      _textController.clear();
    });

    widget.onSendMessage?.call(widget.chatId, newMessage.text);

    Future.microtask(() {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  int _seenCount(String messageId) {
    // In the original React code this was randomised.
    // Here we simulate a simple seen count based on memberCount.
    if (widget.memberCount <= 1) return 1;
    final base = widget.memberCount - 1;
    return base.clamp(1, widget.memberCount);
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      showHeader: false,
      showBottomNav: false,
      currentRoute: '/chats',
      scrollable: false,
      child: Column(
        children: [
          _GlassHeader(
            title: widget.chatName,
            subtitle: '${widget.memberCount} members',
            avatarUrl: widget.chatAvatar,
            onBack: widget.onBack,
            onTapHeader: widget.onOpenDetails,
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _MessageRow(
                    message: message,
                    seenCount: message.isMe ? _seenCount(message.id) : null,
                  ),
                );
              },
            ),
          ),
          const Divider(height: 0, thickness: 0),
          _InputBar(controller: _textController, onSend: _handleSend),
        ],
      ),
    );
  }
}

class _GlassHeader extends StatelessWidget {
  const _GlassHeader({
    required this.title,
    required this.subtitle,
    this.avatarUrl,
    this.onBack,
    this.onTapHeader,
  });

  final String title;
  final String subtitle;
  final String? avatarUrl;
  final VoidCallback? onBack;
  final VoidCallback? onTapHeader;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0x40FFFFFF),
            border: const Border(
              bottom: BorderSide(color: Color(0x66FFFFFF), width: 1),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(
                  LucideIcons.arrowLeft,
                  size: 20,
                  color: Color(0xFF374151),
                ),
              ),
              GestureDetector(
                onTap: onTapHeader,
                child: Row(
                  children: [
                    _GroupAvatar(avatarUrl: avatarUrl, title: title),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                          ),
                          overflow: TextOverflow.ellipsis,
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupAvatar extends StatelessWidget {
  const _GroupAvatar({this.avatarUrl, required this.title});

  final String? avatarUrl;
  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: ClipOval(
        child: avatarUrl != null
            ? Image.network(avatarUrl!, fit: BoxFit.cover)
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  ),
                ),
                child: Center(
                  child: Icon(LucideIcons.users, size: 20, color: Colors.white),
                ),
              ),
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.message, this.seenCount});

  final GroupChatMessage message;
  final int? seenCount;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isMe) ...[
          _MessageAvatar(
            avatarUrl: message.senderAvatar,
            name: message.senderName,
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Bubble(message: message),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.timestamp,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                  if (isMe &&
                      message.status == 'seen' &&
                      seenCount != null) ...[
                    const SizedBox(width: 4),
                    Text(
                      '• Seen by $seenCount',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageAvatar extends StatelessWidget {
  const _MessageAvatar({this.avatarUrl, required this.name});

  final String? avatarUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: ClipOval(
        child: avatarUrl != null
            ? Image.network(avatarUrl!, fit: BoxFit.cover)
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF14B8A6), Color(0xFF0EA5E9)],
                  ),
                ),
                child: Center(
                  child: Text(
                    name.substring(0, 2).toUpperCase(),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final GroupChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final bubbleColor = isMe
        ? const Color(0x405EADAF)
        : const Color(0x80FFFFFF);
    final borderColor = isMe
        ? const Color(0x4D5EADAF)
        : const Color(0x99FFFFFF);
    return Container(
      constraints: const BoxConstraints(maxWidth: 260, minWidth: 80),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            Text(
              message.senderName,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            message.text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF111827),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputBar extends StatefulWidget {
  const _InputBar({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  State<_InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<_InputBar> {
  @override
  Widget build(BuildContext context) {
    final canSend = widget.controller.text.trim().isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          decoration: BoxDecoration(
            color: const Color(0x40FFFFFF),
            border: const Border(
              top: BorderSide(color: Color(0x66FFFFFF), width: 1),
            ),
          ),
          child: Row(
            children: [
              _CircleIconButton(icon: LucideIcons.image, onPressed: () {}),
              const SizedBox(width: 8),
              _CircleIconButton(icon: LucideIcons.file, onPressed: () {}),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0x66FFFFFF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0x80FFFFFF)),
                      ),
                      child: TextField(
                        controller: widget.controller,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => widget.onSend(),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFF111827),
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Type a message...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: canSend ? widget.onSend : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0x4D5EADAF),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x665EADAF)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x2E000000),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.send,
                    size: 18,
                    color: Color(0xFF0F766E),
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

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0x33FFFFFF),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0x4DFFFFFF)),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF4B5563)),
      ),
    );
  }
}
