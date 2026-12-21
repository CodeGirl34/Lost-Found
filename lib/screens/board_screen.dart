import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/post.dart';
import '../services/category_cache.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/category_chips.dart';
import '../widgets/corkboard_background.dart';
import '../widgets/empty_state.dart';
import '../widgets/pin_loader.dart';
import '../widgets/post_card.dart';
import 'folders_screen.dart';
import 'post_detail_screen.dart';

class BoardScreen extends StatefulWidget {
  final String type;
  const BoardScreen({super.key, required this.type});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  late Future<List<Post>> _future;
  String _search = '';
  String? _category;

  bool get _isLost => widget.type == 'lost';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Post>> _load() async {
    await CategoryCache.refresh();
    return getOpenPosts(widget.type);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  List<Post> _filter(List<Post> posts) {
    final q = _search.toLowerCase();
    return posts.where((p) {
      final matchesText = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.location.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
      final matchesCategory = _category == null || p.category == _category;
      return matchesText && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.typeColor(widget.type);
    return CorkboardBackground(
      child: SafeArea(
        bottom: false,
        child: FutureBuilder<List<Post>>(
          future: _future,
          builder: (context, snapshot) {
            final all = snapshot.data ?? [];
            final posts = _filter(all);
            final counts = <String, int>{};
            for (final p in all) {
              counts[p.category] = (counts[p.category] ?? 0) + 1;
            }

            return RefreshIndicator(
              color: color,
              onRefresh: _refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(child: _header(color, all.length)),
                  SliverToBoxAdapter(child: _searchBox()),
                  SliverToBoxAdapter(
                    child: CategoryChips(
                      categories: CategoryCache.current,
                      selected: _category,
                      counts: counts,
                      onSelect: (c) => setState(() => _category = c),
                      onOpenFolders: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const FoldersScreen()));
                        _refresh();
                      },
                    ).animate().fadeIn(delay: 250.ms).slideX(begin: 0.1),
                  ),
                  if (snapshot.connectionState != ConnectionState.done)
                    const SliverFillRemaining(
                        hasScrollBody: false, child: PinLoader())
                  else if (snapshot.hasError)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.wifi_off_rounded,
                        title: 'Could not load',
                        message: '${snapshot.error}',
                      ),
                    )
                  else if (posts.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: _isLost
                            ? Icons.sentiment_satisfied_alt_rounded
                            : Icons.inventory_2_rounded,
                        title: all.isEmpty
                            ? (_isLost ? 'Nothing lost!' : 'Nothing found yet')
                            : 'No matches',
                        message: all.isEmpty
                            ? 'Pull down to refresh, or add a post from the Post tab.'
                            : 'Try another word or category.',
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _animatedCard(posts[index], index),
                          childCount: posts.length,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(Color color, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [

                    Positioned(
                      left: -4,
                      right: -6,
                      bottom: 2,
                      height: 16,
                      child: Container(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      )
                          .animate()
                          .scaleX(
                              begin: 0,
                              alignment: Alignment.centerLeft,
                              duration: 600.ms,
                              delay: 200.ms,
                              curve: Curves.easeOutCubic),
                    ),
                    Text(_isLost ? 'Lost items' : 'Found items',
                        style: AppTheme.marker(36)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _isLost
                      ? 'Help a classmate get their stuff back'
                      : 'Is one of these yours? Reach out!',
                  style: const TextStyle(color: AppTheme.inkSoft),
                ),
              ],
            ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.08),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: stickerBox(color: color, radius: 16, shadow: 3),
            child: Column(
              children: [
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: count),
                  duration: const Duration(milliseconds: 700),
                  builder: (context, v, _) => Text('$v',
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.1)),
                ),
                const Text('open',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          )
              .animate()
              .scale(delay: 300.ms, curve: Curves.elasticOut, duration: 800.ms),
        ],
      ),
    );
  }

  Widget _searchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(
          hintText: _isLost
              ? 'Search lost items or places...'
              : 'Search found items or places...',
          prefixIcon: const Icon(Icons.search_rounded),
          isDense: true,
        ),
      ),
    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.2);
  }

  Widget _animatedCard(Post post, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: OpenContainer<bool>(
        closedElevation: 0,
        openElevation: 0,
        closedColor: Colors.transparent,
        openColor: AppTheme.paper,
        middleColor: AppTheme.paper,
        transitionDuration: const Duration(milliseconds: 500),
        closedShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onClosed: (changed) {
          if (changed == true) _refresh();
        },
        openBuilder: (context, close) => PostDetailScreen(post: post),
        closedBuilder: (context, open) =>
            GestureDetector(onTap: open, child: PostCard(post: post)),
      ),
    )
        .animate()
        .fadeIn(delay: (60 * index.clamp(0, 8)).ms, duration: 350.ms)
        .slideY(
            begin: -0.25,
            delay: (60 * index.clamp(0, 8)).ms,
            curve: Curves.easeOutBack,
            duration: 500.ms)
        .rotate(begin: index.isEven ? -0.02 : 0.02, duration: 500.ms);
  }
}
