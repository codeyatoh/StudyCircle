import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  const AuthUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email};

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
  );
}

class AuthController extends ChangeNotifier {
  AuthController() {
    _restoreUser();
  }

  AuthUser? _currentUser;
  bool _loading = true;

  AuthUser? get currentUser => _currentUser;
  bool get loading => _loading;
  bool get isAuthenticated => _currentUser != null;

  static const _storageKey = 'studyCircleUser';

  Future<void> _restoreUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        _currentUser = AuthUser.fromJson(jsonDecode(raw));
      } catch (_) {
        await prefs.remove(_storageKey);
      }
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _loading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final user = AuthUser(id: '1', name: 'Christine Joy Esuan', email: email);
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(user.toJson()));
    _loading = false;
    notifyListeners();
  }

  Future<void> signup(String name, String email, String password) async {
    _loading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final user = AuthUser(
      id: '1',
      name: name.isEmpty ? 'Christine Joy Esuan' : name,
      email: email,
    );
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(user.toJson()));
    _loading = false;
    notifyListeners();
  }

  Future<void> forgotPassword(String email) async {
    _loading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(seconds: 1));
    _loading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    notifyListeners();
  }
}

class AuthProvider extends InheritedNotifier<AuthController> {
  const AuthProvider({
    super.key,
    required AuthController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static AuthController of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AuthProvider>();
    assert(provider != null, 'AuthProvider not found');
    return provider!.notifier!;
  }

  @override
  bool updateShouldNotify(covariant InheritedNotifier<AuthController> old) {
    return notifier != old.notifier;
  }
}
