import 'package:flutter/material.dart';
import '../home/profile_tab.dart';


class AuthorProfileScreen extends StatelessWidget {
  final String authorId;
  const AuthorProfileScreen({super.key, required this.authorId});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ProfileTab(userId: authorId, isSelf: false),
    );
  }
}


