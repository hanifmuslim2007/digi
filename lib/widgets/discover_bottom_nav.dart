import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class DiscoverBottomNav extends StatelessWidget {
  const DiscoverBottomNav({
    super.key,
    this.selectedIndex = 0,
    this.onHome,
    this.onWishlist,
    this.onAlerts,
    this.onProfile,
  });

  final int selectedIndex;
  final VoidCallback? onHome;
  final VoidCallback? onWishlist;
  final VoidCallback? onAlerts;
  final VoidCallback? onProfile;

  static const _items = [
    (label: 'Home', icon: Icons.home_outlined),
    (label: 'Wishlist', icon: Icons.favorite_border),
    (label: 'Alerts', icon: Icons.notifications_none),
    (label: 'Profile', icon: Icons.person_outline),
  ];

  VoidCallback? _callbackFor(int index) {
    return switch (index) {
      0 => onHome,
      1 => onWishlist,
      2 => onAlerts,
      3 => onProfile,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: pal.surface,
          border: Border(top: BorderSide(color: pal.border)),
        ),
        child: Row(
          children: [
            for (var index = 0; index < _items.length; index++)
              Expanded(
                child: InkWell(
                  onTap: _callbackFor(index),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 18,
                        height: 3,
                        decoration: BoxDecoration(
                          color: index == selectedIndex
                              ? pal.accent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        _items[index].icon,
                        size: 22,
                        color: index == selectedIndex
                            ? pal.accent
                            : pal.textMuted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _items[index].label,
                        style: TextStyle(
                          color: index == selectedIndex
                              ? pal.accent
                              : pal.textMuted,
                          fontSize: 10,
                          fontWeight: index == selectedIndex
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
