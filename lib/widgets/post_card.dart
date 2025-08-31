import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/post_model.dart';
import 'avatar.dart';
import '../core/utils.dart';
import 'stat_badge.dart';


class PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onTap;
  const PostCard({super.key, required this.post, this.onTap});


  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: post.coverImageUrl == null
                  ? Container(color: Colors.grey.shade300, width: 110, height: 80)
                  : CachedNetworkImage(imageUrl: post.coverImageUrl!, width: 110, height: 80, fit: BoxFit.cover),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Avatar(url: post.authorAvatar, size: 20),
                      const SizedBox(width: 8),
                      Text('${post.authorName}, ${formatDate(post.createdAt)}', style: t.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StatBadge(icon: Icons.visibility, count: post.views, label: 'View'),
                      const SizedBox(width: 12),
                      StatBadge(icon: Icons.favorite, count: post.likesCount, label: 'Like'),
                      const SizedBox(width: 12),
                      StatBadge(icon: Icons.bookmark, count: post.savesCount, label: 'Save'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
