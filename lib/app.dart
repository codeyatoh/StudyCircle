import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'components/contexts/auth_context.dart' as auth_ctx;
import 'components/contexts/chat_context.dart' as chat_ctx;
import 'components/contexts/friends_context.dart' as friends_ctx;
import 'components/contexts/notes_context.dart' as notes_ctx;
import 'components/contexts/notifications_context.dart' as notifications_ctx;
import 'components/contexts/tasks_context.dart' as tasks_ctx;
import 'components/contexts/timers_context.dart' as timers_ctx;
import 'components/pages/chats.dart' as chats_page;
import 'components/pages/friends.dart' as friends_page;
import 'components/pages/group_chat.dart' as group_chat_page;
import 'components/pages/group_details.dart' as group_details_page;
import 'components/pages/home.dart' as home_page;
import 'components/pages/individual_chat.dart' as individual_chat_page;
import 'components/pages/login.dart' as login_page;
import 'components/pages/my_page.dart' as my_page;
import 'components/pages/notifications.dart' as notifications_page;
import 'components/pages/onboarding.dart' as onboarding_page;
import 'components/pages/other_user_profile.dart' as other_profile_page;
import 'components/pages/settings.dart' as settings_page;
import 'components/pages/signup.dart' as signup_page;
import 'components/pages/splash_screen.dart' as splash_page;
import 'components/pages/study_room.dart' as study_room_page;
import 'components/pages/subject_room.dart' as subject_room_page;
import 'components/pages/user_info.dart' as user_info_page;
import 'components/pages/notes.dart' as notes_page;

class StudyCircleApp extends StatefulWidget {
  const StudyCircleApp({super.key, this.initialProfile});

  final OnboardingProfile? initialProfile;

  @override
  State<StudyCircleApp> createState() => _StudyCircleAppState();
}

class _StudyCircleAppState extends State<StudyCircleApp> {
  late final auth_ctx.AuthController _authController;
  late final timers_ctx.TimersController _timersController;
  late final friends_ctx.FriendsController _friendsController;
  late final tasks_ctx.TasksController _tasksController;
  late final chat_ctx.ChatsController _chatsController;
  late final notifications_ctx.NotificationsController _notificationsController;
  late final notes_ctx.NotesController _notesController;
  late final AppDataMapper _mapper;

  @override
  void initState() {
    super.initState();
    _authController = auth_ctx.AuthController();
    _timersController = timers_ctx.TimersController();
    _friendsController = friends_ctx.FriendsController();
    _tasksController = tasks_ctx.TasksController();
    _chatsController = chat_ctx.ChatsController();
    _notificationsController = notifications_ctx.NotificationsController();
    _notesController = notes_ctx.NotesController();
    _mapper = AppDataMapper(
      auth: _authController,
      timers: _timersController,
      friends: _friendsController,
      tasks: _tasksController,
      chats: _chatsController,
      notifications: _notificationsController,
      notes: _notesController,
      initialProfile: widget.initialProfile,
    );
  }

  @override
  void dispose() {
    _authController.dispose();
    _timersController.dispose();
    _friendsController.dispose();
    _tasksController.dispose();
    _chatsController.dispose();
    _notificationsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF6FAFA),
      textTheme: GoogleFonts.poppinsTextTheme(),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF5EADAF),
        brightness: Brightness.light,
      ),
    );

    return auth_ctx.AuthProvider(
      controller: _authController,
      child: timers_ctx.TimersProvider(
        controller: _timersController,
        child: friends_ctx.FriendsProvider(
          controller: _friendsController,
          child: tasks_ctx.TasksProvider(
            controller: _tasksController,
            child: chat_ctx.ChatsProvider(
              controller: _chatsController,
              child: notifications_ctx.NotificationsProvider(
                controller: _notificationsController,
                child: notes_ctx.NotesProvider(
                  controller: _notesController,
                  child: MaterialApp(
                    debugShowCheckedModeBanner: false,
                    title: 'StudyCircle',
                    theme: theme,
                    initialRoute: '/',
                    onGenerateRoute: (settings) =>
                        _handleRoute(settings, _mapper),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Route<dynamic> _handleRoute(RouteSettings settings, AppDataMapper mapper) {
    switch (settings.name) {
      case '/':
        return _buildRoute(settings, const SplashRoute());
      case '/login':
        return _buildRoute(settings, LoginRoute(mapper: mapper));
      case '/signup':
        return _buildRoute(settings, SignupRoute(mapper: mapper));
      case '/onboarding':
        return _buildRoute(settings, OnboardingRoute(mapper: mapper));
      case '/home':
        return _buildRoute(settings, HomeRoute(mapper: mapper));
      case '/studyroom':
        return _buildRoute(settings, StudyRoomRoute(mapper: mapper));
      case '/friends':
        return _buildRoute(settings, FriendsRoute(mapper: mapper));
      case '/mypage':
        return _buildRoute(settings, MyPageRoute(mapper: mapper));
      case '/chats':
        return _buildRoute(settings, ChatsRoute(mapper: mapper));
      case '/notifications':
        return _buildRoute(settings, NotificationsRoute(mapper: mapper));
      case '/notes':
        return _buildRoute(settings, NotesRoute(mapper: mapper));
      case '/settings':
        return _buildRoute(settings, const SettingsRoute());
      default:
        return _buildRoute(settings, HomeRoute(mapper: mapper));
    }
  }

  Route<dynamic> _buildRoute(RouteSettings settings, Widget child) {
    return MaterialPageRoute(settings: settings, builder: (_) => child);
  }
}

class SplashRoute extends StatelessWidget {
  const SplashRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return splash_page.SplashScreen(
      onFinished: () => Navigator.pushReplacementNamed(context, '/login'),
    );
  }
}

class LoginRoute extends StatelessWidget {
  const LoginRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return login_page.LoginPage(
      onLogin: () async {
        await mapper.auth.login('christine@studycircle.app', 'password');
        // ignore: use_build_context_synchronously
        Navigator.pushReplacementNamed(context, '/onboarding');
      },
      onSignup: () => Navigator.pushReplacementNamed(context, '/signup'),
      onForgot: (email) => mapper.auth.forgotPassword(email),
    );
  }
}

class SignupRoute extends StatelessWidget {
  const SignupRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return signup_page.SignupPage(
      onSignup: () async {
        await mapper.auth.signup(
          'Christine Joy Esuan',
          'christine@study.app',
          'password',
        );
        // ignore: use_build_context_synchronously
        Navigator.pushReplacementNamed(context, '/onboarding');
      },
      onLogin: () => Navigator.pushReplacementNamed(context, '/login'),
    );
  }
}

class OnboardingRoute extends StatelessWidget {
  const OnboardingRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return onboarding_page.OnboardingPage(
      onComplete: (profile) {
        mapper.saveOnboardingProfile(
          OnboardingProfile(
            avatar: profile.avatar,
            nickname: profile.nickname,
            gender: profile.gender,
            bio: profile.bio,
          ),
        );
        mapper.completeOnboarding();
        Navigator.pushReplacementNamed(context, '/home');
      },
    );
  }
}

class HomeRoute extends StatelessWidget {
  const HomeRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return home_page.HomePage(
      currentUserAvatar: mapper.currentUserAvatar,
      currentUserInitials: mapper.currentUserInitials,
      onlineFriends: mapper.homeOnlineFriends,
      allUsers: mapper.homeAllUsers,
      initialSessions: mapper.homeSessions,
      unreadNotifications: mapper.notifications.unreadCount,
      onOpenChats: () => Navigator.pushNamed(context, '/chats'),
      onOpenNotifications: () => Navigator.pushNamed(context, '/notifications'),
      onOpenSettings: () => Navigator.pushNamed(context, '/settings'),
      onViewProfile: (user) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OtherUserProfileRoute(mapper: mapper, userId: user.id),
        ),
      ),
    );
  }
}

class StudyRoomRoute extends StatelessWidget {
  const StudyRoomRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return study_room_page.StudyRoomPage(
      timers: mapper.studyTimers,
      friends: mapper.studyFriends,
      onOpenTimer: (timer) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SubjectRoomRoute(mapper: mapper, timer: timer),
          ),
        );
      },
    );
  }
}

class SubjectRoomRoute extends StatelessWidget {
  const SubjectRoomRoute({
    super.key,
    required this.mapper,
    required this.timer,
  });

  final AppDataMapper mapper;
  final study_room_page.StudyTimerModel timer;

  @override
  Widget build(BuildContext context) {
    return subject_room_page.SubjectRoomPage(
      subject: timer.subject,
      timerLabel: '${timer.subject} Session',
      participants: mapper.subjectRoomParticipants,
      isHost: timer.isHost,
      onBack: () => Navigator.pop(context),
    );
  }
}

class FriendsRoute extends StatelessWidget {
  const FriendsRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return friends_page.FriendsPage(
      friends: mapper.friendsPageFriends,
      onViewProfile: (friend) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OtherUserProfileRoute(mapper: mapper, userId: friend.id),
        ),
      ),
    );
  }
}

class MyPageRoute extends StatelessWidget {
  const MyPageRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return my_page.MyPage(
      displayName: mapper.currentUserName,
      avatarUrl: mapper.currentUserAvatar,
      bio: mapper.currentUserBio,
      friendCount: mapper.homeAllUsers.length,
      onlineFriends: mapper.homeOnlineFriends.length,
      currentStreak: mapper.currentStreak,
      totalStudyMinutes: mapper.totalStudyMinutes,
      tasks: mapper.myPageTasks,
      myPosts: mapper.myPosts,
      sharedPosts: mapper.sharedPosts,
      currentChallenge: mapper.currentChallenge,
    );
  }
}

class ChatsRoute extends StatelessWidget {
  const ChatsRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return chats_page.ChatsPage(
      chats: mapper.chatSummaries,
      friends: mapper.chatFriends,
      onChatSelected: (chat) {
        if (chat.type == chats_page.ChatType.group) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GroupChatRoute(mapper: mapper, chatId: chat.id),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  IndividualChatRoute(mapper: mapper, chatId: chat.id),
            ),
          );
        }
      },
      onCreateChat: (name, members) => mapper.createGroupChat(name, members),
    );
  }
}

class IndividualChatRoute extends StatelessWidget {
  const IndividualChatRoute({
    super.key,
    required this.mapper,
    required this.chatId,
  });

  final AppDataMapper mapper;
  final String chatId;

  @override
  Widget build(BuildContext context) {
    final chat = mapper.individualChatById(chatId);
    return individual_chat_page.IndividualChatPage(
      chatId: chat.id,
      chatName: chat.name,
      chatAvatar: chat.avatar,
      isOnline: chat.isOnline,
      initialMessages: mapper.directMessages(chatId),
      onBack: () => Navigator.pop(context),
      onOpenInfo: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserInfoRoute(
            mapper: mapper,
            friendId: mapper.friendIdFromChat(chatId),
          ),
        ),
      ),
      onSendMessage: mapper.sendMessage,
    );
  }
}

class GroupChatRoute extends StatelessWidget {
  const GroupChatRoute({super.key, required this.mapper, required this.chatId});

  final AppDataMapper mapper;
  final String chatId;

  @override
  Widget build(BuildContext context) {
    final chat = mapper.groupChatById(chatId);
    return group_chat_page.GroupChatPage(
      chatId: chat.id,
      chatName: chat.name,
      chatAvatar: chat.avatar,
      memberCount: chat.members?.length ?? 0,
      initialMessages: mapper.groupMessages(chatId),
      onBack: () => Navigator.pop(context),
      onOpenDetails: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GroupDetailsRoute(mapper: mapper, chatId: chatId),
        ),
      ),
      onSendMessage: mapper.sendMessage,
    );
  }
}

class GroupDetailsRoute extends StatelessWidget {
  const GroupDetailsRoute({
    super.key,
    required this.mapper,
    required this.chatId,
  });

  final AppDataMapper mapper;
  final String chatId;

  @override
  Widget build(BuildContext context) {
    final chat = mapper.groupChatById(chatId);
    return group_details_page.GroupDetailsPage(
      groupId: chat.id,
      groupName: chat.name,
      groupAvatarUrl: chat.avatar,
      members: mapper.groupMembers(chat),
      availableUsers: mapper.availableUsersForGroup(chat),
      onBack: () => Navigator.pop(context),
      onRename: (name) => mapper.renameGroup(chatId, name),
      onChangeAvatar: () => mapper.changeGroupAvatar(chatId),
      onAddMembers: (ids) => mapper.addGroupMembers(chatId, ids),
      onRemoveMember: (memberId) => mapper.removeGroupMember(chatId, memberId),
    );
  }
}

class UserInfoRoute extends StatelessWidget {
  const UserInfoRoute({
    super.key,
    required this.mapper,
    required this.friendId,
  });

  final AppDataMapper mapper;
  final String friendId;

  @override
  Widget build(BuildContext context) {
    return user_info_page.UserInfoPage(
      user: mapper.userInfo(friendId),
      onBack: () => Navigator.pop(context),
    );
  }
}

class SettingsRoute extends StatelessWidget {
  const SettingsRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return settings_page.SettingsPage(
      onOptionSelected: (option) {
        if (option.path != null) {
          Navigator.pushNamed(context, option.path!);
        }
      },
      onLogout: () => Navigator.pushReplacementNamed(context, '/login'),
    );
  }
}

class NotificationsRoute extends StatelessWidget {
  const NotificationsRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return notifications_page.NotificationsPage(
      notifications: mapper.notificationsList,
    );
  }
}

class NotesRoute extends StatelessWidget {
  const NotesRoute({super.key, required this.mapper});

  final AppDataMapper mapper;

  @override
  Widget build(BuildContext context) {
    return notes_page.NotesPage(
      notes: mapper.notesPageNotes,
      groups: mapper.noteGroups,
    );
  }
}

class OtherUserProfileRoute extends StatelessWidget {
  const OtherUserProfileRoute({
    super.key,
    required this.mapper,
    required this.userId,
  });

  final AppDataMapper mapper;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return other_profile_page.OtherUserProfilePage(
      name: mapper.friendById(userId).name,
      avatarUrl: mapper.friendById(userId).avatar,
      posts: mapper.otherUserPosts,
      completedTasks: mapper.completedTasks,
      onBack: () => Navigator.pop(context),
    );
  }
}

class AppDataMapper {
  AppDataMapper({
    required this.auth,
    required this.timers,
    required this.friends,
    required this.tasks,
    required this.chats,
    required this.notifications,
    required this.notes,
    OnboardingProfile? initialProfile,
  }) : _profile = initialProfile;

  final auth_ctx.AuthController auth;
  final timers_ctx.TimersController timers;
  final friends_ctx.FriendsController friends;
  final tasks_ctx.TasksController tasks;
  final chat_ctx.ChatsController chats;
  final notifications_ctx.NotificationsController notifications;
  final notes_ctx.NotesController notes;
  OnboardingProfile? _profile;

  String? get currentUserAvatar {
    final avatar = _profile?.avatar;
    if (avatar != null && avatar.isNotEmpty) {
      return avatar;
    }
    return null;
  }

  String get currentUserName {
    if (_profile != null && _profile!.nickname.isNotEmpty) {
      return _profile!.nickname;
    }
    return auth.currentUser?.name ?? 'Christine Joy Esuan';
  }

  String get currentUserInitials {
    final name = currentUserName.trim();
    final parts = name.split(' ');
    return parts.take(2).map((word) => word[0]).join().toUpperCase();
  }

  String? get currentUserBio {
    final bio = _profile?.bio;
    if (bio != null && bio.isNotEmpty) {
      return bio;
    }
    return null;
  }

  int get currentStreak => 7;
  int get totalStudyMinutes => 8 * 60 + 45;

  List<home_page.HomeUserSummary> get homeOnlineFriends =>
      friends.friends.map(_mapHomeUser).where((u) => u.isStudying).toList();

  List<home_page.HomeUserSummary> get homeAllUsers =>
      friends.allUsers.map(_mapHomeUser).toList();

  List<home_page.HomeUserSummary> get homeRecommended => friends.allUsers
      .where((user) => !user.isFriend)
      .map(_mapHomeUser)
      .toList();

  List<home_page.StudySessionModel> get homeSessions => _sampleSessions;

  List<friends_page.FriendModel> get friendsPageFriends =>
      friends.friends.map(_mapFriend).toList();

  List<study_room_page.StudyFriend> get studyFriends => friends.friends
      .map(
        (friend) => study_room_page.StudyFriend(
          id: friend.id,
          name: friend.name,
          avatarUrl: friend.avatar,
          isOnline: friend.isOnline,
          currentSubject: friend.currentSubject,
        ),
      )
      .toList();

  List<study_room_page.StudyTimerModel> get studyTimers => timers.timers
      .map(
        (timer) => study_room_page.StudyTimerModel(
          id: timer.id,
          subject: timer.subject,
          color: timer.color,
          category: timer.category.name,
          scheduleDays: timer.schedule?.days ?? const [],
          scheduleTime: timer.schedule?.time ?? '7:00 PM',
          description: timer.description,
          totalMinutes: timer.totalTime ~/ 60,
          isHost: timer.isHost,
          assignedFriends: studyFriends.take(3).toList(),
        ),
      )
      .toList();

  List<my_page.TaskModel> get myPageTasks => tasks.tasks
      .map(
        (task) => my_page.TaskModel(
          id: task.id,
          title: task.title,
          subject: task.subject,
          dueDate: task.dueDate,
          priority: _mapPriority(task.priority),
          status: task.status == tasks_ctx.TaskStatus.completed
              ? my_page.TaskStatus.completed
              : my_page.TaskStatus.pending,
        ),
      )
      .toList();

  List<my_page.PostModel> get myPosts => _myPosts;
  List<my_page.PostModel> get sharedPosts => _sharedPosts;
  my_page.PostModel? get currentChallenge => _challengePost;

  List<chats_page.ChatSummary> get chatSummaries =>
      chats.chats.map(_mapChat).toList();

  List<chats_page.FriendSummary> get chatFriends => friends.friends
      .map(
        (friend) => chats_page.FriendSummary(
          id: friend.id,
          name: friend.name,
          avatarUrl: friend.avatar,
          isOnline: friend.isOnline,
        ),
      )
      .toList();

  List<notifications_page.NotificationModel> get notificationsList =>
      notifications.notifications
          .map(
            (notification) => notifications_page.NotificationModel(
              id: notification.id,
              type: _mapNotificationType(notification.type),
              fromUser: notifications_page.NotificationUser(
                name: notification.fromUser.name,
                avatarUrl: notification.fromUser.avatar,
              ),
              message: notification.message,
              timestamp: notification.timestamp,
              isRead: notification.isRead,
            ),
          )
          .toList();

  List<subject_room_page.RoomParticipant> get subjectRoomParticipants => friends
      .allUsers
      .take(6)
      .map(
        (friend) => subject_room_page.RoomParticipant(
          id: friend.id,
          name: friend.name,
          avatarUrl: friend.avatar,
          isOnStage: friend.isStudying,
          hasRequestedStage: !friend.isStudying && friend.isOnline,
          isCameraOn: friend.isStudying,
          isMicOn: friend.isStudying,
        ),
      )
      .toList();

  List<other_profile_page.OtherUserPost> get otherUserPosts => _otherUserPosts;

  List<other_profile_page.CompletedTask> get completedTasks => _completedTasks;

  List<notes_page.StudyGroup> get noteGroups => _noteGroups;

  List<notes_page.NoteModel> get notesPageNotes =>
      notes.notes.map(_mapNote).toList();

  friends_ctx.FriendModel friendById(String id) =>
      friends.allUsers.firstWhere((friend) => friend.id == id);

  home_page.HomeUserSummary _mapHomeUser(friends_ctx.FriendModel friend) {
    return home_page.HomeUserSummary(
      id: friend.id,
      name: friend.name,
      avatarUrl: friend.avatar,
      isOnline: friend.isOnline,
      isStudying: friend.isStudying,
      currentSubject: friend.currentSubject,
      studyTimeMinutes: friend.studyTime,
      isFriend: friend.isFriend,
    );
  }

  friends_page.FriendModel _mapFriend(friends_ctx.FriendModel friend) {
    return friends_page.FriendModel(
      id: friend.id,
      name: friend.name,
      avatarUrl: friend.avatar,
      isOnline: friend.isOnline,
      isStudying: friend.isStudying,
      currentSubject: friend.currentSubject,
      studyTimeMinutes: friend.studyTime,
    );
  }

  my_page.TaskPriority _mapPriority(tasks_ctx.TaskPriority priority) {
    switch (priority) {
      case tasks_ctx.TaskPriority.low:
        return my_page.TaskPriority.low;
      case tasks_ctx.TaskPriority.medium:
        return my_page.TaskPriority.medium;
      case tasks_ctx.TaskPriority.high:
        return my_page.TaskPriority.high;
    }
  }

  notifications_page.NotificationType _mapNotificationType(
    notifications_ctx.NotificationType type,
  ) {
    switch (type) {
      case notifications_ctx.NotificationType.friendRequest:
        return notifications_page.NotificationType.friendRequest;
      case notifications_ctx.NotificationType.nudge:
        return notifications_page.NotificationType.nudge;
      case notifications_ctx.NotificationType.heart:
        return notifications_page.NotificationType.heart;
      case notifications_ctx.NotificationType.star:
        return notifications_page.NotificationType.star;
      case notifications_ctx.NotificationType.comment:
        return notifications_page.NotificationType.comment;
      case notifications_ctx.NotificationType.quoteShare:
        return notifications_page.NotificationType.quoteShare;
      case notifications_ctx.NotificationType.share:
        return notifications_page.NotificationType.share;
    }
  }

  chats_page.ChatSummary _mapChat(chat_ctx.ChatModel chat) {
    return chats_page.ChatSummary(
      id: chat.id,
      name: chat.name,
      type: chat.type == chat_ctx.ChatType.group
          ? chats_page.ChatType.group
          : chats_page.ChatType.individual,
      lastMessage: chat.lastMessage,
      lastMessageTime: chat.lastMessageTime,
      unreadCount: chat.unreadCount,
      messages: chat.messages
          .map(
            (message) => chats_page.ChatMessage(
              id: message.id,
              senderName: message.senderName,
              text: message.text,
              timestamp: message.timestamp,
              status: message.status,
              isMe: message.isMe,
            ),
          )
          .toList(),
      avatarUrl: chat.avatar,
      isOnline: chat.isOnline,
    );
  }

  void completeOnboarding() {}

  void createGroupChat(String name, List<String> members) {
    chats.createGroupChat(name, members);
  }

  void sendMessage(String chatId, String text) {
    chats.sendMessage(chatId, text);
  }

  chat_ctx.ChatModel individualChatById(String chatId) =>
      chats.chats.firstWhere(
        (chat) =>
            chat.id == chatId && chat.type == chat_ctx.ChatType.individual,
      );

  chat_ctx.ChatModel groupChatById(String chatId) => chats.chats.firstWhere(
    (chat) => chat.id == chatId && chat.type == chat_ctx.ChatType.group,
  );

  List<individual_chat_page.DirectChatMessage> directMessages(String chatId) {
    final chat = individualChatById(chatId);
    return chat.messages
        .map(
          (message) => individual_chat_page.DirectChatMessage(
            id: message.id,
            text: message.text,
            timestamp: message.timestamp,
            isMe: message.isMe,
            status: message.status,
            senderAvatar: message.senderAvatar,
          ),
        )
        .toList();
  }

  List<group_chat_page.GroupChatMessage> groupMessages(String chatId) {
    final chat = groupChatById(chatId);
    return chat.messages
        .map(
          (message) => group_chat_page.GroupChatMessage(
            id: message.id,
            senderName: message.senderName,
            senderAvatar: message.senderAvatar,
            text: message.text,
            timestamp: message.timestamp,
            isMe: message.isMe,
            status: message.status,
          ),
        )
        .toList();
  }

  List<group_details_page.GroupMember> groupMembers(chat_ctx.ChatModel chat) {
    final memberIds = chat.members ?? const [];
    return memberIds
        .map((id) => friendById(id))
        .map(
          (friend) => group_details_page.GroupMember(
            id: friend.id,
            name: friend.name,
            avatarUrl: friend.avatar,
            isOnline: friend.isOnline,
          ),
        )
        .toList();
  }

  List<group_details_page.GroupMember> availableUsersForGroup(
    chat_ctx.ChatModel chat,
  ) {
    final memberIds = chat.members ?? const [];
    return friends.allUsers
        .where((friend) => !memberIds.contains(friend.id))
        .map(
          (friend) => group_details_page.GroupMember(
            id: friend.id,
            name: friend.name,
            avatarUrl: friend.avatar,
            isOnline: friend.isOnline,
          ),
        )
        .toList();
  }

  void renameGroup(String chatId, String name) {
    chats.updateGroupName(chatId, name);
  }

  void changeGroupAvatar(String chatId) {
    final chat = groupChatById(chatId);
    chats.updateGroupAvatar(chatId, chat.avatar);
  }

  void addGroupMembers(String chatId, List<String> memberIds) {
    for (final id in memberIds) {
      chats.addGroupMember(chatId, id);
    }
  }

  void removeGroupMember(String chatId, String memberId) {
    chats.removeGroupMember(chatId, memberId);
  }

  user_info_page.UserInfoDetails userInfo(String friendId) {
    final friend = friendById(friendId);
    return user_info_page.UserInfoDetails(
      name: friend.name,
      avatarUrl: friend.avatar,
      isOnline: friend.isOnline,
      isStudying: friend.isStudying,
      currentSubject: friend.currentSubject,
      studyTimeMinutes: friend.studyTime,
      mutualSubjects: const ['Biology', 'Mathematics'],
    );
  }

  String friendIdFromChat(String chatId) {
    final chat = individualChatById(chatId);
    return friends.friends
        .firstWhere(
          (friend) => friend.name == chat.name,
          orElse: () => friends.friends.first,
        )
        .id;
  }

  notes_page.NoteModel _mapNote(notes_ctx.NoteModel note) {
    final group = noteGroups.firstWhere(
      (g) => g.id == note.groupId,
      orElse: () => noteGroups.first,
    );
    return notes_page.NoteModel(
      id: note.id,
      title: note.title,
      content: note.content,
      group: group,
      createdBy: note.createdBy,
      updatedAt: note.updatedAt,
      isArchived: note.isArchived,
    );
  }

  static const List<home_page.StudySessionModel> _sampleSessions = [
    home_page.StudySessionModel(
      id: '1',
      userName: 'Sarah Kim',
      userAvatar:
          'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
      status: 'Studying',
      goal:
          "Focused study session for upcoming Biology exam! 🧬 Let's ace this!",
      type: home_page.StudySessionType.post,
      subject: 'Biology',
      hours: 2.5,
      timestamp: '2 hours ago',
      likes: 12,
      isLiked: false,
      isStarred: false,
      commentsCount: 2,
    ),
    home_page.StudySessionModel(
      id: '2',
      userName: 'Michael Chen',
      userAvatar:
          'https://uploadthingy.s3.us-west-1.amazonaws.com/88MCGtcs2T61u8Quodi7WG/Gemini_Generated_Image_xp388oxp388oxp38.png',
      status: 'Studying',
      goal: '7-Day Math Challenge: 25min/day average 📊',
      type: home_page.StudySessionType.challenge,
      subjects: [
        home_page.SubjectHoursModel(subject: 'Mathematics', hours: 3.5),
        home_page.SubjectHoursModel(subject: 'Physics', hours: 2.0),
        home_page.SubjectHoursModel(subject: 'Chemistry', hours: 1.5),
        home_page.SubjectHoursModel(subject: 'Computer Science', hours: 1.0),
      ],
      progress: 68,
      dateRange: 'Feb 8 - Feb 14',
      timestamp: '5 hours ago',
      likes: 24,
      isLiked: true,
      isStarred: false,
      commentsCount: 0,
    ),
  ];

  static final my_page.PostModel _challengePost = my_page.PostModel(
    id: 'challenge',
    type: my_page.PostType.challenge,
    goal: '7-Day Math Challenge: 25min/day average 📊',
    subjects: const [
      my_page.SubjectHoursModel(subject: 'Mathematics', hours: 3.5),
      my_page.SubjectHoursModel(subject: 'Physics', hours: 2.0),
      my_page.SubjectHoursModel(subject: 'Chemistry', hours: 1.5),
    ],
    progress: 68,
    dateRange: 'Feb 8 - Feb 14',
    timestamp: '2 days ago',
    likes: 24,
    isLiked: true,
    isStarred: false,
    comments: 5,
  );

  static final List<my_page.PostModel> _myPosts = [
    _challengePost,
    my_page.PostModel(
      id: 'post1',
      type: my_page.PostType.post,
      goal:
          "Focused study session for upcoming Biology exam! 🧬 Let's ace this!",
      subject: 'Biology',
      hours: 2.5,
      timestamp: '5 days ago',
      likes: 12,
      isLiked: false,
      isStarred: true,
      comments: 3,
    ),
  ];

  static final List<my_page.PostModel> _sharedPosts = [
    my_page.PostModel(
      id: 'shared1',
      type: my_page.PostType.quoteShared,
      goal: '',
      timestamp: '3 days ago',
      likes: 8,
      isLiked: false,
      isStarred: false,
      comments: 2,
      isShared: true,
      sharedComment:
          "This is so inspiring! I'm doing the same challenge this week 💪",
      originalPost: my_page.PostModel(
        id: 'original1',
        type: my_page.PostType.post,
        goal: 'Focused study session for upcoming Biology exam! 🧬',
        subject: 'Biology',
        hours: 2.5,
        timestamp: '1 week ago',
        likes: 0,
        isLiked: false,
        isStarred: false,
        comments: 0,
      ),
    ),
  ];

  static final List<other_profile_page.OtherUserPost> _otherUserPosts = [
    other_profile_page.OtherUserPost(
      id: '1',
      type: 'post',
      goal:
          "Focused study session for upcoming Biology exam! 🧬 Let's ace this!",
      timestamp: '2 days ago',
      likes: 12,
      comments: 3,
      subject: 'Biology',
      hours: 2.5,
    ),
  ];

  static final List<other_profile_page.CompletedTask> _completedTasks = [
    other_profile_page.CompletedTask(
      id: '1',
      title: 'Review Chapter 5',
      subject: 'Biology',
      completedAt: 'Today',
    ),
  ];

  static const List<notes_page.StudyGroup> _noteGroups = [
    notes_page.StudyGroup(id: '1', name: 'General'),
    notes_page.StudyGroup(id: '2', name: 'History'),
    notes_page.StudyGroup(id: '3', name: 'Chemistry'),
  ];

  void saveOnboardingProfile(OnboardingProfile profile) {
    _profile = profile;
  }

  OnboardingProfile? get onboardingProfile => _profile;
}

class OnboardingProfile {
  const OnboardingProfile({
    required this.avatar,
    required this.nickname,
    required this.gender,
    required this.bio,
  });

  final String? avatar;
  final String nickname;
  final String gender;
  final String bio;
}
