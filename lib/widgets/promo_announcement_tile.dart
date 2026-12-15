import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/promo_announcement.dart';

class PromoAnnouncementTile extends StatelessWidget {
  const PromoAnnouncementTile({super.key, required this.promo});

  final PromoAnnouncement promo;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: pal.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              promo.labelDiskon,
              style: TextStyle(
                color: pal.onAccent,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promo.gameTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${promo.store} • ${promo.waktuTampil}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: pal.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(
            Icons.notifications_active_outlined,
            size: 16,
            color: pal.accent,
          ),
        ],
      ),
    );
  }
}
