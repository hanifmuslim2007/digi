import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../models/promo_game.dart';
import '../providers/promo_game_provider.dart';
import '../providers/realtime_promo_provider.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/discover_bottom_nav.dart';
import '../widgets/trending_drop_tile.dart';
import 'alerts_page.dart';
import 'game_detail_page.dart';
import 'profile_page.dart';
import 'wishlist_page.dart';

enum _ExploreSort { diskonTerbesar, termurah }

/// Pusat pencarian game yang dipisahkan dari Home agar halaman utama
/// tidak penuh oleh kontrol pencarian, pengurutan, dan filter.
///
/// Data yang dicari adalah katalog promo yang sama dengan Home (hasil
/// sinkronisasi CheapShark dan input manual admin di MySQL). Urutan dan
/// filter diterapkan lokal di halaman ini berdasarkan state provider,
/// tanpa mengubah query pencarian pada PromoGameProvider yang dipakai
/// halaman Discover.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  _ExploreSort _sort = _ExploreSort.diskonTerbesar;
  double? _maxPrice;
  int _minRating = 0;

  static const List<double?> _priceOptions = <double?>[
    null,
    50000,
    100000,
    200000,
    500000,
  ];
  static const List<int> _ratingOptions = <int>[0, 60, 75, 85];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PromoGame> _hasil(PromoGameProvider provider) {
    var items = provider.promos.where((promo) => promo.isAktif).toList();

    final keyword = _query.trim().toLowerCase();
    if (keyword.isNotEmpty) {
      items = items
          .where(
            (promo) =>
                promo.namaGame.toLowerCase().contains(keyword) ||
                promo.platform.toLowerCase().contains(keyword) ||
                promo.toko.toLowerCase().contains(keyword) ||
                promo.genre.toLowerCase().contains(keyword),
          )
          .toList();
    }

    final maxPrice = _maxPrice;
    if (maxPrice != null) {
      items = items.where((promo) => promo.hargaDiskon <= maxPrice).toList();
    }

    if (_minRating > 0) {
      items = items
          .where((promo) => (promo.ratingEfektif ?? -1) >= _minRating)
          .toList();
    }

    switch (_sort) {
      case _ExploreSort.diskonTerbesar:
        items.sort((a, b) {
          final selisihDiskon = b.diskonPersen.compareTo(a.diskonPersen);
          return selisihDiskon != 0
              ? selisihDiskon
              : a.hargaDiskon.compareTo(b.hargaDiskon);
        });
      case _ExploreSort.termurah:
        items.sort((a, b) {
          final selisihHarga = a.hargaDiskon.compareTo(b.hargaDiskon);
          return selisihHarga != 0
              ? selisihHarga
              : b.diskonPersen.compareTo(a.diskonPersen);
        });
    }
    return items;
  }

  void _aturUlangFilter() {
    _searchController.clear();
    setState(() {
      _query = '';
      _sort = _ExploreSort.diskonTerbesar;
      _maxPrice = null;
      _minRating = 0;
    });
  }

  void _bukaDetail(BuildContext context, int idPromo) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => GameDetailPage(idPromo: idPromo)),
    );
  }

  void _bukaAlerts(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const AlertsPage()),
    );
  }

  Widget _labelBagian(AppPalette pal, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        teks,
        style: TextStyle(
          color: pal.text,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _chip(
    AppPalette pal, {
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: pal.accent,
      backgroundColor: pal.surface,
      side: BorderSide(color: pal.border),
      labelStyle: TextStyle(
        color: selected ? pal.onAccent : pal.text,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => onSelected(),
    );
  }

  Widget _badgeNotifikasi(BuildContext context, AppPalette pal, int count) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: () => _bukaAlerts(context),
          icon: const Icon(Icons.notifications_none),
        ),
        if (count > 0)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pal.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: TextStyle(
                  color: pal.onAccent,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final provider = context.watch<PromoGameProvider>();
    final notificationCount = context
        .watch<RealtimePromoProvider>()
        .notificationCount;
    final hasil = _hasil(provider);

    return Scaffold(
      backgroundColor: pal.background,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: pal.background,
        foregroundColor: pal.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Explore',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        actions: [_badgeNotifikasi(context, pal, notificationCount)],
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: pal.accent,
          backgroundColor: pal.surface,
          onRefresh: provider.loadPromos,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              DiscoverBottomNav.contentBottomPadding(context),
            ),
            children: [
              CustomSearchBar(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 18),
              _labelBagian(pal, 'Urutkan'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(
                    pal,
                    label: 'Diskon terbesar',
                    selected: _sort == _ExploreSort.diskonTerbesar,
                    onSelected: () =>
                        setState(() => _sort = _ExploreSort.diskonTerbesar),
                  ),
                  _chip(
                    pal,
                    label: 'Termurah',
                    selected: _sort == _ExploreSort.termurah,
                    onSelected: () =>
                        setState(() => _sort = _ExploreSort.termurah),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _labelBagian(pal, 'Harga maksimal'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final harga in _priceOptions) ...[
                      if (_priceOptions.indexOf(harga) > 0)
                        const SizedBox(width: 8),
                      _chip(
                        pal,
                        label: harga == null
                            ? 'Semua harga'
                            : '≤ ${PromoGame.formatRupiah(harga)}',
                        selected: _maxPrice == harga,
                        onSelected: () => setState(() => _maxPrice = harga),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _labelBagian(pal, 'Rating minimum'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final rating in _ratingOptions)
                    _chip(
                      pal,
                      label: rating == 0 ? 'Semua rating' : '★ $rating+',
                      selected: _minRating == rating,
                      onSelected: () => setState(() => _minRating = rating),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                '${hasil.length} game ditemukan',
                style: TextStyle(
                  color: pal.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (provider.loading && provider.promos.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.error != null && provider.promos.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Text(
                        provider.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: pal.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: provider.loadPromos,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                )
              else if (hasil.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_outlined,
                        color: pal.iconColor,
                        size: 32,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        provider.promos.isEmpty
                            ? 'Belum ada game pada katalog.'
                            : 'Tidak ada game yang cocok dengan filter.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: pal.textMuted,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                      if (provider.promos.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: _aturUlangFilter,
                          icon: const Icon(Icons.filter_alt_off_outlined),
                          label: const Text('Atur ulang filter'),
                        ),
                      ],
                    ],
                  ),
                )
              else
                for (var i = 0; i < hasil.length; i++) ...[
                  if (i > 0) Divider(height: 1, indent: 66, color: pal.border),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _bukaDetail(context, hasil[i].idPromo),
                    child: TrendingDropTile(
                      title: hasil[i].namaGame,
                      platform: hasil[i].labelRating.isEmpty
                          ? hasil[i].platformRingkas
                          : '${hasil[i].platformRingkas} ${hasil[i].labelRating}',
                      store: hasil[i].daftarToko.join(', '),
                      originalPrice: hasil[i].formatHargaAwal,
                      currentPrice: hasil[i].formatHargaDiskon,
                      discount: hasil[i].labelDiskon,
                      imageUrl: hasil[i].gambarGame,
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: DiscoverBottomNav(
        selectedIndex: 2,
        onHome: () => Navigator.pop(context),
        onWishlist: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const WishlistPage()),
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
