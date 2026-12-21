import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/category.dart';
import '../models/post.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/corkboard_background.dart';
import '../widgets/empty_state.dart';
import '../widgets/photo_box.dart';
import '../widgets/pin_loader.dart';
import 'post_detail_screen.dart';

class CategoryFolderScreen extends StatefulWidget {
  final Category category;
  const CategoryFolderScreen({super.key, required this.category});

  @override
  State<CategoryFolderScreen> createState() => _CategoryFolderScreenState();
}

class _CategoryFolderScreenState extends State<CategoryFolderScreen> {
  late Future<List<Post>> _future =
      getPostsInCategory(widget.category.name);
  String _show = 'all';

  void _reload() => setState(
      () => _future = getPostsInCategory(widget.category.name));

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    return Scaffold(
      body: CorkboardBackground(
        child: FutureBuilder<List<Post>>(
          future: _future,
          builder: (context, snapshot) {
            final all = snapshot.data ?? [];
            final posts = _show == 'all'
                ? all
                : all.where((p) => p.type == _show).toList();
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 170,
                  backgroundColor: c.color,
                  foregroundColor: Colors.white,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(c.name,
                        style: AppTheme.marker(22, color: Colors.white)),
                    background: Stack(
                      children: [
                        Positioned(
                          right: -20,
                          bottom: -20,
                          child: Icon(c.icon,
                                  size: 170,
                                  color: Colors.white.withValues(alpha: 0.25))
                              .animate(onPlay: (ctl) => ctl.repeat(reverse: true))
                              .rotate(begin: -0.04, end: 0.04, duration: 2.seconds),
                        ),
                        if (c.keywords.isNotEmpty)
                          Positioned(
                            left: 16,
                            right: 120,
                            bottom: 52,
                            child: Text(
                              'Auto-sorts: ${c.keywords.take(6).join(', ')}',
                              maxLines: 2,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'all', label: Text('All')),
                        ButtonSegment(value: 'lost', label: Text('Lost')),
                        ButtonSegment(value: 'found', label: Text('Found')),
                      ],
                      selected: {_show},
                      onSelectionChanged: (s) => setState(() => _show = s.first),
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.ink, width: 2),
                        selectedBackgroundColor: c.color,
                        selectedForegroundColor: Colors.white,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (snapshot.connectionState != ConnectionState.done)
                  const SliverFillRemaining(
                      hasScrollBody: false, child: PinLoader())
                else if (posts.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                        icon: Icons.folder_off_rounded,
                        title: 'Empty folder',
                        message: 'No open items in here right now.'),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.78,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _tile(posts[i], i),
                        childCount: posts.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tile(Post post, int i) {
    final color = AppTheme.typeColor(post.type);
    return OpenContainer<bool>(
      closedElevation: 0,
      openElevation: 0,
      closedColor: Colors.transparent,
      openColor: AppTheme.paper,
      middleColor: AppTheme.paper,
      closedShape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      transitionDuration: const Duration(milliseconds: 500),
      onClosed: (changed) {
        if (changed == true) _reload();
      },
      openBuilder: (context, _) => PostDetailScreen(post: post),
      closedBuilder: (context, open) => GestureDetector(
        onTap: open,
        child: Container(
          decoration: stickerBox(color: Colors.white, radius: 18, shadow: 3),
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'photo_${post.id}',
                      child: PhotoBox(post: post, category: widget.category),
                    ),
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration:
                            stickerBox(color: color, radius: 10, shadow: 0),
                        child: Text(post.isLost ? 'LOST' : 'FOUND',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 10)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(post.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(post.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 11.5, color: AppTheme.inkSoft)),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (50 * i).ms)
        .slideY(begin: 0.2, delay: (50 * i).ms, curve: Curves.easeOutBack);
  }
}
