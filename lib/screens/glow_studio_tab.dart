import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/catalog_data.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/store_webview_panel.dart';
import '../widgets/velvet_components.dart';
import 'product_detail_screen.dart';

class GlowStudioTab extends StatefulWidget {
  final AppState state;

  const GlowStudioTab({super.key, required this.state});

  @override
  State<GlowStudioTab> createState() => _GlowStudioTabState();
}

class _GlowStudioTabState extends State<GlowStudioTab> {
  int _subTab = 0; // 0: Beauty Dupes, 1: Auto-Coupons, 2: Look-Alikes
  String _dupeCategory = 'All';
  String _couponStore = 'All';
  final _cartCtrl = TextEditingController(text: '2999');
  CouponItem? _bestAutoCoupon;
  bool _testingCoupon = false;

  @override
  void dispose() {
    _cartCtrl.dispose();
    super.dispose();
  }

  Future<void> _runAutoCouponTest() async {
    final cartTotal = double.tryParse(_cartCtrl.text.trim()) ?? 0;
    if (cartTotal <= 0) return;

    setState(() => _testingCoupon = true);
    await Future.delayed(const Duration(milliseconds: 500));

    CouponItem? best;
    double bestSaving = 0;
    for (final c in CatalogData.coupons) {
      if (_couponStore != 'All' &&
          !c.store.toLowerCase().contains(_couponStore.toLowerCase())) {
        continue;
      }
      final saving = c.computeSavings(cartTotal);
      if (saving > bestSaving) {
        bestSaving = saving;
        best = c;
      }
    }
    if (!mounted) return;
    setState(() {
      _testingCoupon = false;
      _bestAutoCoupon = best;
    });
    if (best != null && bestSaving > 0) {
      await widget.state.addSavingsToJar(bestSaving);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Auto-Applied ${best.code}! Saved ${AppState.formatInr(bestSaving)} (+added to Glow Jar) 🎉',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No matching coupon met minimum cart spend — try ₹2,500+!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'GlowDupes & AI Studio',
          style: GoogleFonts.playfairDisplay(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Luxury beauty dupes, one-tap auto coupons & aesthetic lookalikes',
          style: TextStyle(fontSize: 12.5, color: p.textSecondary),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _StudioPill(
              label: 'Beauty Dupes',
              active: _subTab == 0,
              onTap: () => setState(() => _subTab = 0),
            ),
            const SizedBox(width: 8),
            _StudioPill(
              label: 'Auto-Coupons',
              active: _subTab == 1,
              onTap: () => setState(() => _subTab = 1),
            ),
            const SizedBox(width: 8),
            _StudioPill(
              label: 'Look-Alikes',
              active: _subTab == 2,
              onTap: () => setState(() => _subTab = 2),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_subTab == 0) _buildDupesView(),
        if (_subTab == 1) _buildCouponsView(),
        if (_subTab == 2) _buildLookalikesView(),
      ],
    );
  }

  Widget _buildDupesView() {
    final p = widget.state.palette;
    final cats = ['All', 'Lips', 'Cheeks', 'Hair Tools', 'Skincare', 'Body & Scent'];
    final dupes = CatalogData.beautyDupes
        .where((d) => _dupeCategory == 'All' || d.category == _dupeCategory)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cats.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final c = cats[i];
              final sel = _dupeCategory == c;
              return GestureDetector(
                onTap: () => setState(() => _dupeCategory = c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel ? p.primary : p.softTint,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: sel ? p.primary : p.border),
                  ),
                  child: Text(
                    c,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: sel ? Colors.white : p.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        ...dupes.map((d) {
          final isSaved = widget.state.savedDupeIds.contains(d.id);
          return VelvetCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: p.heroGradient),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${d.matchPercent}% Match',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Save ${AppState.formatInr(d.amountSaved)} (${d.percentSaved}%)',
                              style: TextStyle(
                                color: p.success,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: p.primary,
                      ),
                      onPressed: () => widget.state.toggleSavedDupe(d.id),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('LUXURY SPLURGE',
                                style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black45)),
                            const SizedBox(height: 4),
                            Text(d.luxuryBrand,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: p.textSecondary)),
                            Text(d.luxuryName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(
                              AppState.formatInr(d.luxuryPrice),
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.w700,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.compare_arrows_rounded,
                          color: p.primary),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: p.success.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SMART GLOW DUPE ${d.emoji}',
                                style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: p.success)),
                            const SizedBox(height: 4),
                            Text(d.dupeBrand,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: p.success)),
                            Text(d.dupeName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(
                              AppState.formatInr(d.dupePrice),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  d.keyIngredients,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  d.whyGirlsLoveIt,
                  style: TextStyle(fontSize: 12, color: p.textSecondary),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoreAssistantBrowserScreen(
                            storeName: d.bestStore,
                            initialUrl:
                                'https://www.google.com/search?q=${Uri.encodeComponent('${d.dupeBrand} ${d.dupeName} ${d.bestStore}')}',
                            palette: p,
                            state: widget.state,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                    label: Text('Find on ${d.bestStore}'),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCouponsView() {
    final p = widget.state.palette;
    final stores = ['All', 'Nykaa', 'Myntra', 'Ajio', 'Tira', 'Amazon', 'Flipkart', 'Blinkit'];
    final cartAmount = double.tryParse(_cartCtrl.text.trim()) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VelvetCard(
          color: p.softTint.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Auto-Apply Best Coupon Simulator',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _cartCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Cart Total (₹)',
                        prefixText: '₹ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: _couponStore,
                      decoration: const InputDecoration(labelText: 'Store'),
                      items: stores
                          .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _couponStore = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: VelvetGradientButton(
                  label: 'Auto-Find & Apply Best Code ✨',
                  palette: p,
                  loading: _testingCoupon,
                  onPressed: _runAutoCouponTest,
                ),
              ),
              if (_bestAutoCoupon != null &&
                  _bestAutoCoupon!.computeSavings(cartAmount) > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.success),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: p.success),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Best Code: ${_bestAutoCoupon!.code} (${_bestAutoCoupon!.store})',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                            Text(
                              'New Checkout Total: ${AppState.formatInr(cartAmount - _bestAutoCoupon!.computeSavings(cartAmount))}',
                              style: TextStyle(
                                color: p.success,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Clipboard.setData(
                              ClipboardData(text: _bestAutoCoupon!.code));
                        },
                        child: const Text('Copy'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...CatalogData.coupons
            .where((c) =>
                _couponStore == 'All' ||
                c.store.toLowerCase().contains(_couponStore.toLowerCase()))
            .map(
              (c) => VelvetCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StoreChip(
                            storeName: c.store, colorHex: c.storeColorHex),
                        const SizedBox(width: 8),
                        Text(
                          '${c.successRate}% working',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: p.success,
                          ),
                        ),
                        const Spacer(),
                        Text(c.expiryLabel,
                            style: TextStyle(
                                fontSize: 11, color: p.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(c.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 3),
                    Text(c.description,
                        style: TextStyle(fontSize: 12, color: p.textSecondary)),
                    const SizedBox(height: 4),
                    Text(c.bankOffer,
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: p.primaryDark)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: p.softTint,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: p.primary.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            c.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: p.primaryDark,
                            ),
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: c.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Coupon ${c.code} copied for ${c.store}!')),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 15),
                          label: const Text('Copy Code'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildLookalikesView() {
    final p = widget.state.palette;
    final items = widget.state.products;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VelvetCard(
          color: p.softTint.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Look-Alike Visual Style Finder',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Spot similar aesthetics across Myntra, Ajio, Meesho, Nykaa & Amazon at up to 70% less.',
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...items.take(6).map((prod) {
          final offers = prod.storeOffers;
          final cheapest = offers.isNotEmpty
              ? offers.reduce(
                  (a, b) => a.effectivePrice < b.effectivePrice ? a : b)
              : null;
          final costliest = offers.isNotEmpty
              ? offers.reduce(
                  (a, b) => a.effectivePrice > b.effectivePrice ? a : b)
              : null;
          final spread = (costliest != null && cheapest != null)
              ? (costliest.effectivePrice - cheapest.effectivePrice)
                  .clamp(0, 999999)
                  .toDouble()
              : 0.0;
          return VelvetCard(
            margin: const EdgeInsets.only(bottom: 12),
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
                    size: 58),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prod.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      const SizedBox(height: 4),
                      if (cheapest != null)
                        Text(
                          'Best lookalike on ${cheapest.storeName} · ${AppState.formatInr(cheapest.effectivePrice)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.primaryDark,
                          ),
                        ),
                      if (spread > 100)
                        Text(
                          'Price spread across stores: save up to ${AppState.formatInr(spread)}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: p.success),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _StudioPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _StudioPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? p.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: active ? p.primary : p.primary.withValues(alpha: 0.2)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : p.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
