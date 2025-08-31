import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/post_card.dart';
import '../../widgets/post_tile.dart';
import '../post/post_detail_screen.dart';
import '../../models/post_model.dart';

class FeedTab extends StatefulWidget {
  const FeedTab({super.key});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  final _search = TextEditingController();
  late Stream<List<PostModel>> _searchStream;

  @override
  void initState() {
    super.initState();
    _searchStream = context.read<PostProvider>().search('');
    _search.addListener(() {
      setState(() {
        _searchStream = context.read<PostProvider>().search(_search.text);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PostProvider>();
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [cs.primaryContainer.withOpacity(.35), cs.surface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Search your blog post',
              prefixIcon: const Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Trending',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
        ),
        const SizedBox(height: 8),
        if (_search.text.isEmpty)
          ...provider.trending.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                elevation: 3,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: PostCard(
                  post: p,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PostDetailScreen(postId: p.id)),
                  ),
                ),
              ),
            ),
          )
        else
          StreamBuilder<List<PostModel>>(
            stream: _searchStream,
            builder: (context, snap) {
              final items = snap.data ?? [];
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No results'),
                );
              }
              return Column(
                children: items
                    .map(
                      (p) => Card(
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        child: PostTile(
                          post: p,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => PostDetailScreen(postId: p.id)),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
      ],
    );
  }
}



