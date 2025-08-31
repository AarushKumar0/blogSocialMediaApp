import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/avatar.dart';
import '../../widgets/like_button.dart';
import '../../widgets/save_button.dart';
import '../../core/utils.dart';
import 'edit_post_screen.dart';
import 'comments_sheet.dart';
import '../profile/author_profile_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final String postId;
  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostProvider>().viewed(widget.postId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final posts = context.read<PostProvider>();
    final cs = Theme.of(context).colorScheme;

    return StreamBuilder<PostModel>(
      stream: posts.watchPost(widget.postId),
      builder: (context, snap) {
        final post = snap.data;
        if (post == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = context.read<AuthProvider>().user!;
        final isAuthor = post.authorId == user.uid;
        final isLiked = post.likedBy.contains(user.uid);
        final isSaved = post.savedBy.contains(user.uid);

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () => Share.share('${post.title}\n\n${post.subtitle}'),
              ),
              SaveButton(isSaved: isSaved, onTap: () => posts.save(post.id, user.uid)),
              LikeButton(isLiked: isLiked, onTap: () => posts.like(post.id, user.uid)),
              if (isAuthor)
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => EditPostScreen(post: post)),
                      );
                    } else if (v == 'delete') {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Delete post?'),
                          content: const Text('This cannot be undone.'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel')),
                            FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Delete')),
                          ],
                        ),
                      );
                      if (ok == true) {
                        await posts.delete(post.id);
                        if (mounted) Navigator.pop(context);
                      }
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              if (post.coverImageUrl != null)
                Hero(
                  tag: 'cover_${post.id}',
                  child: CachedNetworkImage(
                    imageUrl: post.coverImageUrl!,
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [cs.surface, cs.secondaryContainer.withOpacity(.25)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => AuthorProfileScreen(authorId: post.authorId)),
                        ),
                        child: Row(
                          children: [
                            Avatar(url: post.authorAvatar),
                            const SizedBox(width: 8),
                            Text('${post.authorName}, ${formatDate(post.createdAt)}'),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        children: [
                          _MetaChip(icon: Icons.visibility, label: '${shortCount(post.views)} View'),
                          _MetaChip(icon: Icons.favorite, label: '${shortCount(post.likesCount)} Like'),
                          _MetaChip(icon: Icons.bookmark, label: '${shortCount(post.savesCount)} Save'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (post.subtitle.isNotEmpty)
                        Text(post.subtitle, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Text(
                        post.content,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                height: MediaQuery.of(context).size.height * .8,
                child: CommentsSheet(postId: post.id),
              ),
            ),
            icon: const Icon(Icons.comment),
            label: const Text('Comments'),
          ),
        );
      },
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      shape: StadiumBorder(side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
    );
  }
}

