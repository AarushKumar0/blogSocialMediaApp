import 'package:blogsapp/screens/auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/avatar.dart';
import '../../widgets/stat_badge.dart';
import '../post/post_detail_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../../models/post_model.dart';
import '../../core/utils.dart';

class ProfileTab extends StatefulWidget {
  final String userId;
  final bool isSelf;
  const ProfileTab({super.key, required this.userId, required this.isSelf});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  AppUser? lastValidUser;
  List<PostModel> lastValidPosts = [];

  @override
  Widget build(BuildContext context) {
    final users = context.read<UserProvider>();
    final posts = context.read<PostProvider>();
    final auth = context.read<AuthProvider>();
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.surface, cs.primaryContainer.withOpacity(.35)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: StreamBuilder<AppUser>(
        stream: users.watchUser(widget.userId),
        builder: (context, snapUser) {
          final u = snapUser.data ?? lastValidUser;

          if (u == null) {
            return const Center(child: CircularProgressIndicator());
          }

          lastValidUser = u;

          return StreamBuilder<List<PostModel>>(
            stream: posts.watchByAuthor(u.uid),
            builder: (context, snapPosts) {
              final myPosts = (snapPosts.data ?? lastValidPosts).where((p) => p.updatedAt != null).toList();

              if (myPosts.isNotEmpty) {
                lastValidPosts = myPosts;
              }

              final views = myPosts.fold<int>(0, (a, b) => a + (b.views));
              final likes = myPosts.fold<int>(0, (a, b) => a + (b.likesCount));
              final saves = myPosts.fold<int>(0, (a, b) => a + (b.savesCount));

              final isFollowing = u.followers.contains(auth.user?.uid ?? '');

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Avatar(url: u.photoUrl, size: 64),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u.name,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  u.uid,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.outline,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.isSelf)
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => EditProfileScreen(user: u),
                                    ),
                                  ),
                                  tooltip: 'Edit profile',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.logout),
                                  onPressed: () async {
                                    await auth.signOut();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                    );
                                  },
                                  tooltip: 'Logout',
                                ),
                              ],
                            )
                          else
                            FilledButton.tonal(
                              onPressed: () async {
                                final me = auth.user!;
                                if (isFollowing) {
                                  await users.unfollow(me.uid, u.uid);
                                } else {
                                  await users.follow(me.uid, u.uid);
                                }
                              },
                              child: Text(isFollowing ? 'Following' : 'Follow'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          StatBadge(icon: Icons.group, count: u.followers.length, label: 'Followers'),
                          StatBadge(icon: Icons.person_add, count: u.following.length, label: 'Following'),
                          StatBadge(icon: Icons.visibility, count: views, label: 'Views'),
                          StatBadge(icon: Icons.favorite, count: likes, label: 'Likes'),
                          StatBadge(icon: Icons.bookmark, count: saves, label: 'Saves'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Posts',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  if (myPosts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('No posts yet.'),
                    )
                  else
                    ...myPosts.map(
                      (p) => Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          leading: p.coverImageUrl == null
                              ? const SizedBox(width: 56, height: 56)
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    p.coverImageUrl!,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                          title: Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text('${formatDate(p.createdAt)} • ${p.likesCount} likes'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PostDetailScreen(postId: p.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
