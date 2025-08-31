import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/user_service.dart';

class UserProvider extends ChangeNotifier {
  final _svc = UserService();

  Stream<AppUser> watchUser(String uid) =>
      _svc.watchUser(uid).where((user) => user.uid.isNotEmpty);

  Future<void> updateProfile(String uid, {String? name, String? photoUrl}) =>
      _svc.updateProfile(uid, name: name, photoUrl: photoUrl);

  Future<void> follow(String currentUid, String targetUid) =>
      _svc.followUser(currentUid, targetUid);

  Future<void> unfollow(String currentUid, String targetUid) =>
      _svc.unfollowUser(currentUid, targetUid);
}
