import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/post_provider.dart';
import '../../models/post_model.dart';
import '../../widgets/post_card.dart';
import '../post/post_detail_screen.dart';
import '../../widgets/empty_state.dart';

class BookmarksTab extends StatefulWidget {
  final String uid;
  const BookmarksTab({super.key, required this.uid});

  @override
  State<BookmarksTab> createState() => _BookmarksTabState();
}

class _BookmarksTabState extends State<BookmarksTab> {
  // Store the last valid list of posts to prevent flash
  List<PostModel> lastValidItems = [];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.surface, cs.surfaceContainerHighest.withOpacity(.4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: StreamBuilder<List<PostModel>>(
        stream: context.read<PostProvider>().watchSaved(widget.uid),
        builder: (context, snap) {
          // Use the new data if available, otherwise fallback to last valid list
          final items = (snap.data ?? lastValidItems)
              .where((p) => p.updatedAt != null) // ensure valid posts
              .toList();

          // Update lastValidItems only when we have a non-empty list
          if (items.isNotEmpty) {
            lastValidItems = items;
          }

          // Show empty state only if there is no valid data at all
          if (items.isEmpty) {
            return const EmptyState(
              title: 'No saved posts yet',
              subtitle: 'Tap the bookmark icon on a post to save it.',
            );
          }

          // Render the list of posts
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
