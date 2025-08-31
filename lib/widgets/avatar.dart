import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';


class Avatar extends StatelessWidget {
  final String? url;
  final double size;
  const Avatar({super.key, this.url, this.size = 28});


  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundImage: url == null ? null : CachedNetworkImageProvider(url!),
      child: url == null ? Icon(Icons.person, size: size * 0.6) : null,
    );
  }
}


