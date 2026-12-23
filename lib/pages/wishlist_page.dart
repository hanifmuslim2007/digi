import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../models/promo_game.dart';
import '../providers/auth_provider.dart';
import '../providers/promo_game_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/discover_bottom_nav.dart';
import 'explore_page.dart';
import 'game_detail_page.dart';
import 'profile_page.dart';

enum _WishlistFilter { semua, diskonTersedia, hargaTurun, belumDiskon }

enum _WishlistSort { terbaru, diskonTerbesar, termurah, termahal, penurunan }

class _ResolvedWish {
  const _ResolvedWish({required this.entry, required this.promo});

  final WishlistEntry entry;
  final PromoGame promo;

  double get dropAmount => entry.priceWhenAdded - promo.hargaDiskon;

  bool get hasDiscount =>
      promo.isAktif &&
      promo.hargaAwal > 0 &&
      promo.hargaDiskon > 0 &&
      promo.hargaDiskon < promo.hargaAwal &&
      promo.diskonPersen > 0;

  bool get priceDropped =>
      entry.priceWhenAdded > 0 &&
      promo.hargaDiskon > 0 &&
      promo.hargaDiskon < entry.priceWhenAdded - 0.001;

  bool get priceIncreased =>
      entry.priceWhenAdded > 0 &&
      promo.hargaDiskon > entry.priceWhenAdded + 0.001;
}

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  _WishlistFilter _filter = _WishlistFilter.semua;
  _WishlistSort _sort = _WishlistSort.terbaru;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<WishlistProvider>().bindToOwner(
        context.read<AuthProvider>().accountKey,
      );
    });
  }

  bool _cocokFilter(_ResolvedWish item) {
    return switch (_filter) {
      _WishlistFilter.semua => true,
      _WishlistFilter.diskonTersedia => item.hasDiscount,
      _WishlistFilter.hargaTurun => item.priceDropped,
      _WishlistFilter.belumDiskon => !item.hasDiscount,
    };
  }

  int _bandingkan(_ResolvedWish a, _ResolvedWish b) {
    return switch (_sort) {
      _WishlistSort.terbaru => b.entry.addedAt.compareTo(a.entry.addedAt),
      _WishlistSort.diskonTerbesar => b.promo.diskonPersen.compareTo(
        a.promo.diskonPersen,
      ),
      _WishlistSort.termurah => a.promo.hargaDiskon.compareTo(
        b.promo.hargaDiskon,
      ),
      _WishlistSort.termahal => b.promo.hargaDiskon.compareTo(
        a.promo.hargaDiskon,
      ),
      _WishlistSort.penurunan => b.dropAmount.compareTo(a.dropAmount),
    };
  }

  Future<void> _pilihUrutan() async {
    final pilihan = await showModalBottomSheet<_WishlistSort>(
      context: context,
      builder: (sheetContext) {
        final pal = sheetContext.palette;
        final opsi = <(_WishlistSort, String, IconData)>[
          (_WishlistSort.terbaru, 'Terbaru ditambahkan', Icons.schedule),
          (_WishlistSort.diskonTerbesar, 'Diskon terbesar', Icons.percent),
          (_WishlistSort.termurah, 'Harga termurah', Icons.arrow_downward),
          (_WishlistSort.termahal, 'Harga tertinggi', Icons.arrow_upward),
          (
            _WishlistSort.penurunan,
            'Penurunan harga terbaru',
            Icons.trending_down,
          ),
        ];

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Urutkan Wishlist',
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              for (final (sort, label, icon) in opsi)
                ListTile(
                  leading: Icon(icon, color: pal.iconColor),
                  title: Text(label),
                  trailing: _sort == sort
                      ? Icon(Icons.check_circle, color: pal.accent)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, sort),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (pilihan != null && mounted) {
      setState(() => _sort = pilihan);
    }
  }

  void _hapusDariWishlist(WishlistEntry entry) {
    final provider = context.read<WishlistProvider>();
    provider.remove(entry.idPromo);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${entry.promo.namaGame} dihapus dari wishlist'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => provider.restore(entry),
          ),
        ),
      );
  }

  Widget _chipFilter(
    BuildContext context, {
    required _WishlistFilter filter,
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
          padding: const EdgeInsets.symmetric(horizontal: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? pal.accent : pal.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: active ? pal.accent : pal.border),
          ),
          child: Text(
            '$label • $count',
            maxLines: 1,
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

  Widget _statusChip(BuildContext context, _ResolvedWish item) {
    final pal = context.palette;
    final (IconData icon, String label, Color color) = item.priceDropped
        ? (Icons.trending_down, 'Harga Turun', pal.success)
        : item.priceIncreased
        ? (Icons.trending_up, 'Harga Naik', pal.danger)
        : item.hasDiscount
        ? (Icons.local_offer_outlined, 'Diskon Tersedia', pal.discount)
        : (Icons.horizontal_rule, 'Harga Normal', pal.textMuted);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gameTile(BuildContext context, _ResolvedWish item) {
    final pal = context.palette;
    final promo = item.promo;
    final meta = [
      promo.platformRingkas,
      if (promo.daftarToko.isNotEmpty) promo.daftarToko.join(', '),
    ].join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.border),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => GameDetailPage(idPromo: promo.idPromo),
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  promo.gambarGame,
                  width: 62,
                  height: 62,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => SizedBox(
                    width: 62,
                    height: 62,
                    child: ColoredBox(
                      color: pal.surfaceAlt,
                      child: Icon(
                        Icons.videogame_asset_outlined,
                        color: pal.iconColor,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      promo.namaGame,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: pal.textMuted, fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _statusChip(context, item),
                        if (item.hasDiscount)
                          Text(
                            promo.labelDiskon,
                            style: TextStyle(
                              color: pal.discount,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 7,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          promo.formatHargaDiskon,
                          style: TextStyle(
                            color: pal.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (item.hasDiscount)
                          Text(
                            promo.formatHargaAwal,
                            style: TextStyle(
                              color: pal.textMuted,
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus dari wishlist',
                onPressed: () => _hapusDariWishlist(item.entry),
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                padding: EdgeInsets.zero,
                icon: Icon(Icons.favorite, color: pal.accent, size: 21),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, {required bool kategori}) {
    final pal = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pal.surfaceAlt,
              shape: BoxShape.circle,
              border: Border.all(color: pal.border),
            ),
            child: Icon(
              kategori
                  ? Icons.search_off_outlined
                  : Icons.sports_esports_outlined,
              color: pal.iconColor,
              size: 34,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            kategori
                ? 'Tidak ada game dalam kategori ini'
                : 'Wishlist kamu masih kosong',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.text,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            kategori
                ? 'Coba kategori lain atau jelajahi game terlebih dahulu.'
                : 'Simpan game yang kamu incar, lalu pantau harganya di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: pal.textMuted, fontSize: 12, height: 1.45),
          ),
          if (!kategori) ...[
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: pal.accent,
                foregroundColor: pal.onAccent,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Jelajahi Game',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _skeletonList(BuildContext context) {
    final pal = context.palette;
    return Column(
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            height: 86,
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
    final wishlist = context.watch<WishlistProvider>();
    final catalog = context.watch<PromoGameProvider>();
    final catalogById = <int, PromoGame>{
      for (final promo in catalog.promos) promo.idPromo: promo,
    };

    final resolved = wishlist.entries
        .map(
          (entry) => _ResolvedWish(
            entry: entry,
            promo: catalogById[entry.idPromo] ?? entry.promo,
          ),
        )
        .toList();

    final countDiskon = resolved.where((e) => e.hasDiscount).length;
    final countTurun = resolved.where((e) => e.priceDropped).length;
    final countBelum = resolved.where((e) => !e.hasDiscount).length;

    final visible = resolved.where(_cocokFilter).toList()..sort(_bandingkan);

    return Scaffold(
      extendBody: true,
      backgroundColor: pal.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            DiscoverBottomNav.contentBottomPadding(context),
          ),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.pop(context),
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.arrow_back, color: pal.iconColor),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wishlist',
                        style: TextStyle(
                          color: pal.text,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Game favoritmu, selalu dalam pantauan.',
                        style: TextStyle(color: pal.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${resolved.length} game tersimpan',
                        style: TextStyle(
                          color: pal.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Urutkan wishlist',
                  onPressed: _pilihUrutan,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.sort_outlined, color: pal.iconColor),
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
                      filter: _WishlistFilter.semua,
                      label: 'Semua',
                      count: resolved.length,
                    ),
                    const SizedBox(width: 8),
                    _chipFilter(
                      context,
                      filter: _WishlistFilter.diskonTersedia,
                      label: 'Diskon Tersedia',
                      count: countDiskon,
                    ),
                    const SizedBox(width: 8),
                    _chipFilter(
                      context,
                      filter: _WishlistFilter.hargaTurun,
                      label: 'Harga Turun',
                      count: countTurun,
                    ),
                    const SizedBox(width: 8),
                    _chipFilter(
                      context,
                      filter: _WishlistFilter.belumDiskon,
                      label: 'Belum Diskon',
                      count: countBelum,
                    ),
                  ],
                ),
              ),
            ),
            if (catalog.error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: pal.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pal.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off_outlined, color: pal.warning, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Data harga mungkin belum terbaru. ${catalog.error}',
                        style: TextStyle(
                          color: pal.textMuted,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (!wishlist.isLoaded)
              _skeletonList(context)
            else if (resolved.isEmpty)
              _emptyState(context, kategori: false)
            else if (visible.isEmpty)
              _emptyState(context, kategori: true)
            else
              for (final item in visible) _gameTile(context, item),
          ],
        ),
      ),
      bottomNavigationBar: DiscoverBottomNav(
        selectedIndex: 1,
        onHome: () => Navigator.pop(context),
        onExplore: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ExplorePage()),
          );
        },
        onProfile: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
          );
        },
      ),
    );
  }
}
