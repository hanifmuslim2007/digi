import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/promo_game.dart';
import '../providers/auth_provider.dart';
import '../providers/promo_game_provider.dart';
import '../providers/realtime_promo_provider.dart';
import '../widgets/cheapshark_sync_button.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/discover_bottom_nav.dart';
import '../widgets/discover_header.dart';
import '../widgets/platform_filter_row.dart';
import '../widgets/top_deals_carousel.dart';
import '../widgets/trending_drop_tile.dart';
import 'explore_page.dart';
import 'game_detail_page.dart';
import 'profile_page.dart';
import 'promo_form_page.dart';
import 'realtime_promo_page.dart';
import 'wishlist_page.dart';
import '../config/app_theme.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  static const _jumlahPerHalaman = 4;

  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  int _visibleCount = _jumlahPerHalaman;
  bool _loadingMore = false;
  DateTime? _terakhirRefresh;
  String? _signature;

  List<PromoGame> _trending(PromoGameProvider provider) {
    final topDeals = provider.topDeals;
    return provider.filteredPromos
        .where(
          (promo) => !topDeals.any((item) => item.idPromo == promo.idPromo),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_saatGulir);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final realtime = context.read<RealtimePromoProvider>();
      realtime.setRole(auth.role);
      realtime.connect();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_saatGulir);
    _scrollController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _fokusPencarian() async {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (reduceMotion) {
        _scrollController.jumpTo(0);
      } else {
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    }
    if (!mounted) return;
    _searchFocusNode.requestFocus();
  }

  void _saatGulir() {
    if (_loadingMore || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0 || position.extentAfter > 160) return;
    _muatLebihBanyak();
  }

  Future<void> _muatLebihBanyak() async {
    final provider = context.read<PromoGameProvider>();
    final trending = _trending(provider);
    final adaLokal = _visibleCount < trending.length;
    final sekarang = DateTime.now();
    final bolehRefresh =
        _terakhirRefresh == null ||
        sekarang.difference(_terakhirRefresh!) > Duration(seconds: 15);
    if (!adaLokal && !bolehRefresh) return;

    setState(() => _loadingMore = true);
    try {
      if (adaLokal) {
        await Future<void>.delayed(Duration(milliseconds: 650));
        if (!mounted) return;
        setState(() {
          _visibleCount = (_visibleCount + _jumlahPerHalaman).clamp(
            0,
            trending.length,
          );
        });
      } else {
        await provider.loadPromos();
        _terakhirRefresh = sekarang;
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _bukaDetail(BuildContext context, int idPromo) {
    _bukaHalaman(context, GameDetailPage(idPromo: idPromo));
  }

  void _bukaHalaman(BuildContext context, Widget halaman) {
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => halaman));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PromoGameProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final promos = provider.filteredPromos;
    final topDeals = provider.topDeals;
    final trending = _trending(provider);
    final trendingTampil = trending.take(_visibleCount).toList();
    final adaFilter =
        provider.query.trim().isNotEmpty || provider.platform != 'All';

    final signature =
        '${provider.query}|${provider.platform}|${trending.length}|${provider.promos.length}';
    if (signature != _signature) {
      _signature = signature;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_visibleCount != _jumlahPerHalaman || _loadingMore) {
          setState(() {
            _visibleCount = _jumlahPerHalaman;
            _loadingMore = false;
          });
        }
      });
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pal = context.palette;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        backgroundColor: pal.background,
        floatingActionButton: !isAdmin
            ? null
            : FloatingActionButton(
                backgroundColor: pal.accent,
                foregroundColor: pal.onAccent,
                tooltip: 'Tambah promo (Admin)',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => PromoFormPage()),
                  );
                },
                child: Icon(Icons.add),
              ),
        body: Stack(
          children: [
            if (isDark)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 260,
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: const Key('home-dark-purple-mix'),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF4738B9).withValues(alpha: 0.34),
                          const Color(0xFF25134D).withValues(alpha: 0.22),
                          pal.background.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.48, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: pal.accent,
                backgroundColor: pal.surface,
                onRefresh: provider.refreshPromos,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DiscoverHeader(onSearchTap: _fokusPencarian),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          8,
                          20,
                          DiscoverBottomNav.contentBottomPadding(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CustomSearchBar(
                              focusNode: _searchFocusNode,
                              onChanged: provider.setQuery,
                            ),
                            const SizedBox(height: 12),
                            PlatformFilterRow(
                              selected: provider.platform,
                              onChanged: provider.setPlatform,
                            ),
                            const SizedBox(height: 12),
                            if (isAdmin) ...[
                              CheapSharkSyncButton(),
                              const SizedBox(height: 10),
                              const _RealtimePromoEntry(),
                            ],
                            const SizedBox(height: 20),
                            if (provider.loading && promos.isEmpty)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 64),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: context.palette.accent,
                                  ),
                                ),
                              )
                            else if (provider.error != null && promos.isEmpty)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 48),
                                child: Column(
                                  children: [
                                    Text(
                                      provider.error!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: context.palette.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    OutlinedButton.icon(
                                      onPressed: provider.refreshPromos,
                                      icon: const Icon(Icons.refresh, size: 16),
                                      label: const Text('Coba lagi'),
                                    ),
                                  ],
                                ),
                              )
                            else ...[
                              if (topDeals.isNotEmpty) ...[
                                const _SectionHeading(
                                  title: 'Top Deals',
                                  action: '4 terpopuler',
                                ),
                                const SizedBox(height: 12),
                                TopDealsCarousel(
                                  promos: topDeals,
                                  onTap: (promo) =>
                                      _bukaDetail(context, promo.idPromo),
                                ),
                                const SizedBox(height: 20),
                              ],
                              _SectionHeading(
                                title: 'Trending Drops',
                                action: 'View all',
                              ),
                              const SizedBox(height: 8),
                              if (trending.isEmpty && adaFilter)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.search_off_outlined,
                                          color: context.palette.iconColor,
                                          size: 28,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Game tidak ditemukan. Coba kata kunci atau filter lain.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: context.palette.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else if (promos.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Belum ada promo. Tarik ke bawah untuk memperbarui.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: context.palette.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                )
                              else if (trendingTampil.isNotEmpty)
                                Column(
                                  children: [
                                    for (
                                      var i = 0;
                                      i < trendingTampil.length;
                                      i++
                                    ) ...[
                                      if (i > 0)
                                        Divider(
                                          height: 1,
                                          indent: 66,
                                          color: context.palette.border,
                                        ),
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => _bukaDetail(
                                          context,
                                          trendingTampil[i].idPromo,
                                        ),
                                        child: TrendingDropTile(
                                          title: trendingTampil[i].namaGame,
                                          platform:
                                              trendingTampil[i].platformRingkas,
                                          store: trendingTampil[i].daftarToko
                                              .join(', '),
                                          originalPrice:
                                              trendingTampil[i].formatHargaAwal,
                                          currentPrice: trendingTampil[i]
                                              .formatHargaDiskon,
                                          discount:
                                              trendingTampil[i].labelDiskon,
                                          imageUrl:
                                              trendingTampil[i].gambarGame,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              if (_loadingMore)
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 18),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: context.palette.accent,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Memuat promo lainnya...',
                                        style: TextStyle(
                                          color: context.palette.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (trendingTampil.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Center(
                                    child: Text(
                                      _visibleCount < trending.length
                                          ? 'Gulir bawah untuk melihat lagi'
                                          : 'Semua promo sudah ditampilkan',
                                      style: TextStyle(
                                        color: context.palette.textMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: DiscoverBottomNav(
          onWishlist: () => _bukaHalaman(context, const WishlistPage()),
          onExplore: () => _bukaHalaman(context, const ExplorePage()),
          onProfile: () => _bukaHalaman(context, const ProfilePage()),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.action});

  final String title;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.palette.text,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          action,
          style: TextStyle(color: context.palette.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

class _RealtimePromoEntry extends StatelessWidget {
  const _RealtimePromoEntry();

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final realtime = context.watch<RealtimePromoProvider>();
    final count = realtime.announcements.length;

    return Material(
      color: pal.surfaceAlt,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const RealtimePromoPage()),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: pal.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.bolt, size: 16, color: pal.onAccent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Flash Sale Realtime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (realtime.isConnected) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: pal.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Live',
                  style: TextStyle(
                    color: pal.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (count > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: pal.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: pal.onAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 18, color: pal.iconColor),
            ],
          ),
        ),
      ),
    );
  }
}
