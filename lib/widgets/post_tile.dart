import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/utils.dart';
import '../models/post_model.dart';


class PostTile extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onTap;
  const PostTile({super.key, required this.post, this.onTap});


  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: post.coverImageUrl == null
                    ? Container(color: Colors.grey.shade300, width: 72, height: 72)
                    : CachedNetworkImage(imageUrl: post.coverImageUrl!, width: 72, height: 72, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(post.authorName, style: t.bodySmall),
                      const SizedBox(height: 2),
                      Text(formatDate(post.createdAt), style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Theme.of(context).dividerColor),
        ],
      ),
    );
  }
}


