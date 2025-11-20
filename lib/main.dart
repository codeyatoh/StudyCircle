import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final profile = await _loadStoredProfile();
  runApp(StudyCircleApp(initialProfile: profile));
}

Future<OnboardingProfile?> _loadStoredProfile() async {
  final prefs = await SharedPreferences.getInstance();
  final avatar = prefs.getString('userProfileAvatar');
  final nickname = prefs.getString('userProfileNickname');
  final gender = prefs.getString('userProfileGender');
  final bio = prefs.getString('userProfileBio');
  final hasData =
      (avatar != null && avatar.isNotEmpty) ||
      (nickname != null && nickname.isNotEmpty) ||
      (gender != null && gender.isNotEmpty) ||
      (bio != null && bio.isNotEmpty);
  if (!hasData) return null;
  return OnboardingProfile(
    avatar: avatar,
    nickname: nickname ?? '',
    gender: gender ?? '',
    bio: bio ?? '',
  );
}
