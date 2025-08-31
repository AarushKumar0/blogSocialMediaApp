import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

class PostProvider extends ChangeNotifier {
  final _svc = PostService();
  List<PostModel> trending = [];
  bool loading = true;
  String searchQuery = '';

  void init() {
    _svc.watchTrending().listen((list) {
      if (list.isNotEmpty) { // Only update if real data exists
        trending = list;
        loading = false;
        notifyListeners();
      }
    });
  }

  Stream<List<PostModel>> watchSaved(String uid) =>
      _svc.watchSaved(uid).where((list) => list.isNotEmpty);

  Stream<List<PostModel>> search(String q) {
    searchQuery = q;
    return _svc.searchByTitle(q);
  }

  Stream<PostModel> watchPost(String id) => _svc.watchPost(id);

  Stream<List<PostModel>> watchByAuthor(String uid) =>
      _svc.watchByAuthor(uid).where((list) => list.isNotEmpty);

  Stream<List<PostModel>> watchFollowing(List<String> authorIds) =>
      _svc.watchByAuthorsLimited(authorIds).where((list) => list.isNotEmpty);

  Future<void> like(String id, String uid) => _svc.toggleLike(id, uid);
  Future<void> save(String id, String uid) => _svc.toggleSave(id, uid);
  Future<void> viewed(String id) => _svc.incrementView(id);

  Future<String> create({
    required String title,
    required String subtitle,
    required String content,
    String? cover,
    List<String> tags = const [],
  }) =>
      _svc.createPost(
        title: title,
        subtitle: subtitle,
        content: content,
        coverImageUrl: cover,
        tags: tags,
      );

  Future<void> update({
    required String id,
    String? title,
    String? subtitle,
    String? content,
    String? cover,
    List<String>? tags,
  }) =>
      _svc.updatePost(
        id,
        title: title,
        subtitle: subtitle,
        content: content,
        coverImageUrl: cover,
        tags: tags,
      );

  Future<void> delete(String id) => _svc.deletePost(id);
  Future<void> setTitleLower(String id, String title) =>
      _svc.setTitleLower(id, title);
}
