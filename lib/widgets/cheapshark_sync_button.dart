import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_keys.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/promo_game_provider.dart';

class CheapSharkSyncButton extends StatefulWidget {
  const CheapSharkSyncButton({super.key});

  @override
  State<CheapSharkSyncButton> createState() => _CheapSharkSyncButtonState();
}

class _CheapSharkSyncButtonState extends State<CheapSharkSyncButton> {
  String? _statusTerakhir;

  Future<void> _sinkron(BuildContext context) async {
    final provider = context.read<PromoGameProvider>();
    final token = context.read<AuthProvider>().sessionToken;
    final hasil = await provider.syncFromCheapShark(token: token);
    if (!mounted) return;

    setState(() {
      _statusTerakhir = hasil == null
          ? 'Gagal disinkronkan'
          : 'Berhasil · ${hasil.ringkasan}';
    });

    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          hasil == null
              ? (provider.error ?? 'Gagal sinkron dari CheapShark')
              : '${hasil.message} · ${hasil.ringkasan}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final sinkron = context.select<PromoGameProvider, bool>((p) => p.syncing);
    final status = sinkron
        ? 'Menyinkronkan...'
        : (_statusTerakhir ?? 'Belum disinkronkan sesi ini');

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: pal.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pal.border),
      ),
      child: Row(
        children: [
          if (sinkron)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: pal.accent,
              ),
            )
          else
            Icon(Icons.cloud_download_outlined, size: 19, color: pal.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CheapShark',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: pal.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: sinkron ? null : () => _sinkron(context),
            style: TextButton.styleFrom(
              foregroundColor: pal.accent,
              disabledForegroundColor: pal.textSubtle,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Sinkron',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
