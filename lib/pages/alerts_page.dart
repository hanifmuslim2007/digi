import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_theme.dart';
import '../models/app_notification.dart';
import '../providers/auth_provider.dart';
import '../providers/realtime_promo_provider.dart';
import '../providers/theme_mode_provider.dart';
import '../widgets/discover_bottom_nav.dart';
import 'explore_page.dart';
import 'profile_page.dart';
import 'wishlist_page.dart';

enum _AlertFilter { semua, info }

class _AlertGroup {
  const _AlertGroup(this.label, this.items);

  final String label;
  final List<AppNotification> items;
}

class _AlertsResult {
  const _AlertsResult({required this.items, this.error});

  final List<AppNotification> items;
  final String? error;
}

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  Future<_AlertsResult>? _future;
  int _seenNotificationCount = -1;
  bool _initialized = false;

  _AlertFilter _filter = _AlertFilter.semua;
  final Set<int> _readIds = <int>{};
  bool _readLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _future = _loadAll();
    }
  }

  String _readKey() {
    final accountKey = context.read<AuthProvider>().accountKey ?? 'guest';
    return 'digi_alerts_read_${Uri.encodeComponent(accountKey)}';
  }

  Future<void> _loadReadIds() async {
    if (_readLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 3),
      );
      final raw = prefs.getString(_readKey());
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _readIds
            ..clear()
            ..addAll(
              decoded.map((e) => int.tryParse('$e') ?? -1).where((e) => e >= 0),
            );
        }
      }
    } catch (_) {
      _readIds.clear();
    }
    _readLoaded = true;
  }

  Future<void> _persistReadIds() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 3),
      );
      await prefs.setString(_readKey(), jsonEncode(_readIds.toList()));
    } catch (_) {
      // Status baca lokal bersifat best-effort.
    }
  }

  Future<_AlertsResult> _loadAll() async {
    await _loadReadIds();
    if (!mounted) {
      return const _AlertsResult(items: <AppNotification>[]);
    }
    final result = await context
        .read<AuthProvider>()
        .fetchMyNotificationsResult();
    if (result.error != null) {
      return _AlertsResult(
        items: const <AppNotification>[],
        error: result.error,
      );
    }
    return _AlertsResult(
      items: result.rows.map(AppNotification.fromJson).toList(),
    );
  }

  Future<void> _muat() {
    if (!mounted) return Future<void>.value();
    final next = _loadAll();
    setState(() {
      _future = next;
    });
    return next.then<void>((_) {}, onError: (_) {});
  }

  void _tandaiDibaca(int id) {
    if (_readIds.add(id)) {
      setState(() {});
      _persistReadIds();
    }
  }

  void _tandaiSemuaDibaca(List<AppNotification> items) {
    final sebelum = _readIds.length;
    for (final item in items) {
      _readIds.add(item.id);
    }
    if (_readIds.length != sebelum) {
      setState(() {});
      _persistReadIds();
    }
  }

  String _waktuRelatif(DateTime waktu) {
    final now = DateTime.now();
    final diff = now.difference(waktu);
    if (diff.isNegative || diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit yang lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam yang lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 30) return '${diff.inDays} hari yang lalu';
    return DateTime(waktu.year, waktu.month, waktu.day) ==
            DateTime(now.year, now.month, now.day)
        ? 'Hari ini'
        : _formatTanggal(waktu);
  }

  String _formatTanggal(DateTime waktu) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    return '${waktu.day} ${bulan[waktu.month - 1]} ${waktu.year} • $jam:$menit';
  }

  String _labelGrup(DateTime waktu) {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final tanggal = DateTime(waktu.year, waktu.month, waktu.day);
    final selisih = hariIni.difference(tanggal).inDays;
    if (selisih <= 0) return 'Hari Ini';
    if (selisih == 1) return 'Kemarin';
    return 'Sebelumnya';
  }

  List<_AlertGroup> _kelompokkan(List<AppNotification> items) {
    final groups = <String, List<AppNotification>>{};
    for (final item in items) {
      groups.putIfAbsent(_labelGrup(item.createdAt), () => []).add(item);
    }
    const urutan = ['Hari Ini', 'Kemarin', 'Sebelumnya'];
    return [
      for (final label in urutan)
        if (groups[label] != null && groups[label]!.isNotEmpty)
          _AlertGroup(label, groups[label]!),
    ];
  }

  Future<void> _bukaDetail(AppNotification item) async {
    _tandaiDibaca(item.id);
    if (!mounted) return;
    final pal = context.palette;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pal.surface,
        icon: Icon(
          Icons.notifications_active_outlined,
          color: pal.accent,
          size: 30,
        ),
        title: Text(
          item.title,
          style: TextStyle(color: pal.text, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.body,
              style: TextStyle(color: pal.textMuted, height: 1.5),
            ),
            const SizedBox(height: 16),
            Text(
              [
                item.labelTarget,
                if (item.senderName.isNotEmpty) 'dari ${item.senderName}',
                _formatTanggal(item.createdAt),
              ].join(' • '),
              style: TextStyle(color: pal.textSubtle, fontSize: 11),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: FilledButton.styleFrom(
              backgroundColor: pal.accent,
              foregroundColor: pal.onAccent,
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  IconData _ikonTema(ThemeModeProvider tema) {
    return switch (tema.mode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };
  }

  void _bukaHalaman(Widget halaman) {
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => halaman));
  }

  void _bukaProfile() => _bukaHalaman(const ProfilePage());

  Widget _chipFilter(
    BuildContext context, {
    required _AlertFilter filter,
    required String label,
    required int count,
  }) {
    final pal = context.palette;
    final active = _filter == filter;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _filter = filter),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? pal.accent : pal.surfaceAlt,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: active ? pal.accent : pal.border),
          ),
          child: Text(
            '$label ($count)',
            style: TextStyle(
              color: active ? pal.onAccent : pal.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _notificationCard(BuildContext context, AppNotification item) {
    final pal = context.palette;
    final belumDibaca = !_readIds.contains(item.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.border),
      ),
      child: InkWell(
        onTap: () => _bukaDetail(item),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: pal.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.campaign_outlined,
                  color: pal.accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (belumDibaca) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: pal.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                        ],
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: belumDibaca ? pal.text : pal.textMuted,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: pal.textMuted,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _metaItem(
                          context,
                          Icons.schedule_outlined,
                          _waktuRelatif(item.createdAt),
                        ),
                        _metaItem(context, Icons.info_outline, 'Info DIGI'),
                        if (item.senderName.isNotEmpty)
                          _metaItem(
                            context,
                            Icons.person_outline,
                            item.senderName,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, color: pal.iconColor, size: 19),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaItem(BuildContext context, IconData icon, String label) {
    final pal = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: pal.textSubtle),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: pal.textSubtle, fontSize: 10)),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    final pal = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pal.surfaceAlt,
                shape: BoxShape.circle,
                border: Border.all(color: pal.border),
              ),
              child: Icon(
                Icons.notifications_none_outlined,
                color: pal.iconColor,
                size: 38,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum ada notifikasi',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: pal.text,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada kabar baru. Notifikasi diskon dan perubahan harga akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: pal.textMuted, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: pal.accent,
                foregroundColor: pal.onAccent,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const WishlistPage()),
                );
              },
              icon: const Icon(Icons.favorite_border, size: 18),
              label: const Text(
                'Lihat Wishlist',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skeletonList(BuildContext context) {
    final pal = context.palette;
    return Column(
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            height: 92,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: pal.surfaceAlt,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: pal.border),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final tema = context.watch<ThemeModeProvider>();
    final realtimeCount = context
        .watch<RealtimePromoProvider>()
        .notificationCount;

    if (_seenNotificationCount == -1) {
      _seenNotificationCount = realtimeCount;
    } else if (_seenNotificationCount != realtimeCount) {
      _seenNotificationCount = realtimeCount;
      WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
    }

    return Scaffold(
      extendBody: true,
      backgroundColor: pal.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 0),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop()) ...[
                    IconButton(
                      key: const Key('alerts-back-button'),
                      tooltip: 'Kembali',
                      onPressed: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Navigator.maybePop(context);
                      },
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 44,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.arrow_back,
                        color: pal.iconColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 2),
                  ],
                  Image.asset(
                    'assets/brand/digi_mark_320.png',
                    width: 28,
                    height: 28,
                    cacheWidth: 96,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'DIGI: DISKON GAME',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Pengaturan tampilan',
                    onPressed: _bukaProfile,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(_ikonTema(tema), color: pal.iconColor, size: 21),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<_AlertsResult>(
                future: _future,
                builder: (context, snapshot) {
                  final hasil = snapshot.data;
                  final items = hasil?.items ?? const <AppNotification>[];
                  final errorMessage =
                      hasil?.error ??
                      (snapshot.hasError
                          ? snapshot.error.toString().replaceFirst(
                              'Exception: ',
                              '',
                            )
                          : null);
                  final belumDibaca = items
                      .where((item) => !_readIds.contains(item.id))
                      .length;
                  final terfilter = _filter == _AlertFilter.semua
                      ? items
                      : items; // Backend saat ini hanya menyediakan kategori Info.
                  final groups = _kelompokkan(terfilter);

                  return RefreshIndicator(
                    color: pal.accent,
                    backgroundColor: pal.surface,
                    onRefresh: _muat,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        20,
                        14,
                        20,
                        DiscoverBottomNav.contentBottomPadding(context),
                      ),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: pal.surfaceAlt,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: pal.border),
                              ),
                              child: Icon(
                                Icons.notifications_active_outlined,
                                color: pal.accent,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Alerts',
                                    style: TextStyle(
                                      color: pal.text,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Pantau perubahan harga dan diskon game favoritmu.',
                                    style: TextStyle(
                                      color: pal.textMuted,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                  if (_readLoaded && items.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      belumDibaca > 0
                                          ? '$belumDibaca belum dibaca'
                                          : 'Semua sudah dibaca',
                                      style: TextStyle(
                                        color: pal.textMuted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _readLoaded && belumDibaca > 0
                                  ? () => _tandaiSemuaDibaca(items)
                                  : null,
                              style: TextButton.styleFrom(
                                foregroundColor: pal.accent,
                                disabledForegroundColor: pal.textSubtle,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                minimumSize: const Size(0, 40),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Tandai dibaca',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 36,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _chipFilter(
                                  context,
                                  filter: _AlertFilter.semua,
                                  label: 'Semua',
                                  count: items.length,
                                ),
                                const SizedBox(width: 8),
                                _chipFilter(
                                  context,
                                  filter: _AlertFilter.info,
                                  label: 'Info',
                                  count: items.length,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData)
                          _skeletonList(context)
                        else if (errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.notifications_off_outlined,
                                  color: pal.danger,
                                  size: 36,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  errorMessage,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: pal.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: _muat,
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Coba lagi'),
                                ),
                              ],
                            ),
                          )
                        else if (items.isEmpty)
                          _emptyState(context)
                        else
                          for (final group in groups) ...[
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 8,
                                bottom: 10,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    group.label,
                                    style: TextStyle(
                                      color: pal.textMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${group.items.length}',
                                    style: TextStyle(
                                      color: pal.textSubtle,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            for (final item in group.items)
                              _notificationCard(context, item),
                          ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DiscoverBottomNav(
        selectedIndex: 2,
        onHome: () => Navigator.maybePop(context),
        onWishlist: () => _bukaHalaman(const WishlistPage()),
        onExplore: () => _bukaHalaman(const ExplorePage()),
        onProfile: _bukaProfile,
      ),
    );
  }
}
