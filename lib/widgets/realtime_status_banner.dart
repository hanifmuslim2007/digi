import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class RealtimeStatusBanner extends StatelessWidget {
  const RealtimeStatusBanner({super.key, required this.isConnected});

  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final warna = isConnected ? pal.accent : pal.danger;

    return Container(
      width: double.infinity,
      color: warna.withValues(alpha: 0.14),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          Icon(
            isConnected ? Icons.wifi : Icons.wifi_off,
            size: 15,
            color: warna,
          ),
          const SizedBox(width: 8),
          Text(
            isConnected
                ? 'Terhubung ke server realtime'
                : 'Tidak terhubung ke server realtime',
            style: TextStyle(
              color: warna,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
