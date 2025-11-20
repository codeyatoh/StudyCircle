import 'package:flutter/material.dart';

class FriendModel {
  const FriendModel({
    required this.id,
    required this.name,
    this.avatar,
    required this.isOnline,
    required this.isStudying,
    this.currentSubject,
    this.studyTime,
    this.isFriend = true,
  });

  final String id;
  final String name;
  final String? avatar;
  final bool isOnline;
  final bool isStudying;
  final String? currentSubject;
  final int? studyTime;
  final bool isFriend;
}

class FriendsController extends ChangeNotifier {
  FriendsController() {
    _friends = _defaultFriends;
    _allUsers = [..._defaultFriends, ..._additionalUsers];
  }

  late final List<FriendModel> _friends;
  late final List<FriendModel> _allUsers;

  List<FriendModel> get friends => _friends;
  List<FriendModel> get allUsers => _allUsers;

  List<FriendModel> getStudyingFriends() =>
      _friends.where((friend) => friend.isStudying).toList();

  List<FriendModel> getFriendsBySubject(String subject) => _friends
      .where((friend) => friend.isStudying && friend.currentSubject == subject)
      .toList();
}

class FriendsProvider extends InheritedNotifier<FriendsController> {
  const FriendsProvider({
    super.key,
    required FriendsController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static FriendsController of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<FriendsProvider>();
    assert(provider != null, 'FriendsProvider not found');
    return provider!.notifier!;
  }

  @override
  bool updateShouldNotify(covariant InheritedNotifier<FriendsController> old) {
    return notifier != old.notifier;
  }
}

const _defaultFriends = [
  FriendModel(
    id: '1',
    name: 'Sarah Kim',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Biology',
    studyTime: 45,
  ),
  FriendModel(
    id: '2',
    name: 'Michael Chen',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/88MCGtcs2T61u8Quodi7WG/Gemini_Generated_Image_xp388oxp388oxp38.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Biology',
    studyTime: 60,
  ),
  FriendModel(
    id: '3',
    name: 'Emily Rodriguez',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/9YzBuQ4XLZaR3FqJqCw6nL/Gemini_Generated_Image_prlrp7prlrp7prlr.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Biology',
    studyTime: 30,
  ),
  FriendModel(
    id: '4',
    name: 'James Wilson',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/iwukYwGmawUS93v5Vu6ngz/Gemini_Generated_Image_i1iu4yi1iu4yi1iu.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Biology',
    studyTime: 75,
  ),
  FriendModel(
    id: '5',
    name: 'Olivia Martinez',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/fmuTQZWfAoMNtUk8YV7NoE/Gemini_Generated_Image_l88s2el88s2el88s.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Biology',
    studyTime: 50,
  ),
  FriendModel(
    id: '6',
    name: 'David Lee',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/3EuciX9fDu1cb5oN41nyVK/Gemini_Generated_Image_27373y27373y2737.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Mathematics',
    studyTime: 120,
  ),
  FriendModel(
    id: '7',
    name: 'Sophia Anderson',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/wT4xpfUqoi6WTpNPBxwB4d/Gemini_Generated_Image_7hayxb7hayxb7hay.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Mathematics',
    studyTime: 90,
  ),
  FriendModel(
    id: '8',
    name: 'Jessica Park',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/k7LkK5M6U7LbXo4fHXavcr/Gemini_Generated_Image_l7lrnzl7lrnzl7lr.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'History',
    studyTime: 40,
  ),
  FriendModel(
    id: '9',
    name: 'Emma Wilson',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/7UuHLCGburA6EXBkpBGcdB/Gemini_Generated_Image_8m0abv8m0abv8m0a.png',
    isOnline: true,
    isStudying: false,
  ),
  FriendModel(
    id: '10',
    name: 'Alex Johnson',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/jAGM5sR6pevREFVPbutMAS/Gemini_Generated_Image_auahxauahxauahxa.png',
    isOnline: false,
    isStudying: false,
  ),
];

const _additionalUsers = [
  FriendModel(
    id: '11',
    name: 'Daniel Martinez',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Physics',
    studyTime: 35,
    isFriend: false,
  ),
  FriendModel(
    id: '12',
    name: 'Isabella Garcia',
    avatar:
        'https://uploadthingy.s3.us-west-1.amazonaws.com/9YzBuQ4XLZaR3FqJqCw6nL/Gemini_Generated_Image_prlrp7prlrp7prlr.png',
    isOnline: true,
    isStudying: true,
    currentSubject: 'Chemistry',
    studyTime: 55,
    isFriend: false,
  ),
];
