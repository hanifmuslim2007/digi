import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/promo_game_provider.dart';
import '../widgets/cheapshark_sync_button.dart';
import 'promo_form_page.dart';

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _target = 'all';

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  InputDecoration _decorasi(
    BuildContext context, {
    required String label,
    required String hint,
    required IconData icon,
  }) {
    final pal = context.palette;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: pal.textMuted, fontSize: 13),
      hintStyle: TextStyle(color: pal.textSubtle, fontSize: 13),
      filled: true,
      fillColor: pal.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      prefixIcon: Icon(icon, color: pal.textMuted, size: 20),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      border: border(pal.border),
      enabledBorder: border(pal.border),
      focusedBorder: border(pal.accent),
      errorBorder: border(pal.danger),
      focusedErrorBorder: border(pal.danger),
    );
  }

  Future<void> _kirimNotifikasi(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final berhasil = await auth.createNotification(
      title: _title.text.trim(),
      body: _body.text.trim(),
      target: _target,
    );
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            berhasil
                ? (auth.serverMessage ?? 'Notifikasi berhasil dibuat.')
                : (auth.error ?? 'Gagal mengirim notifikasi.'),
          ),
        ),
      );

    if (berhasil) {
      _title.clear();
      _body.clear();
    }
  }

  Future<void> _tambahGame(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const PromoFormPage()),
    );
    if (!context.mounted) return;
    await context.read<PromoGameProvider>().loadPromos();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        final pal = context.palette;
        final auth = context.watch<AuthProvider>();
        final promoProvider = context.watch<PromoGameProvider>();

        if (!auth.isAdmin) {
          return Scaffold(
            backgroundColor: pal.background,
            appBar: AppBar(
              backgroundColor: pal.background,
              iconTheme: IconThemeData(color: pal.text),
              title: Text(
                'Admin Panel',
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
              'Admin Panel',
              style: TextStyle(color: pal.text, fontSize: 18),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                Text(
                  'Kelola katalog dan kirim notifikasi kepada pengguna DiGi.',
                  style: TextStyle(color: pal.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 20),
                _sectionTitle(context, 'Manajemen Game'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: pal.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: pal.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.sports_esports_outlined,
                            color: pal.accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${promoProvider.promos.length} game di katalog',
                              style: TextStyle(
                                color: pal.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: pal.accent,
                          foregroundColor: pal.onAccent,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _tambahGame(context),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Tambah Game Baru',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const CheapSharkSyncButton(),
                      const SizedBox(height: 10),
                      Text(
                        'Game baru tersimpan ke tabel promo yang sama dan akan muncul di Home/Trending Drops setelah data dimuat ulang.',
                        style: TextStyle(
                          color: pal.textSubtle,
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle(context, 'Manajemen Notifikasi'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: pal.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: pal.border),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _title,
                          decoration: _decorasi(
                            context,
                            label: 'Judul notifikasi',
                            hint: 'Contoh: Flash Sale dimulai',
                            icon: Icons.title_outlined,
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? 'Judul wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _body,
                          minLines: 3,
                          maxLines: 5,
                          decoration: _decorasi(
                            context,
                            label: 'Isi notifikasi',
                            hint: 'Tulis pesan untuk pengguna...',
                            icon: Icons.message_outlined,
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? 'Isi notifikasi wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _target,
                          dropdownColor: pal.surface,
                          decoration: _decorasi(
                            context,
                            label: 'Target penerima',
                            hint: 'Pilih target',
                            icon: Icons.people_outline,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'all',
                              child: Text('Semua pengguna'),
                            ),
                            DropdownMenuItem(
                              value: 'user',
                              child: Text('Hanya User'),
                            ),
                            DropdownMenuItem(
                              value: 'admin',
                              child: Text('Hanya Admin'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _target = value);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: pal.accent,
                            foregroundColor: pal.onAccent,
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: auth.sendingNotification
                              ? null
                              : () => _kirimNotifikasi(context),
                          icon: const Icon(Icons.send_outlined, size: 18),
                          label: Text(
                            auth.sendingNotification
                                ? 'Mengirim...'
                                : 'Kirim Notifikasi',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (auth.error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            auth.error!,
                            style: TextStyle(color: pal.danger, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    final pal = context.palette;
    return Text(
      title,
      style: TextStyle(
        color: pal.text,
        fontSize: 16,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}
