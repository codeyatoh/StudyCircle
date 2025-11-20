import 'package:flutter/material.dart';

enum NotificationType {
  friendRequest,
  nudge,
  heart,
  star,
  comment,
  quoteShare,
  share,
}

class NotificationUser {
  const NotificationUser({required this.name, required this.avatar});

  final String name;
  final String avatar;
}

class NotificationModel {
  NotificationModel({
    required this.id,
    required this.type,
    required this.fromUser,
    required this.message,
    required this.timestamp,
    required this.isRead,
    this.postId,
  });

  final String id;
  final NotificationType type;
  final NotificationUser fromUser;
  final String message;
  final String timestamp;
  final bool isRead;
  final String? postId;

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      type: type,
      fromUser: fromUser,
      message: message,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      postId: postId,
    );
  }
}

class NotificationsController extends ChangeNotifier {
  NotificationsController() {
    _notifications = _mockNotifications();
  }

  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  void markAsRead(String id) {
    _notifications = _notifications
        .map(
          (notification) => notification.id == id
              ? notification.copyWith(isRead: true)
              : notification,
        )
        .toList();
    notifyListeners();
  }

  void markAllAsRead() {
    _notifications = _notifications
        .map((notification) => notification.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }

  void addNotification(NotificationModel notification) {
    _notifications = [notification, ..._notifications];
    notifyListeners();
  }

  List<NotificationModel> _mockNotifications() {
    NotificationUser user(String name, String avatar) =>
        NotificationUser(name: name, avatar: avatar);

    return [
      NotificationModel(
        id: '1',
        type: NotificationType.friendRequest,
        fromUser: user(
          'David Lee',
          'https://uploadthingy.s3.us-west-1.amazonaws.com/3EuciX9fDu1cb5oN41nyVK/Gemini_Generated_Image_27373y27373y2737.png',
        ),
        message: 'sent you a friend request',
        timestamp: '5m ago',
        isRead: false,
      ),
      NotificationModel(
        id: '2',
        type: NotificationType.nudge,
        fromUser: user(
          'Sarah Kim',
          'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
        ),
        message: 'nudged you to start studying',
        timestamp: '15m ago',
        isRead: false,
      ),
    ];
  }
}

class NotificationsProvider extends InheritedNotifier<NotificationsController> {
  const NotificationsProvider({
    super.key,
    required NotificationsController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static NotificationsController of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<NotificationsProvider>();
    assert(provider != null, 'NotificationsProvider not found');
    return provider!.notifier!;
  }

  @override
  bool updateShouldNotify(
    covariant InheritedNotifier<NotificationsController> old,
  ) {
    return notifier != old.notifier;
  }
}
