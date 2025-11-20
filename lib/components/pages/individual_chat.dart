import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../layout/app_layout.dart';

class DirectChatMessage {
  const DirectChatMessage({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isMe,
    required this.status,
    this.senderAvatar,
  });

  final String id;
  final String text;
  final String timestamp;
  final bool isMe;
  final String status; // sent, delivered, seen
  final String? senderAvatar;
}

class IndividualChatPage extends StatefulWidget {
  const IndividualChatPage({
    super.key,
    required this.chatId,
    required this.chatName,
    this.chatAvatar,
    this.isOnline = false,
    this.initialMessages = const <DirectChatMessage>[],
    this.onBack,
    this.onOpenInfo,
    this.onSendMessage,
  });

  final String chatId;
  final String chatName;
  final String? chatAvatar;
  final bool isOnline;
  final List<DirectChatMessage> initialMessages;
  final VoidCallback? onBack;
  final VoidCallback? onOpenInfo;
  final void Function(String chatId, String text)? onSendMessage;

  @override
  State<IndividualChatPage> createState() => _IndividualChatPageState();
}

class _IndividualChatPageState extends State<IndividualChatPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<DirectChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List<DirectChatMessage>.from(widget.initialMessages);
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

    final newMessage = DirectChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: raw.trim(),
      timestamp: 'Just now',
      isMe: true,
      status: 'sent',
      senderAvatar: null,
    );

    setState(() {
      _messages = List<DirectChatMessage>.from(_messages)..add(newMessage);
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

  Icon? _statusIcon(String status) {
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
      showBottomNav: false,
      currentRoute: '/chats',
      scrollable: false,
      child: Column(
        children: [
          _DirectHeader(
            name: widget.chatName,
            avatarUrl: widget.chatAvatar,
            isOnline: widget.isOnline,
            onBack: widget.onBack,
            onTapInfo: widget.onOpenInfo,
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
                  child: _DirectMessageRow(
                    message: message,
                    statusIcon: message.isMe
                        ? _statusIcon(message.status)
                        : null,
                  ),
                );
              },
            ),
          ),
          _DirectInputBar(controller: _textController, onSend: _handleSend),
        ],
      ),
    );
  }
}

class _DirectHeader extends StatelessWidget {
  const _DirectHeader({
    required this.name,
    this.avatarUrl,
    required this.isOnline,
    this.onBack,
    this.onTapInfo,
  });

  final String name;
  final String? avatarUrl;
  final bool isOnline;
  final VoidCallback? onBack;
  final VoidCallback? onTapInfo;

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
                onTap: onTapInfo,
                child: Row(
                  children: [
                    _DirectAvatar(avatarUrl: avatarUrl, name: name),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                        Text(
                          isOnline ? 'Online' : 'Offline',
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

class _DirectAvatar extends StatelessWidget {
  const _DirectAvatar({this.avatarUrl, required this.name});

  final String? avatarUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: ClipOval(
            child: avatarUrl != null
                ? Image.network(avatarUrl!, fit: BoxFit.cover)
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        name.substring(0, 2).toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _DirectMessageRow extends StatelessWidget {
  const _DirectMessageRow({required this.message, this.statusIcon});

  final DirectChatMessage message;
  final Icon? statusIcon;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isMe) ...[
          _DirectMessageAvatar(avatarUrl: message.senderAvatar),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DirectBubble(message: message),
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
                  if (isMe && statusIcon != null) ...[
                    const SizedBox(width: 4),
                    statusIcon!,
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

class _DirectMessageAvatar extends StatelessWidget {
  const _DirectMessageAvatar({this.avatarUrl});

  final String? avatarUrl;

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
              ),
      ),
    );
  }
}

class _DirectBubble extends StatelessWidget {
  const _DirectBubble({required this.message});

  final DirectChatMessage message;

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
      child: Text(
        message.text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: const Color(0xFF111827),
          height: 1.4,
        ),
      ),
    );
  }
}

class _DirectInputBar extends StatefulWidget {
  const _DirectInputBar({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  State<_DirectInputBar> createState() => _DirectInputBarState();
}

class _DirectInputBarState extends State<_DirectInputBar> {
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
              _DirectCircleIconButton(
                icon: LucideIcons.image,
                onPressed: () {},
              ),
              const SizedBox(width: 8),
              _DirectCircleIconButton(icon: LucideIcons.file, onPressed: () {}),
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

class _DirectCircleIconButton extends StatelessWidget {
  const _DirectCircleIconButton({required this.icon, required this.onPressed});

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
