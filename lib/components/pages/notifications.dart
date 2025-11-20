import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../common/glass_card.dart';
import '../layout/app_layout.dart';

class NotificationUser {
  const NotificationUser({required this.name, required this.avatarUrl});

  final String name;
  final String avatarUrl;
}

enum NotificationType {
  friendRequest,
  nudge,
  heart,
  star,
  comment,
  quoteShare,
  share,
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.message,
    required this.timestamp,
    required this.fromUser,
    this.isRead = false,
    this.postId,
  });

  final String id;
  final NotificationType type;
  final String message;
  final String timestamp;
  final NotificationUser fromUser;
  final bool isRead;
  final String? postId;

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      type: type,
      message: message,
      timestamp: timestamp,
      fromUser: fromUser,
      postId: postId,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.notifications});

  final List<NotificationModel> notifications;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late List<NotificationModel> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = List<NotificationModel>.from(widget.notifications);
  }

  void _markAllAsRead() {
    setState(() {
      _notifications = _notifications
          .map((notification) => notification.copyWith(isRead: true))
          .toList();
    });
  }

  void _markAsRead(NotificationModel notification) {
    setState(() {
      _notifications = _notifications
          .map(
            (item) =>
                item.id == notification.id ? item.copyWith(isRead: true) : item,
          )
          .toList();
    });
  }

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.friendRequest:
        return LucideIcons.userPlus;
      case NotificationType.nudge:
        return LucideIcons.hand;
      case NotificationType.heart:
        return LucideIcons.heart;
      case NotificationType.star:
        return LucideIcons.star;
      case NotificationType.comment:
        return LucideIcons.messageSquare;
      case NotificationType.quoteShare:
        return LucideIcons.quote;
      case NotificationType.share:
        return LucideIcons.share2;
    }
  }

  Color _iconColor(NotificationType type) {
    switch (type) {
      case NotificationType.friendRequest:
        return const Color(0xFF0EA5E9);
      case NotificationType.nudge:
        return const Color(0xFF8B5CF6);
      case NotificationType.heart:
        return const Color(0xFFEF4444);
      case NotificationType.star:
        return const Color(0xFFF59E0B);
      case NotificationType.comment:
        return const Color(0xFF3B82F6);
      case NotificationType.quoteShare:
        return const Color(0xFF6366F1);
      case NotificationType.share:
        return const Color(0xFF10B981);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => !n.isRead).length;
    return AppLayout(
      showHeader: false,
      currentRoute: '/home',
      scrollable: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Notifications',
                style: GoogleFonts.pacifico(
                  fontSize: 32,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const Spacer(),
              if (unread > 0)
                TextButton.icon(
                  onPressed: _markAllAsRead,
                  icon: const Icon(LucideIcons.checkCheck, size: 16),
                  label: Text(
                    'Mark all read',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _notifications.isEmpty
                ? GlassCard(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          LucideIcons.bell,
                          size: 40,
                          color: Color(0xFF9CA3AF),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No notifications',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'You\'re all caught up! Check back later.',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      return GestureDetector(
                        onTap: () => _markAsRead(notification),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundImage: NetworkImage(
                                  notification.fromUser.avatarUrl,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: const Color(0xFF374151),
                                        ),
                                        children: [
                                          TextSpan(
                                            text:
                                                '${notification.fromUser.name} ',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          TextSpan(text: notification.message),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      notification.timestamp,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: const Color(0xFF9CA3AF),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                _iconForType(notification.type),
                                color: _iconColor(notification.type),
                              ),
                              if (!notification.isRead)
                                Container(
                                  width: 10,
                                  height: 10,
                                  margin: const EdgeInsets.only(left: 10),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEC4899),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: _notifications.length,
                  ),
          ),
        ],
      ),
    );
  }
}
