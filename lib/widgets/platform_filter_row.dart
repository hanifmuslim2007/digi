import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class PlatformFilterRow extends StatelessWidget {
  const PlatformFilterRow({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const platforms = ['All', 'PC', 'PS5', 'Xbox'];

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return SizedBox(
      height: 38,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var index = 0; index < platforms.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onChanged(platforms[index]),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 82,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: platforms[index] == selected
                          ? pal.accent
                          : pal.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: platforms[index] == selected
                            ? pal.accent
                            : pal.border,
                      ),
                    ),
                    child: Text(
                      platforms[index],
                      style: TextStyle(
                        color: platforms[index] == selected
                            ? pal.onAccent
                            : pal.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
