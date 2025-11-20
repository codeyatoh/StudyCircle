import 'package:flutter/material.dart';

enum ChatType { individual, group }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.timestamp,
    required this.status,
    required this.isMe,
  });

  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String timestamp;
  final String status;
  final bool isMe;
}

class ChatModel {
  ChatModel({
    required this.id,
    required this.type,
    required this.name,
    required this.avatar,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    this.isOnline = false,
    this.members,
    required this.messages,
  });

  final String id;
  final ChatType type;
  final String name;
  final String avatar;
  final String lastMessage;
  final String lastMessageTime;
  final int unreadCount;
  final bool isOnline;
  final List<String>? members;
  final List<ChatMessage> messages;

  ChatModel copyWith({
    String? name,
    String? avatar,
    String? lastMessage,
    String? lastMessageTime,
    int? unreadCount,
    List<String>? members,
    List<ChatMessage>? messages,
  }) {
    return ChatModel(
      id: id,
      type: type,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline,
      members: members ?? this.members,
      messages: messages ?? this.messages,
    );
  }
}

class ChatsController extends ChangeNotifier {
  ChatsController() {
    _chats = _mockChats();
  }

  List<ChatModel> _chats = [];

  List<ChatModel> get chats => _chats;

  void sendMessage(String chatId, String text) {
    if (text.trim().isEmpty) return;
    final message = ChatMessage(
      id: 'm${DateTime.now().millisecondsSinceEpoch}',
      text: text.trim(),
      senderId: 'me',
      senderName: 'You',
      senderAvatar: '',
      timestamp: _timeNow(),
      status: 'sent',
      isMe: true,
    );
    _chats = _chats
        .map(
          (chat) => chat.id == chatId
              ? chat.copyWith(
                  messages: [...chat.messages, message],
                  lastMessage: message.text,
                  lastMessageTime: 'Just now',
                )
              : chat,
        )
        .toList();
    notifyListeners();
  }

  void createGroupChat(String name, List<String> memberIds) {
    final chat = ChatModel(
      id: 'g${DateTime.now().millisecondsSinceEpoch}',
      type: ChatType.group,
      name: name,
      avatar:
          'https://uploadthingy.s3.us-west-1.amazonaws.com/mJSHS5JELgLzgsokovYapu/StudyCircle.png',
      lastMessage: 'Group created',
      lastMessageTime: 'Just now',
      unreadCount: 0,
      members: memberIds,
      messages: [],
    );
    _chats = [chat, ..._chats];
    notifyListeners();
  }

  void updateGroupName(String chatId, String name) {
    _chats = _chats
        .map((chat) => chat.id == chatId ? chat.copyWith(name: name) : chat)
        .toList();
    notifyListeners();
  }

  void updateGroupAvatar(String chatId, String avatar) {
    _chats = _chats
        .map((chat) => chat.id == chatId ? chat.copyWith(avatar: avatar) : chat)
        .toList();
    notifyListeners();
  }

  void addGroupMember(String chatId, String memberId) {
    _chats = _chats
        .map(
          (chat) => chat.id == chatId && chat.type == ChatType.group
              ? chat.copyWith(members: [...?chat.members, memberId])
              : chat,
        )
        .toList();
    notifyListeners();
  }

  void removeGroupMember(String chatId, String memberId) {
    _chats = _chats
        .map(
          (chat) => chat.id == chatId && chat.type == ChatType.group
              ? chat.copyWith(
                  members: (chat.members ?? [])
                      .where((member) => member != memberId)
                      .toList(),
                )
              : chat,
        )
        .toList();
    notifyListeners();
  }

  List<ChatModel> _mockChats() {
    final sampleMessages = [
      ChatMessage(
        id: 'm1',
        text: 'Hey! How is your Biology prep going?',
        senderId: 'sarah',
        senderName: 'Sarah Kim',
        senderAvatar:
            'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
        timestamp: '10:30 AM',
        status: 'seen',
        isMe: false,
      ),
      ChatMessage(
        id: 'm2',
        text: "It's going well! Just finished reviewing chapter 5",
        senderId: 'me',
        senderName: 'You',
        senderAvatar: '',
        timestamp: '10:32 AM',
        status: 'seen',
        isMe: true,
      ),
      ChatMessage(
        id: 'm3',
        text: 'Good luck on your exam! 💪',
        senderId: 'sarah',
        senderName: 'Sarah Kim',
        senderAvatar:
            'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
        timestamp: '10:35 AM',
        status: 'delivered',
        isMe: false,
      ),
    ];

    return [
      ChatModel(
        id: '1',
        type: ChatType.individual,
        name: 'Sarah Kim',
        avatar:
            'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
        lastMessage: 'Good luck on your exam! 💪',
        lastMessageTime: '2m ago',
        unreadCount: 2,
        isOnline: true,
        messages: sampleMessages,
      ),
      ChatModel(
        id: '2',
        type: ChatType.individual,
        name: 'Michael Chen',
        avatar:
            'https://uploadthingy.s3.us-west-1.amazonaws.com/88MCGtcs2T61u8Quodi7WG/Gemini_Generated_Image_xp388oxp388oxp38.png',
        lastMessage: 'Want to study together tomorrow?',
        lastMessageTime: '1h ago',
        unreadCount: 0,
        isOnline: true,
        messages: sampleMessages.sublist(0, 3),
      ),
      ChatModel(
        id: '3',
        type: ChatType.group,
        name: 'Biology Study Group',
        avatar:
            'https://uploadthingy.s3.us-west-1.amazonaws.com/mJSHS5JELgLzgsokovYapu/StudyCircle.png',
        lastMessage: 'Emily: See you all at 3pm!',
        lastMessageTime: '3h ago',
        unreadCount: 5,
        members: ['sarah', 'michael', 'emily', 'david'],
        messages: sampleMessages,
      ),
    ];
  }

  String _timeNow() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final suffix = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }
}

class ChatsProvider extends InheritedNotifier<ChatsController> {
  const ChatsProvider({
    super.key,
    required ChatsController controller,
    required super.child,
  }) : super(notifier: controller);

  static ChatsController of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<ChatsProvider>();
    assert(provider != null, 'ChatsProvider not found');
    return provider!.notifier!;
  }

  @override
  bool updateShouldNotify(
    covariant InheritedNotifier<ChatsController> oldWidget,
  ) {
    return notifier != oldWidget.notifier;
  }
}
