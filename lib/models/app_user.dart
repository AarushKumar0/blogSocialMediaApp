class AppUser {
  final String uid;
  final String name;
  final String? photoUrl;
  final List<String> followers; // userIds who follow this user
  final List<String> following; // userIds this user follows


  AppUser({
    required this.uid,
    required this.name,
    this.photoUrl,
    this.followers = const [],
    this.following = const [],
  });


  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'photoUrl': photoUrl,
        'followers': followers,
        'following': following,
      };


  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        uid: map['uid'],
        name: map['name'] ?? 'User',
        photoUrl: map['photoUrl'],
        followers: List<String>.from(map['followers'] ?? const []),
        following: List<String>.from(map['following'] ?? const []),
      );
}


