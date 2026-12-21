import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'board_screen.dart';
import 'post_screen.dart';
import 'profile_screen.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int idx = 0;

  static const _items = [
    (icon: Icons.help_outline_rounded, active: Icons.help_rounded, label: 'Lost'),
    (icon: Icons.volunteer_activism_outlined, active: Icons.volunteer_activism_rounded, label: 'Found'),
    (icon: Icons.add_circle_outline_rounded, active: Icons.add_circle_rounded, label: 'Post'),
    (icon: Icons.person_outline_rounded, active: Icons.person_rounded, label: 'Profile'),
  ];

  Color _tabColor(int i) => switch (i) {
        0 => AppTheme.lost,
        1 => AppTheme.found,
        2 => AppTheme.sunny,
        _ => AppTheme.sky,
      };

  @override
  Widget build(BuildContext context) {
    final List<Widget> widgetOptions = <Widget>[
      const BoardScreen(key: ValueKey('lost'), type: 'lost'),
      const BoardScreen(key: ValueKey('found'), type: 'found'),

      PostScreen(
        key: const ValueKey('post'),
        onPosted: (type) => setState(() => idx = type == 'lost' ? 0 : 1),
      ),
      const ProfileScreen(key: ValueKey('profile')),
    ];

    return Scaffold(
      extendBody: true,
      body: PageTransitionSwitcher(
        duration: const Duration(milliseconds: 450),
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          fillColor: AppTheme.paper,
          child: child,
        ),
        child: widgetOptions[idx],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          height: 68,
          decoration: stickerBox(color: Colors.white, radius: 24),
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth / _items.length;
            return Stack(
              children: [

                AnimatedPositioned(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutBack,
                  left: w * idx + 8,
                  top: 8,
                  width: w - 16,
                  height: 50,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: _tabColor(idx),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.ink, width: 2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            setState(() {
                              idx = i;
                            });
                          },
                          child: _NavItem(
                            icon: idx == i ? _items[i].active : _items[i].icon,
                            label: _items[i].label,
                            selected: idx == i,
                            dark: i == 2,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool dark;
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.dark});

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? (dark ? AppTheme.ink : Colors.white) : AppTheme.inkSoft;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: selected ? 1.18 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: Icon(icon, color: color, size: 24),
        ),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: color,
          ),
          child: Text(label),
        ),
      ],
    );
  }
}
