import 'package:flutter/material.dart';


class SaveButton extends StatelessWidget {
  final bool isSaved;
  final VoidCallback onTap;
  const SaveButton({super.key, required this.isSaved, required this.onTap});


  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
      onPressed: onTap,
    );
  }
}
