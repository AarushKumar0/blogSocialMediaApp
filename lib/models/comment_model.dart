import 'package:cloud_firestore/cloud_firestore.dart';


class CommentModel {
  final String id;
  final String userId;
  final String userName;
  final String? userAvatar;
  final String text;
  final DateTime createdAt;


  CommentModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.text,
    required this.createdAt,
  });


  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'text': text,
        'createdAt': Timestamp.fromDate(createdAt),
      };


  factory CommentModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return CommentModel(
      id: doc.id,
      userId: d['userId'],
      userName: d['userName'] ?? 'User',
      userAvatar: d['userAvatar'],
      text: d['text'] ?? '',
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }
}


