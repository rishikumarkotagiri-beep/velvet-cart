import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/catalog_data.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/search_service.dart';
import '../widgets/store_webview_panel.dart';
import '../widgets/velvet_components.dart';
import 'product_detail_screen.dart';

class CompareTab extends StatefulWidget {
  final AppState state;

  const CompareTab({super.key, required this.state});

  @override
  State<CompareTab> createState() => _CompareTabState();
}

class _CompareTabState extends State<CompareTab> {
  int _section = 0; // 0: Products, 1: Alerts, 2: Grocery, 3: Travel, 4: Rides
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _category = 'All';
  bool _onlySafeDeals = false;
  bool _searchingLive = false;
  List<ProductItem> _liveResults = [];
  String _lastSyncedQuery = '';
  Timer? _debounce;

  String _selectedRoute = CatalogData.flightRoutes.keys.first;
  String _cabPickup = 'Indiranagar 100ft Rd → Koramangala';

  final List<String> _sections = const [
    'Search & Compare',
    'Alerts',
    'Grocery',
    'Travel',
    'Rides',
  ];

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onAppStateChanged);
  }

  void _onAppStateChanged() {
    final extQuery = widget.state.activeSearchQuery;
    if (extQuery.isNotEmpty && extQuery != _lastSyncedQuery) {
      _lastSyncedQuery = extQuery;
      _searchCtrl.text = extQuery;
      setState(() {
        _section = 0;
        _search = extQuery;
        _category = 'All';
      });
      _runLiveSearch(extQuery);
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_onAppStateChanged);
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    final trimmed = value.trim();
    setState(() {
      _search = trimmed;
      if (trimmed.isEmpty) {
        _liveResults = [];
        _searchingLive = false;
      }
    });
    _debounce?.cancel();
    if (trimmed.length >= 2) {
      _debounce = Timer(const Duration(milliseconds: 450), () {
        _runLiveSearch(trimmed);
      });
    }
  }

  Future<void> _runLiveSearch(String query) async {
    final q = query.trim();
    if (q.length < 2) return;
    setState(() => _searchingLive = true);
    final results = await SearchService.searchLiveProducts(q);
    if (!mounted || _search.trim() != q) return;
    setState(() {
      _searchingLive = false;
      _liveResults = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'Search & Compare',
          style: GoogleFonts.playfairDisplay(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Compare prices across Indian stores, groceries, flights & rides',
          style: TextStyle(fontSize: 12.5, color: p.textSecondary),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _sections.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final active = _section == i;
              return GestureDetector(
                onTap: () => setState(() => _section = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? p.primary : p.softTint,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: active ? p.primary : p.border,
                    ),
                  ),
                  child: Text(
                    _sections[i],
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : p.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        if (_section == 0) _buildProductsView(),
        if (_section == 1) _buildAlertsView(),
        if (_section == 2) _buildGroceryView(),
        if (_section == 3) _buildTravelView(),
        if (_section == 4) _buildRidesView(),
      ],
    );
  }

  Widget _buildProductsView() {
    final p = widget.state.palette;
    final all = widget.state.products;
    final categories = <String>{'All', ...all.map((e) => e.category)}.toList();

    final localMatches = all.where((item) {
      if (_category != 'All' && item.category != _category) return false;
      if (_onlySafeDeals && item.buyVerdict == BuyVerdict.fakeSaleAlert) {
        return false;
      }
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        return item.title.toLowerCase().contains(q) ||
            item.brand.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q) ||
            item.tags.any((t) => t.toLowerCase().contains(q));
      }
      return true;
    }).toList();

    final combined = _search.isNotEmpty
        ? [
            ...localMatches,
            ..._liveResults.where((lr) => !localMatches
                .any((lm) => lm.title.toLowerCase() == lr.title.toLowerCase())),
          ]
        : localMatches;

    final storeSearches = [
      ('Amazon', 0xFFFF9900, 'https://www.amazon.in/s?k=${Uri.encodeComponent(_search)}'),
      ('Flipkart', 0xFF2874F0, 'https://www.flipkart.com/search?q=${Uri.encodeComponent(_search)}'),
      ('Nykaa', 0xFFFC2779, 'https://www.nykaa.com/search/result/?q=${Uri.encodeComponent(_search)}'),
      ('Myntra', 0xFFFF3F6C, 'https://www.myntra.com/${Uri.encodeComponent(_search.replaceAll(' ', '-'))}'),
      ('Ajio', 0xFF2C4152, 'https://www.ajio.com/search/?text=${Uri.encodeComponent(_search)}'),
      ('Meesho', 0xFFF43397, 'https://www.meesho.com/search?q=${Uri.encodeComponent(_search)}'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                onChanged: _onQueryChanged,
                onSubmitted: (v) => _runLiveSearch(v),
                decoration: InputDecoration(
                  hintText: 'Search anything (e.g. ram, air fryer, lipstick)...',
                  prefixIcon: Icon(Icons.search_rounded, color: p.primary),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            _onQueryChanged('');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            VelvetGradientButton(
              label: 'Go',
              palette: p,
              loading: _searchingLive,
              onPressed: () => _runLiveSearch(_searchCtrl.text),
            ),
          ],
        ),
        if (_searchingLive) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(color: p.primary, minHeight: 3),
          ),
        ],
        const SizedBox(height: 10),
        if (_search.isNotEmpty) ...[
          Text(
            'Compare "$_search" live on stores:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: storeSearches.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final (name, hex, url) = storeSearches[i];
                return ActionChip(
                  avatar: CircleAvatar(
                    backgroundColor: Color(hex),
                    radius: 8,
                    child: Text(
                      name[0],
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                  label: Text(name),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StoreAssistantBrowserScreen(
                        storeName: name,
                        initialUrl: url,
                        palette: p,
                        state: widget.state,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ] else ...[
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final cat = categories[i];
                final sel = _category == cat;
                return GestureDetector(
                  onTap: () => setState(() => _category = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sel ? p.softTint : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: sel ? p.primary : p.border,
                      ),
                    ),
                    child: Text(
                      cat,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: sel ? p.primaryDark : p.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text(
              'Hide Price Hike Alerts',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            value: _onlySafeDeals,
            activeThumbColor: p.primary,
            onChanged: (v) => setState(() => _onlySafeDeals = v),
          ),
        ],
        const SizedBox(height: 6),
        if (combined.isEmpty && !_searchingLive)
          VelvetCard(
            child: Column(
              children: [
                Icon(Icons.search_rounded, size: 38, color: p.primary),
                const SizedBox(height: 8),
                Text(
                  'Tap Go to search "$_search" live across stores',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                VelvetGradientButton(
                  label: 'Search "$_search" Live',
                  palette: p,
                  onPressed: () => _runLiveSearch(_searchCtrl.text),
                ),
              ],
            ),
          )
        else
          ...combined.map(
            (prod) => VelvetCard(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ProductDetailScreen(state: widget.state, product: prod),
                ),
              ),
              child: Row(
                children: [
                  ProductHeroAvatar(
                    emoji: prod.emoji,
                    imageUrl: prod.imageUrl,
                    category: prod.category,
                    accentHex: prod.accentHex,
                    size: 64,
                    discountPercent: prod.discountPercent,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        VerdictBadge(
                          verdict: prod.buyVerdict,
                          aiScore: prod.aiScore,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          prod.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13.5),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              AppState.formatInr(prod.currentBestPrice),
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: p.primaryDark,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppState.formatInr(prod.mrp),
                              style: TextStyle(
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough,
                                color: p.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${prod.storeOffers.length} stores',
                              style: TextStyle(
                                  fontSize: 11.5, color: p.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.textSecondary),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAlertsView() {
    final p = widget.state.palette;
    final alerts = widget.state.alerts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VelvetCard(
          color: p.softTint.withValues(alpha: 0.6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price Drop Watchdog',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Check live prices across your watched items',
                      style: TextStyle(fontSize: 12, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              VelvetGradientButton(
                label: 'Scan Drops',
                icon: Icons.bolt_rounded,
                palette: p,
                onPressed: () async {
                  final hit = await widget.state.checkLivePriceDrops();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        hit != null
                            ? 'Target hit! ${hit.brand} dropped to ${AppState.formatInr(hit.currentPrice)}'
                            : 'All watched items are currently monitored.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (alerts.isEmpty)
          VelvetCard(
            child: Center(
              child: Text(
                'No price alerts yet. Open any product to set a target price.',
                style: TextStyle(color: p.textSecondary),
              ),
            ),
          )
        else
          ...alerts.map(
            (a) => VelvetCard(
              margin: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: p.softTint,
                    child: Icon(
                      a.triggered
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                      color: a.triggered ? p.success : p.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: a.triggered
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            a.triggered
                                ? 'Target Reached'
                                : 'Watching ${a.storeName}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: a.triggered ? p.success : p.warning,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          a.productTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Now: ${AppState.formatInr(a.currentPrice)} · Target: ${AppState.formatInr(a.targetPrice)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: p.danger),
                    onPressed: () => widget.state.deleteAlert(a.id),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildGroceryView() {
    final p = widget.state.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VelvetCard(
          color: p.softTint.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick-Commerce Basket Compare',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Comparing daily skincare & pantry essentials across Zepto, Blinkit, Instamart & BigBasket',
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...CatalogData.groceryBasketQuotes
            .map((q) => _QuoteCard(quote: q, state: widget.state)),
      ],
    );
  }

  Widget _buildTravelView() {
    final quotes = CatalogData.flightRoutes[_selectedRoute] ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Flight Fare Compare',
          style: GoogleFonts.playfairDisplay(
              fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedRoute,
          decoration:
              const InputDecoration(prefixIcon: Icon(Icons.flight_takeoff)),
          items: CatalogData.flightRoutes.keys
              .map((r) => DropdownMenuItem(value: r, child: Text(r)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedRoute = v);
          },
        ),
        const SizedBox(height: 12),
        ...quotes.map((q) => _QuoteCard(quote: q, state: widget.state)),
        const SizedBox(height: 14),
        Text(
          'Boutique Stays & Resorts',
          style: GoogleFonts.playfairDisplay(
              fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...CatalogData.hotelQuotes
            .map((q) => _QuoteCard(quote: q, state: widget.state)),
      ],
    );
  }

  Widget _buildRidesView() {
    final p = widget.state.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: TextEditingController(text: _cabPickup),
          onChanged: (v) => _cabPickup = v,
          decoration: InputDecoration(
            labelText: 'Route (Uber, Ola, Rapido, BluSmart)',
            prefixIcon: Icon(Icons.local_taxi_rounded, color: p.primary),
          ),
        ),
        const SizedBox(height: 12),
        ...CatalogData.rideQuotes
            .map((q) => _QuoteCard(quote: q, state: widget.state)),
      ],
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final QuickCompareQuote quote;
  final AppState state;

  const _QuoteCard({required this.quote, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = state.palette;
    return VelvetCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StoreChip(
                        storeName: quote.provider, colorHex: quote.colorHex),
                    const SizedBox(width: 8),
                    if (quote.isCheapest)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          quote.badge,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF047857),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  quote.eta,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  quote.extraNote,
                  style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppState.formatInr(quote.price),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: quote.isCheapest ? p.success : p.primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Selected ${quote.provider} (${AppState.formatInr(quote.price)})')),
                  );
                },
                child: const Text('Select'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
