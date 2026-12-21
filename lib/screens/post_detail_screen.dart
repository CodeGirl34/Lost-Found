import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';

import '../models/post.dart';
import '../main.dart';
import '../services/category_cache.dart';
import '../theme/app_theme.dart';
import '../widgets/corkboard_background.dart';
import '../widgets/photo_box.dart';
import '../widgets/pressable.dart';
import '../widgets/resolved_stamp.dart';
import 'post_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final Post post;
  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late Post _post = widget.post;
  bool _changed = false;
  bool _celebrate = false;
  bool _busy = false;

  bool get _isMine => currentUser()?.uid == _post.ownerId;

  void _close() => Navigator.pop(context, _changed);

  Future<void> _markResolved() async {
    setState(() => _busy = true);
    await markResolved(_post.id);

    final me = currentUser();
    if (me != null) {
      final profile = await getOrCreateProfile(me.uid, me.email ?? '');
      await addKarma(me.uid, profile.karma + 1);
    }
    if (!mounted) return;
    setState(() {
      _post = _post.copyWith(resolved: true);
      _changed = true;
      _celebrate = true;
      _busy = false;
    });
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.paper,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: AppTheme.ink, width: 2)),
        title: Text('Take this note down?', style: AppTheme.marker(22)),
        content: const Text('The post will be deleted for everyone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep it')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(
                      color: AppTheme.lost, fontWeight: FontWeight.w800))),
        ],
      ),
    );
    if (ok != true) return;
    await deletePost(_post.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Post deleted')));
    _changed = true;
    _close();
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Post>(
      context,
      MaterialPageRoute(builder: (_) => PostScreen(existing: _post)),
    );
    if (updated != null && mounted) {
      setState(() {
        _post = updated;
        _changed = true;
      });
    }
  }

  Future<void> _moreActions() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.paper,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.flag_rounded, color: AppTheme.lost),
              title: const Text('Report this post'),
              subtitle: const Text('Offensive, fake or spam'),
              onTap: () => Navigator.pop(context, 'report'),
            ),
            ListTile(
              leading: const Icon(Icons.block_rounded, color: AppTheme.ink),
              title: const Text('Block this person'),
              subtitle: const Text("You won't see their posts again"),
              onTap: () => Navigator.pop(context, 'block'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == 'report') await _report();
    if (choice == 'block') await _block();
  }

  Future<void> _report() async {
    const reasons = [
      'Offensive or abusive',
      'Spam or fake post',
      'Shares private information',
      'Something else',
    ];
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: AppTheme.paper,
        title: Text('Why are you reporting it?', style: AppTheme.marker(20)),
        children: [
          for (final r in reasons)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, r),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(r, style: const TextStyle(fontSize: 15)),
              ),
            ),
        ],
      ),
    );
    if (reason == null) return;
    try {
      await reportPost(_post, reason);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Thanks. We'll review it. It's hidden for you now.")));
    _changed = true;
    _close();
  }

  Future<void> _block() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.paper,
        title: Text('Block this person?', style: AppTheme.marker(22)),
        content: const Text("You won't see any of their posts again."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Block',
                  style: TextStyle(
                      color: AppTheme.lost, fontWeight: FontWeight.w800))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await blockUser(_post.ownerId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Blocked')));
    _changed = true;
    _close();
  }

  void _copyContact() {
    Clipboard.setData(ClipboardData(text: _post.contact));
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied "${_post.contact}"')));
  }

  @override
  Widget build(BuildContext context) {
    final category = CategoryCache.byName(_post.category);
    final color = AppTheme.typeColor(_post.type);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: CorkboardBackground(
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 300,
                    pinned: true,
                    backgroundColor: AppTheme.paper,
                    leading: Padding(
                      padding: const EdgeInsets.all(6),
                      child: _CircleButton(
                          icon: Icons.arrow_back_rounded, onTap: _close),
                    ),
                    actions: [
                      if (_isMine) ...[
                        _CircleButton(icon: Icons.edit_rounded, onTap: _edit),
                        const SizedBox(width: 6),
                        _CircleButton(
                            icon: Icons.delete_rounded,
                            color: AppTheme.lost,
                            onTap: _delete),
                        const SizedBox(width: 10),
                      ] else ...[
                        _CircleButton(
                            icon: Icons.more_horiz_rounded,
                            onTap: _moreActions),
                        const SizedBox(width: 10),
                      ],
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Hero(
                        tag: 'photo_${_post.id}',
                        child: PhotoBox(
                            post: _post,
                            category: category,
                            radius: 0,
                            iconSize: 110),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _Badge(
                                  text: _post.isLost ? 'LOST' : 'FOUND',
                                  color: color),
                              const SizedBox(width: 8),
                              _Badge(
                                  text: category.name,
                                  color: category.color,
                                  icon: category.icon),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(_post.title, style: AppTheme.marker(30)),
                          const SizedBox(height: 18),
                          _InfoRow(
                              icon: Icons.place_rounded,
                              label: _post.isLost ? 'Last seen at' : 'Found at',
                              value: _post.location,
                              color: AppTheme.lost),
                          _InfoRow(
                              icon: Icons.event_rounded,
                              label: 'Date',
                              value: '${_post.friendlyDate}  ·  ${_post.date}',
                              color: AppTheme.sky),
                          _InfoRow(
                              icon: Icons.alternate_email_rounded,
                              label: 'Contact',
                              value: _post.contact,
                              color: AppTheme.found,
                              onTap: _copyContact,
                              trailing: Icons.copy_rounded),
                          if (_post.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: stickerBox(color: AppTheme.sunny),
                              child: Text(_post.description,
                                  style: const TextStyle(
                                      fontSize: 15, height: 1.4)),
                            ),
                          ],
                          const SizedBox(height: 20),
                          if (_post.resolved)
                            const Center(child: ResolvedStamp(size: 30)),
                        ]
                            .animate(interval: 70.ms)
                            .fadeIn(duration: 350.ms)
                            .slideY(begin: 0.15, curve: Curves.easeOutCubic),
                      ),
                    ),
                  ),
                ],
              ),

              if (!_post.resolved)
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 24,
                  child: SafeArea(
                    child: _isMine
                        ? ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.found),
                            onPressed: _busy ? null : _markResolved,
                            icon: const Icon(Icons.celebration_rounded),
                            label: Text(_post.isLost
                                ? 'I got it back!'
                                : 'Returned to its owner'),
                          )
                        : ElevatedButton.icon(
                            onPressed: _copyContact,
                            icon: const Icon(Icons.chat_bubble_rounded),
                            label: Text(_post.isLost
                                ? 'I found this! Copy contact'
                                : "It's mine! Copy contact"),
                          ),
                  ).animate().slideY(
                      begin: 1.5, delay: 300.ms, curve: Curves.easeOutBack),
                ),

              if (_celebrate)
                IgnorePointer(
                  child: Center(
                    child: Lottie.asset('assets/lottie/heart_burst.json',
                        width: 320, repeat: false),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  const _CircleButton(
      {required this.icon, required this.onTap, this.color = AppTheme.ink});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: stickerBox(color: Colors.white, radius: 21, shadow: 2),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const _Badge({required this.text, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: stickerBox(color: color, radius: 20, shadow: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 5),
          ],
          Text(text,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  letterSpacing: 0.5)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;
  final IconData? trailing;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: stickerBox(color: Colors.white, radius: 16, shadow: 3),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.inkSoft)),
                    Text(value,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                  ],
                ),
              ),
              if (trailing != null) Icon(trailing, color: AppTheme.inkSoft),
            ],
          ),
        ),
      ),
    );
  }
}
