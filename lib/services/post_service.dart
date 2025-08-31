import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';

class PostService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _id = const Uuid();

  CollectionReference<Map<String, dynamic>> get _posts =>
      _db.collection('posts');

  Future<String> createPost({
    required String title,
    required String subtitle,
    required String content,
    String? coverImageUrl,
    List<String> tags = const [],
  }) async {
    final u = _auth.currentUser!;
    final author = await _db.collection('users').doc(u.uid).get();
    final now = DateTime.now();

    final data = {
      'title': title.trim(),
      'subtitle': subtitle.trim(),
      'content': content.trim(),
      'coverImageUrl': coverImageUrl,
      'authorId': u.uid,
      'authorName': author.data()?['name'] ?? 'Author',
      'authorAvatar': author.data()?['photoUrl'],
      // Local fallback timestamps
      'createdAt': now,
      'updatedAt': now,
      'views': 0,
      'likesCount': 0,
      'savesCount': 0,
      'likedBy': <String>[],
      'savedBy': <String>[],
      'tags': tags,
    };

    final doc = await _posts.add(data);

    // Server timestamps for consistency
    await _posts.doc(doc.id).update({
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  Future<void> updatePost(String id,
      {String? title,
      String? subtitle,
      String? content,
      String? coverImageUrl,
      List<String>? tags}) async {
    final data = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp()
    };
    if (title != null) data['title'] = title.trim();
    if (subtitle != null) data['subtitle'] = subtitle.trim();
    if (content != null) data['content'] = content.trim();
    if (coverImageUrl != null) data['coverImageUrl'] = coverImageUrl;
    if (tags != null) data['tags'] = tags;
    await _posts.doc(id).update(data);
  }

  Future<void> deletePost(String id) async {
    final batch = _db.batch();
    final comments = await _posts.doc(id).collection('comments').get();
    for (final c in comments.docs) {
      batch.delete(c.reference);
    }
    batch.delete(_posts.doc(id));
    await batch.commit();
  }

  Stream<List<PostModel>> watchTrending() {
    return _posts
        .orderBy('updatedAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map(PostModel.fromDoc).toList());
  }

  Stream<List<PostModel>> watchSaved(String? uid) {
    if (uid == null || uid.isEmpty) {
      return Stream.value([]);
    }
    return _posts
        .where('savedBy', arrayContains: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(PostModel.fromDoc).toList());
  }

  Future<PostModel> getPost(String id) async {
    final d = await _posts.doc(id).get();
    return PostModel.fromDoc(d);
  }

  Stream<PostModel> watchPost(String id) =>
      _posts.doc(id).snapshots().map(PostModel.fromDoc);

  Future<void> incrementView(String id) async {
    await _posts.doc(id).update({'views': FieldValue.increment(1)});
  }

  Future<void> toggleLike(String postId, String uid) async {
    final ref = _posts.doc(postId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final likedBy = List<String>.from(snap['likedBy'] ?? []);
      int likes = (snap['likesCount'] ?? 0) as int;
      if (likedBy.contains(uid)) {
        likedBy.remove(uid);
        likes = likes > 0 ? likes - 1 : 0;
      } else {
        likedBy.add(uid);
        likes += 1;
      }
      tx.update(ref, {'likedBy': likedBy, 'likesCount': likes});
    });
  }

  Future<void> toggleSave(String postId, String uid) async {
    final ref = _posts.doc(postId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final savedBy = List<String>.from(snap['savedBy'] ?? []);
      int saves = (snap['savesCount'] ?? 0) as int;
      if (savedBy.contains(uid)) {
        savedBy.remove(uid);
        saves = saves > 0 ? saves - 1 : 0;
      } else {
        savedBy.add(uid);
        saves += 1;
      }
      tx.update(ref, {'savedBy': savedBy, 'savesCount': saves});
    });
  }

  Stream<List<PostModel>> searchByTitle(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return watchTrending();
    final end = '$q\uf8ff';
    return _posts
        .orderBy('titleLower')
        .startAt([q])
        .endAt([end])
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map(PostModel.fromDoc).toList());
  }

  Future<void> setTitleLower(String id, String title) =>
      _posts.doc(id).update({'titleLower': title.toLowerCase()});

  Stream<List<CommentModel>> watchComments(String postId) => _posts
      .doc(postId)
      .collection('comments')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(CommentModel.fromDoc).toList());

  Future<void> addComment(String postId,
      {required String userId,
      required String userName,
      String? userAvatar,
      required String text}) async {
    await _posts.doc(postId).collection('comments').add({
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<PostModel>> watchByAuthor(String? uid) {
    if (uid == null || uid.isEmpty) {
      return Stream.value([]);
    }
    return _posts
        .where('authorId', isEqualTo: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(PostModel.fromDoc).toList());
  }

  Stream<List<PostModel>> watchByAuthorsLimited(List<String>? authorIds) {
    if (authorIds == null || authorIds.isEmpty) {
      return Stream.value([]);
    }
    final limited = authorIds.take(10).toList();
    return _posts
        .where('authorId', whereIn: limited)
        .orderBy('updatedAt', descending: true)
        .limit(100)
        .snapshots()
        .map((s) => s.docs.map(PostModel.fromDoc).toList());
  }
}
