import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  final _svc = AuthService();
  final _userSvc = UserService();
  AppUser? user;
  bool loading = true;

  StreamSubscription? _authSub;
  StreamSubscription? _userDocSub;

  void init() {
    _authSub = _svc.authState().listen((User? u) async {
      _userDocSub?.cancel();
      if (u == null) {
        user = null;
        loading = false;
        notifyListeners();
      } else {
        _userDocSub = _userSvc.watchUser(u.uid).listen((appUser) {
          // Only update if user data is valid
          if (appUser != null && appUser.uid.isNotEmpty) {
            user = appUser;
            loading = false;
            notifyListeners();
          }
        });
      }
    });
  }

  Future<String?> signIn(String email, String pass) async {
    try {
      user = await _svc.signIn(email, pass);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signUp(String email, String pass, String name) async {
    try {
      user = await _svc.signUp(email, pass, name);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _svc.signOut();
    user = null;
    notifyListeners();
  }

  Future<void> reset(String email) async => _svc.resetPassword(email);

  @override
  void dispose() {
    _authSub?.cancel();
    _userDocSub?.cancel();
    super.dispose();
  }
}
