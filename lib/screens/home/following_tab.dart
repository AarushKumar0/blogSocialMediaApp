import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/post_card.dart';
import '../../widgets/empty_state.dart';
import '../post/post_detail_screen.dart';
import '../../models/post_model.dart';

class FollowingTab extends StatefulWidget {
  final String uid;
  final List<String> following;

  const FollowingTab({super.key, required this.uid, required this.following});

  @override
  State<FollowingTab> createState() => _FollowingTabState();
}

class _FollowingTabState extends State<FollowingTab> {
  // Keep the last valid list to prevent flashes
  List<PostModel> lastValidItems = [];

  @override
  Widget build(BuildContext context) {
    if (widget.following.isEmpty) {
      return const EmptyState(
        title: 'You are not following anyone yet',
        subtitle: 'Find authors and tap Follow on their profiles.',
      );
    }

    // Firestore whereIn supports up to 10 values; we take the first 10
    final limited = widget.following.take(10).toList();
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.surface, cs.secondaryContainer.withOpacity(.35)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
      ),
      child: StreamBuilder<List<PostModel>>(
        stream: context.read<PostProvider>().watchFollowing(limited),
        builder: (context, snap) {
          // Fallback to last valid items if the new data is empty
          final items = (snap.data ?? lastValidItems).where((p) => p.updatedAt != null).toList();

          if (items.isNotEmpty) {
            lastValidItems = items; // update last valid list
          }

          if (items.isEmpty) {
            return const EmptyState(
              title: 'No recent posts',
              subtitle: 'New posts from people you follow will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = items[i];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: PostCard(
                  post: p,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PostDetailScreen(postId: p.id),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
