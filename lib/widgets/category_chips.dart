import 'package:flutter/material.dart';

import '../models/category.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

class CategoryChips extends StatelessWidget {
  final List<Category> categories;
  final String? selected;
  final Map<String, int> counts;
  final ValueChanged<String?> onSelect;
  final VoidCallback onOpenFolders;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.counts,
    required this.onSelect,
    required this.onOpenFolders,
  });

  @override
  Widget build(BuildContext context) {
    final visible = categories
        .where((c) => (counts[c.name] ?? 0) > 0 || c.name == selected)
        .toList();
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip(
            label: 'All',
            icon: Icons.dashboard_rounded,
            color: AppTheme.ink,
            active: selected == null,
            onTap: () => onSelect(null),
          ),
          for (final c in visible)
            _chip(
              label: '${c.name}  ${counts[c.name] ?? 0}',
              icon: c.icon,
              color: c.color,
              active: selected == c.name,
              onTap: () => onSelect(selected == c.name ? null : c.name),
            ),
          _chip(
            label: 'All folders',
            icon: Icons.folder_open_rounded,
            color: AppTheme.sky,
            active: false,
            onTap: onOpenFolders,
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required IconData icon,
    required Color color,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 4),
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: stickerBox(
            color: active ? color : Colors.white,
            radius: 14,
            shadow: active ? 0 : 3,
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: active ? Colors.white : color),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: active ? Colors.white : AppTheme.ink)),
            ],
          ),
        ),
      ),
    );
  }
}
