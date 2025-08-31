import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String title;
  final String subtitle;
  final String content;
  final String? coverImageUrl;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int views;
  final int likesCount;
  final int savesCount;
  final List<String> likedBy;
  final List<String> savedBy;
  final List<String> tags;

  PostModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.coverImageUrl,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.createdAt,
    required this.updatedAt,
    required this.views,
    required this.likesCount,
    required this.savesCount,
    required this.likedBy,
    required this.savedBy,
    required this.tags,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'subtitle': subtitle,
        'content': content,
        'coverImageUrl': coverImageUrl,
        'authorId': authorId,
        'authorName': authorName,
        'authorAvatar': authorAvatar,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'views': views,
        'likesCount': likesCount,
        'savesCount': savesCount,
        'likedBy': likedBy,
        'savedBy': savedBy,
        'tags': tags,
      };

  factory PostModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final now = DateTime.now();
    return PostModel(
      id: doc.id,
      title: d['title'] ?? '',
      subtitle: d['subtitle'] ?? '',
      content: d['content'] ?? '',
      coverImageUrl: d['coverImageUrl'],
      authorId: d['authorId'] ?? '',
      authorName: d['authorName'] ?? 'Author',
      authorAvatar: d['authorAvatar'],
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? now,
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? now,
      views: d['views'] ?? 0,
      likesCount: d['likesCount'] ?? 0,
      savesCount: d['savesCount'] ?? 0,
      likedBy: List<String>.from(d['likedBy'] ?? const []),
      savedBy: List<String>.from(d['savedBy'] ?? const []),
      tags: List<String>.from(d['tags'] ?? const []),
    );
  }
}

