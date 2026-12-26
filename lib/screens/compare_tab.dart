import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/catalog_data.dart';
import '../models/models.dart';
import '../services/app_state.dart';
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
  String _search = '';
  String _category = 'All';
  bool _onlySafeDeals = false;
  String _selectedRoute = CatalogData.flightRoutes.keys.first;
  String _cabPickup = 'Indiranagar 100ft Rd → Koramangala';

  final List<String> _sections = const [
    'Products',
    'Alerts',
    'Grocery',
    'Travel',
    'Rides',
  ];

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'Track & Compare Hub',
          style: GoogleFonts.playfairDisplay(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Cross-store comparison, price alerts, groceries, flights & rides',
          style: TextStyle(fontSize: 12.5, color: p.textSecondary),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _sections.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final active = _section == i;
              return ChoiceChip(
                label: Text(_sections[i]),
                selected: active,
                selectedColor: p.primary,
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : p.textPrimary,
                ),
                onSelected: (_) => setState(() => _section = i),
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

    final filtered = all.where((item) {
      if (_category != 'All' && item.category != _category) return false;
      if (_onlySafeDeals && item.buyVerdict == BuyVerdict.fakeSaleAlert) {
        return false;
      }
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        return item.title.toLowerCase().contains(q) ||
            item.brand.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: (v) => setState(() => _search = v.trim()),
          decoration: InputDecoration(
            hintText: 'Super Browse across Nykaa, Myntra, Amazon...',
            prefixIcon: Icon(Icons.search_rounded, color: p.primary),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (ctx, i) {
              final cat = categories[i];
              final sel = _category == cat;
              return FilterChip(
                label: Text(cat),
                selected: sel,
                selectedColor: p.softTint,
                onSelected: (_) => setState(() => _category = cat),
              );
            },
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: const Text(
            'Fake-Sale Guard (Hide inflated MRP tricks)',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          value: _onlySafeDeals,
          activeThumbColor: p.primary,
          onChanged: (v) => setState(() => _onlySafeDeals = v),
        ),
        const SizedBox(height: 6),
        ...filtered.map(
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
                  accentHex: prod.accentHex,
                  size: 62,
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
                      'Live Price Watchdog',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap check to scan store prices & trigger pending drops!',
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
                            ? 'Target hit! ${hit.brand} dropped to ${AppState.formatInr(hit.currentPrice)}!'
                            : 'All watched items are currently monitored!',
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
                'No price alerts yet. Open any product and tap "Watch Price"!',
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
                  Text(a.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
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
                                    ? '🎉 Target Reached!'
                                    : '⏳ Watching ${a.storeName}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: a.triggered ? p.success : p.warning,
                                ),
                              ),
                            ),
                          ],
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
                '10-Min Grocery & Skincare Basket Compare',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Comparing: Matcha Powder, Greek Yogurt, Micellar Water, Berries & Sheet Masks (5 items)',
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...CatalogData.groceryBasketQuotes.map((q) => _QuoteCard(quote: q, state: widget.state)),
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
          decoration: const InputDecoration(prefixIcon: Icon(Icons.flight_takeoff)),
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
          'Boutique Girls Getaway Hotels',
          style: GoogleFonts.playfairDisplay(
              fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...CatalogData.hotelQuotes.map((q) => _QuoteCard(quote: q, state: widget.state)),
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
            labelText: 'Route (Compare Uber, Ola, Rapido, BluSmart)',
            prefixIcon: Icon(Icons.local_taxi_rounded, color: p.primary),
          ),
        ),
        const SizedBox(height: 12),
        ...CatalogData.rideQuotes.map((q) => _QuoteCard(quote: q, state: widget.state)),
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
                            'Best quote locked on ${quote.provider} (${AppState.formatInr(quote.price)}) ✨')),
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
