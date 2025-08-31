import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';


class UserService {
  final _db = FirebaseFirestore.instance;


  Future<void> updateProfile(String uid, {String? name, String? photoUrl}) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    await _db.collection('users').doc(uid).update(data);
  }


  Stream<AppUser> watchUser(String uid) => _db.collection('users').doc(uid).snapshots().map((d) => AppUser.fromMap(d.data()!));


  Future<void> followUser(String currentUid, String targetUid) async {
    if (currentUid == targetUid) return;
    final meRef = _db.collection('users').doc(currentUid);
    final targetRef = _db.collection('users').doc(targetUid);
    await _db.runTransaction((tx) async {
      final me = await tx.get(meRef);
      final target = await tx.get(targetRef);
      if (!me.exists || !target.exists) return;
      final following = List<String>.from(me.data()!['following'] ?? []);
      final followers = List<String>.from(target.data()!['followers'] ?? []);
      if (!following.contains(targetUid)) following.add(targetUid);
      if (!followers.contains(currentUid)) followers.add(currentUid);
      tx.update(meRef, {'following': following});
      tx.update(targetRef, {'followers': followers});
    });
  }


  Future<void> unfollowUser(String currentUid, String targetUid) async {
    if (currentUid == targetUid) return;
    final meRef = _db.collection('users').doc(currentUid);
    final targetRef = _db.collection('users').doc(targetUid);
    await _db.runTransaction((tx) async {
      final me = await tx.get(meRef);
      final target = await tx.get(targetRef);
      if (!me.exists || !target.exists) return;
      final following = List<String>.from(me.data()!['following'] ?? []);
      final followers = List<String>.from(target.data()!['followers'] ?? []);
      following.remove(targetUid);
      followers.remove(currentUid);
      tx.update(meRef, {'following': following});
      tx.update(targetRef, {'followers': followers});
    });
  }
}


