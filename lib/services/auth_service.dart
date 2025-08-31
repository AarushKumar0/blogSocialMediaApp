import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';


class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;


  Stream<User?> authState() => _auth.authStateChanges();


  Future<AppUser?> currentAppUser() async {
    final u = _auth.currentUser;
    if (u == null) return null;
    final doc = await _db.collection('users').doc(u.uid).get();
    if (!doc.exists) {
      final appUser = AppUser(uid: u.uid, name: u.email?.split('@').first ?? 'User');
      await _db.collection('users').doc(u.uid).set(appUser.toMap());
      return appUser;
    }
    return AppUser.fromMap(doc.data()!);
  }


  Future<AppUser> signUp(String email, String password, String name) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final appUser = AppUser(uid: cred.user!.uid, name: name, photoUrl: null);
    await _db.collection('users').doc(appUser.uid).set(appUser.toMap());
    return appUser;
  }


  Future<AppUser> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    return (await currentAppUser())!;
  }


  Future<void> signOut() => _auth.signOut();


  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);


  Future<AppUser?> getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists ? AppUser.fromMap(doc.data()!) : null;
  }
}


