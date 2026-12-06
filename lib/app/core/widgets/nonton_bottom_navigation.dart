import 'package:flutter/material.dart';

class NontonBottomNavigation extends StatelessWidget {
  const NontonBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    required this.isDark,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isDark;

  static const _items = [
    ('Beranda', 'assets/icon/icon_home.png'),
    ('Watchlist', 'assets/icon/icon_wathclish.png'),
    ('Profil', 'assets/icon/icon_profil.png'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF121212) : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF303030) : const Color(0xFFEAEAEA),
            ),
          ),
        ),
        child: Row(
          children: [
            for (var index = 0; index < _items.length; index++)
              Expanded(
                child: _NavigationItem(
                  label: _items[index].$1,
                  assetPath: _items[index].$2,
                  selected: selectedIndex == index,
                  isDark: isDark,
                  onTap: () => onSelected(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.assetPath,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final String assetPath;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? (isDark ? Colors.white : Colors.black)
        : (isDark ? Colors.white54 : const Color(0xFF999999));

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(assetPath, width: 21, height: 21, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
