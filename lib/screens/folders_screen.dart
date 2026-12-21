import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/category.dart';
import '../models/post.dart';
import '../main.dart';
import '../services/category_cache.dart';
import '../theme/app_theme.dart';
import '../widgets/corkboard_background.dart';
import '../widgets/new_category_sheet.dart';
import '../widgets/pin_loader.dart';
import '../widgets/pressable.dart';
import 'category_folder_screen.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  late Future<List<Post>> _future = _load();

  Future<List<Post>> _load() async {
    await CategoryCache.refresh();
    return getAllPosts();
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _add() async {
    final c = await showNewCategorySheet(context);
    if (c != null) _reload();
  }

  Future<void> _maybeDelete(Category c) async {
    final me = currentUser()?.uid;
    if (!c.custom || c.createdBy != me) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Only categories you created can be deleted.')));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.paper,
        title: Text('Delete "${c.name}"?', style: AppTheme.marker(22)),
        content: const Text('Posts inside keep their category name.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: AppTheme.lost))),
        ],
      ),
    );
    if (ok == true) {
      await deleteCategory(c.docId);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Folders'), backgroundColor: AppTheme.paper),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.sunny,
        foregroundColor: AppTheme.ink,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppTheme.ink, width: 2)),
        onPressed: _add,
        icon: const Icon(Icons.create_new_folder_rounded),
        label: const Text('New category',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ).animate().scale(delay: 300.ms, curve: Curves.elasticOut, duration: 800.ms),
      body: CorkboardBackground(
        child: FutureBuilder<List<Post>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const PinLoader(message: 'Opening folders...');
            }
            final posts = (snapshot.data ?? []).where((p) => !p.resolved);
            final categories = CategoryCache.current;
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 16,
                crossAxisSpacing: 14,
                childAspectRatio: 0.82,
              ),
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final c = categories[i];
                final inFolder = posts.where((p) => p.category == c.name);
                final lost = inFolder.where((p) => p.isLost).length;
                final found = inFolder.length - lost;
                return Pressable(
                  onTap: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CategoryFolderScreen(category: c)));
                    _reload();
                  },
                  onLongPress: () => _maybeDelete(c),
                  child: _FolderTile(category: c, lost: lost, found: found),
                )
                    .animate()
                    .fadeIn(delay: (45 * i).ms)
                    .scale(
                        begin: const Offset(0.7, 0.7),
                        delay: (45 * i).ms,
                        curve: Curves.easeOutBack,
                        duration: 450.ms);
              },
            );
          },
        ),
      ),
    );
  }
}

class _FolderTile extends StatelessWidget {
  final Category category;
  final int lost;
  final int found;
  const _FolderTile(
      {required this.category, required this.lost, required this.found});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [

              Positioned(
                left: 6,
                top: 0,
                child: Container(
                  width: 44,
                  height: 18,
                  decoration: BoxDecoration(
                    color: category.color,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(8)),
                    border: Border.all(color: AppTheme.ink, width: 2),
                  ),
                ),
              ),
              Positioned.fill(
                top: 12,
                child: Container(
                  decoration: stickerBox(color: category.color, radius: 14),
                  child: Center(
                    child: Icon(category.icon, color: Colors.white, size: 38),
                  ),
                ),
              ),
              if (lost + found > 0)
                Positioned(
                  right: -6,
                  top: 4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: stickerBox(
                        color: AppTheme.ink, radius: 10, shadow: 0),
                    child: Text('${lost + found}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12)),
                  ),
                ),
              if (category.custom)
                const Positioned(
                  left: 8,
                  bottom: 6,
                  child: Icon(Icons.person_pin_rounded,
                      color: Colors.white70, size: 16),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        Text('$lost lost · $found found',
            style: const TextStyle(fontSize: 11, color: AppTheme.inkSoft)),
      ],
    );
  }
}
