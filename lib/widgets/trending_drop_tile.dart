import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class TrendingDropTile extends StatelessWidget {
  const TrendingDropTile({
    super.key,
    required this.title,
    required this.platform,
    required this.originalPrice,
    required this.currentPrice,
    required this.discount,
    required this.imageUrl,
    this.store = '',
  });

  final String title;
  final String platform;
  final String store;
  final String originalPrice;
  final String currentPrice;
  final String discount;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final meta = [platform, if (store.isNotEmpty) store].join(' • ');

    return SizedBox(
      height: 66,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              imageUrl,
              width: 54,
              height: 54,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => SizedBox(
                width: 54,
                height: 54,
                child: ColoredBox(
                  color: pal.surfaceAlt,
                  child: Icon(
                    Icons.videogame_asset_outlined,
                    color: pal.iconColor,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: pal.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currentPrice,
                maxLines: 1,
                style: TextStyle(
                  color: pal.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      originalPrice,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: pal.textMuted,
                        fontSize: 10,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    discount,
                    style: TextStyle(
                      color: pal.discount,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
