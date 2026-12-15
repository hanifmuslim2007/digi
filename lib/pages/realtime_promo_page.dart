import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/realtime_promo_provider.dart';
import '../widgets/promo_announcement_tile.dart';
import '../widgets/realtime_status_banner.dart';

/// Flash sale realtime: satu perangkat mengirim promo, perangkat lain
/// menerima notifikasi lokal dan daftar promo yang langsung ter-update.
class RealtimePromoPage extends StatefulWidget {
  const RealtimePromoPage({super.key});

  @override
  State<RealtimePromoPage> createState() => _RealtimePromoPageState();
}

class _RealtimePromoPageState extends State<RealtimePromoPage> {
  final _formKey = GlobalKey<FormState>();
  final _gameTitle = TextEditingController();
  final _discount = TextEditingController();
  final _store = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final realtime = context.read<RealtimePromoProvider>();
      realtime.setRole(context.read<AuthProvider>().role);
      realtime.connect();
    });
  }

  @override
  void dispose() {
    _gameTitle.dispose();
    _discount.dispose();
    _store.dispose();
    super.dispose();
  }

  InputDecoration _decor(String label, {String? hint}) {
    final pal = context.palette;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: pal.textMuted),
      hintStyle: TextStyle(color: pal.textSubtle),
      filled: true,
      fillColor: pal.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: pal.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: pal.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: pal.accent),
      ),
    );
  }

  void _kirim() {
    if (!_formKey.currentState!.validate()) return;

    context.read<RealtimePromoProvider>().sendPromo(
      gameTitle: _gameTitle.text.trim(),
      discount: int.tryParse(_discount.text.trim()) ?? 0,
      store: _store.text.trim(),
    );

    _gameTitle.clear();
    _discount.clear();
    _store.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final realtime = context.watch<RealtimePromoProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    if (!isAdmin) {
      return Scaffold(
        backgroundColor: pal.background,
        appBar: AppBar(
          backgroundColor: pal.background,
          iconTheme: IconThemeData(color: pal.text),
          title: Text(
            'Flash Sale Realtime',
            style: TextStyle(color: pal.text, fontSize: 18),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: pal.danger,
                  size: 40,
                ),
                const SizedBox(height: 12),
                Text(
                  'Akses ditolak. Halaman ini khusus admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: pal.textMuted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: pal.background,
      appBar: AppBar(
        backgroundColor: pal.background,
        iconTheme: IconThemeData(color: pal.text),
        title: Text(
          'Flash Sale Realtime',
          style: TextStyle(color: pal.text, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            RealtimeStatusBanner(isConnected: realtime.isConnected),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Mode Pengirim',
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      realtime.isSender
                          ? 'Anda bisa mengirim promo baru ke perangkat lain.'
                          : 'Anda hanya menerima promo baru dari perangkat lain.',
                      style: TextStyle(color: pal.textMuted, fontSize: 11),
                    ),
                    value: realtime.isSender,
                    onChanged: realtime.setSender,
                  ),
                  if (realtime.isSender) ...[
                    const SizedBox(height: 4),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _gameTitle,
                            decoration: _decor('Nama game'),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                ? 'Nama game wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _discount,
                                  keyboardType: TextInputType.number,
                                  decoration: _decor('Diskon (%)'),
                                  validator: (value) {
                                    final angka = int.tryParse(
                                      value?.trim() ?? '',
                                    );
                                    if (angka == null) return 'Angka';
                                    if (angka < 1 || angka > 100) {
                                      return '1–100';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _store,
                                  decoration: _decor(
                                    'Toko',
                                    hint: 'Steam, Epic, ...',
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty)
                                      ? 'Toko wajib diisi'
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: pal.accent,
                                foregroundColor: pal.onAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: realtime.isConnected ? _kirim : null,
                              icon: const Icon(Icons.bolt, size: 18),
                              label: const Text(
                                'Kirim Promo',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Riwayat Flash Sale',
                        style: TextStyle(
                          color: pal.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${realtime.announcements.length} promo',
                        style: TextStyle(color: pal.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (realtime.announcements.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Belum ada promo realtime.',
                          style: TextStyle(color: pal.textMuted, fontSize: 12),
                        ),
                      ),
                    )
                  else
                    for (final promo in realtime.announcements)
                      PromoAnnouncementTile(promo: promo),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
