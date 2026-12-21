import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/app_user_profile.dart';
import '../models/post.dart';
import '../main.dart';
import '../services/category_cache.dart';
import '../theme/app_theme.dart';
import '../widgets/corkboard_background.dart';
import '../widgets/pin_loader.dart';
import '../widgets/post_card.dart';
import '../widgets/pressable.dart';
import 'post_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileData {
  final UserProfile profile;
  final List<Post> mine;
  final List<Post> latest;
  _ProfileData(this.profile, this.mine, this.latest);
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<_ProfileData> _future = _load();

  Future<_ProfileData> _load() async {
    final user = currentUser()!;
    await CategoryCache.refresh();
    final today = Post.formatDate(DateTime.now());
    final results = await Future.wait([
      getOrCreateProfile(user.uid, user.email ?? ''),
      getMyPosts(user.uid),
      latestPosts(today, count: 5),
    ]);
    return _ProfileData(results[0] as UserProfile, results[1] as List<Post>,
        results[2] as List<Post>);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _rename(UserProfile p) async {
    final controller = TextEditingController(text: p.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.paper,
        title: Text('Your name', style: AppTheme.marker(22)),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await renameUser(p.uid, name);
      _reload();
    }
  }

  Future<void> _deleteAccount() async {
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.paper,
        title: Text('Delete your account?', style: AppTheme.marker(22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This deletes your profile, karma, all your posts and '
                'the categories you made. It cannot be undone.\n\n'
                'Type your password to confirm.'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Delete forever',
                  style: TextStyle(
                      color: AppTheme.lost, fontWeight: FontWeight.w800))),
        ],
      ),
    );
    if (password == null || password.isEmpty) return;
    try {
      await deleteAccount(password);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CorkboardBackground(
      child: SafeArea(
        bottom: false,
        child: FutureBuilder<_ProfileData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const PinLoader(message: 'Loading your profile...');
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final d = snapshot.data!;
            final lost = d.mine.where((p) => p.isLost).length;
            final found = d.mine.length - lost;
            final returned = d.mine.where((p) => p.resolved).length;

            return RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 120),
                children: [
                  _header(d.profile),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _Stat(label: 'Lost', value: lost, color: AppTheme.lost),
                      const SizedBox(width: 10),
                      _Stat(label: 'Found', value: found, color: AppTheme.found),
                      const SizedBox(width: 10),
                      _Stat(label: 'Reunited', value: returned, color: AppTheme.sky),
                    ],
                  ),
                  const SizedBox(height: 26),
                  _sectionTitle('Latest on campus', Icons.bolt_rounded),
                  const SizedBox(height: 8),
                  for (var i = 0; i < d.latest.length; i++)
                    _TimelineItem(post: d.latest[i], last: i == d.latest.length - 1)
                        .animate()
                        .fadeIn(delay: (80 * i).ms)
                        .slideX(begin: 0.15, delay: (80 * i).ms),
                  const SizedBox(height: 24),
                  _sectionTitle('My posts', Icons.push_pin_rounded),
                  const SizedBox(height: 10),
                  if (d.mine.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: stickerBox(color: AppTheme.sunny),
                      child: const Text(
                          'You have not pinned anything yet. Use the Post tab!'),
                    ),
                  for (var i = 0; i < d.mine.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: OpenContainer<bool>(
                        closedElevation: 0,
                        openElevation: 0,
                        closedColor: Colors.transparent,
                        openColor: AppTheme.paper,
                        middleColor: AppTheme.paper,
                        transitionDuration: const Duration(milliseconds: 500),
                        onClosed: (changed) {
                          if (changed == true) _reload();
                        },
                        openBuilder: (context, _) =>
                            PostDetailScreen(post: d.mine[i]),
                        closedBuilder: (context, open) => GestureDetector(
                            onTap: open, child: PostCard(post: d.mine[i])),
                      ),
                    ).animate().fadeIn(delay: (60 * i).ms).slideY(begin: 0.2),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.lost,
                      side: const BorderSide(color: AppTheme.lost, width: 2),
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: signOut,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign out',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                        foregroundColor: AppTheme.inkSoft),
                    onPressed: _deleteAccount,
                    icon: const Icon(Icons.delete_forever_rounded, size: 20),
                    label: const Text('Delete account'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(UserProfile p) {
    final initial = p.name.isEmpty ? '?' : p.name[0].toUpperCase();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: stickerBox(color: Colors.white, radius: 26),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              alignment: Alignment.center,
              children: [

                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(colors: [
                      AppTheme.lost,
                      AppTheme.sunny,
                      AppTheme.found,
                      AppTheme.sky,
                      AppTheme.lost,
                    ]),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .rotate(duration: 6.seconds),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Center(
                    child: Text(initial,
                        style: AppTheme.marker(34, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pressable(
                  onTap: () => _rename(p),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(p.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.marker(26)),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit_rounded,
                          size: 18, color: AppTheme.inkSoft),
                    ],
                  ),
                ),
                Text(p.email,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.inkSoft, fontSize: 13)),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration:
                      stickerBox(color: AppTheme.sunny, radius: 12, shadow: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.favorite_rounded,
                          size: 15, color: AppTheme.lost),
                      const SizedBox(width: 5),
                      Text('${p.karma} karma',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 12.5)),
                    ],
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.05, 1.05),
                        duration: 900.ms),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }

  Widget _sectionTitle(String text, IconData icon) => Row(
        children: [
          Icon(icon, color: AppTheme.ink),
          const SizedBox(width: 6),
          Text(text, style: AppTheme.marker(22)),
        ],
      );
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: stickerBox(color: color, radius: 18),
        child: Column(
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: value),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) =>
                  Text('$v',
                  style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.1)),
            ),
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ],
        ),
      ).animate().scale(curve: Curves.elasticOut, duration: 900.ms),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final Post post;
  final bool last;
  const _TimelineItem({required this.post, required this.last});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.typeColor(post.type);
    final category = CategoryCache.byName(post.category);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.ink, width: 2),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, color: AppTheme.ink.withValues(alpha: 0.3)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Icon(category.icon, size: 18, color: category.color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text: post.isLost ? 'Lost: ' : 'Found: ',
                            style: TextStyle(
                                color: color, fontWeight: FontWeight.w800)),
                        TextSpan(
                            text: post.title,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        TextSpan(
                            text: '  ·  ${post.location}',
                            style: const TextStyle(color: AppTheme.inkSoft)),
                      ]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(post.friendlyDate,
                      style: const TextStyle(fontSize: 11, color: AppTheme.inkSoft)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
