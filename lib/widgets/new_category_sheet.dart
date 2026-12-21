import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/category.dart';
import '../main.dart';
import '../services/category_cache.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

Future<Category?> showNewCategorySheet(BuildContext context,
    {String suggestedName = ''}) {
  return showModalBottomSheet<Category>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _NewCategorySheet(suggestedName: suggestedName),
  );
}

class _NewCategorySheet extends StatefulWidget {
  final String suggestedName;
  const _NewCategorySheet({required this.suggestedName});

  @override
  State<_NewCategorySheet> createState() => _NewCategorySheetState();
}

class _NewCategorySheetState extends State<_NewCategorySheet> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.suggestedName);
  final _keywords = TextEditingController();
  int _icon = 9;
  int _color = 0;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _keywords.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _saving = true);
    final category = Category(
      name: _name.text.trim(),
      iconIndex: _icon,
      colorIndex: _color,
      keywords: _keywords.text
          .split(',')
          .map((k) => k.trim().toLowerCase())
          .where((k) => k.isNotEmpty)
          .toList(),
      custom: true,
      createdBy: currentUser()?.uid ?? '',
    );
    try {
      await addCategory(category);
      await CategoryCache.refresh();
      if (mounted) Navigator.pop(context, category);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Category.colorChoices[_color];
    final icon = Category.iconChoices[_icon];
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: stickerBox(color: AppTheme.paper, radius: 28),
        child: Form(
          key: _key,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                        color: AppTheme.inkSoft.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [

                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 64,
                      height: 56,
                      decoration: stickerBox(color: color, radius: 14),
                      child: Icon(icon, color: Colors.white, size: 30),
                    )
                        .animate(key: ValueKey('$_icon-$_color'))
                        .scale(
                            begin: const Offset(0.8, 0.8),
                            curve: Curves.elasticOut,
                            duration: 600.ms),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Text('New category',
                            style: AppTheme.marker(26))),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Name (e.g. Umbrellas)',
                      prefixIcon: Icon(Icons.folder_rounded)),
                  validator: (v) {
                    final name = (v ?? '').trim();
                    if (name.isEmpty) return 'Give it a name';
                    if (name.length > 20) return 'Keep it under 20 letters';
                    final exists = CategoryCache.current
                        .any((c) => c.name.toLowerCase() == name.toLowerCase());
                    if (exists) return 'That category already exists';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _keywords,
                  decoration: const InputDecoration(
                    labelText: 'Words that belong here',
                    hintText: 'umbrella, brolly',
                    helperText:
                        'Posts with these words in the title are sorted here automatically',
                    helperMaxLines: 2,
                    prefixIcon: Icon(Icons.auto_awesome_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Icon', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < Category.iconChoices.length; i++)
                      Pressable(
                        onTap: () => setState(() => _icon = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 40,
                          height: 40,
                          decoration: stickerBox(
                            color: _icon == i ? color : Colors.white,
                            radius: 12,
                            shadow: _icon == i ? 0 : 2,
                          ),
                          child: Icon(Category.iconChoices[i],
                              size: 20,
                              color: _icon == i ? Colors.white : AppTheme.ink),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Colour', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  children: [
                    for (var i = 0; i < Category.colorChoices.length; i++)
                      Pressable(
                        onTap: () => setState(() => _color = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Category.colorChoices[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppTheme.ink,
                                width: _color == i ? 3.5 : 1.5),
                          ),
                          child: _color == i
                              ? const Icon(Icons.check_rounded,
                                  size: 18, color: Colors.white)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.create_new_folder_rounded),
                    label: Text(_saving ? 'Saving...' : 'Create category'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(begin: 0.2, curve: Curves.easeOutCubic, duration: 350.ms);
  }
}
