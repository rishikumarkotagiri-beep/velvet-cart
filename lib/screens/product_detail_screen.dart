import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/price_history_chart.dart';
import '../widgets/store_webview_panel.dart';
import '../widgets/velvet_components.dart';

class ProductDetailScreen extends StatefulWidget {
  final AppState state;
  final ProductItem product;

  const ProductDetailScreen({
    super.key,
    required this.state,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late double _targetPrice;

  @override
  void initState() {
    super.initState();
    _targetPrice =
        (widget.product.currentBestPrice * 0.88 / 10).round() * 10.0;
    if (_targetPrice < widget.product.lowestEverPrice) {
      _targetPrice = widget.product.lowestEverPrice;
    }
  }

  Future<void> _saveAlert() async {
    final alert = await widget.state.createOrUpdateAlert(
      product: widget.product,
      targetPrice: _targetPrice,
      notifyEmail: true,
      notifyPush: true,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alert.triggered
              ? 'Price is already at or below ${AppState.formatInr(_targetPrice)}!'
              : 'Price alert set for ${AppState.formatInr(_targetPrice)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    final prod = widget.product;
    final sortedOffers = [...prod.storeOffers]
      ..sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
    final lookalikes = widget.state.products
        .where((item) => prod.lookalikeIds.contains(item.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(prod.brand),
        actions: [
          IconButton(
            tooltip: 'Share Deal',
            icon: Icon(Icons.share_rounded, color: p.primary),
            onPressed: () => showShareDealDialog(context, prod, p),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Clean Product Header Card
          VelvetCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductHeroAvatar(
                      emoji: prod.emoji,
                      imageUrl: prod.imageUrl,
                      category: prod.category,
                      accentHex: prod.accentHex,
                      size: 84,
                      discountPercent: prod.discountPercent,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VerdictBadge(
                              verdict: prod.buyVerdict, aiScore: prod.aiScore),
                          const SizedBox(height: 8),
                          Text(
                            prod.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 17,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 16, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 4),
                              Text(
                                '${prod.rating.toStringAsFixed(1)} (${prod.reviewCount} reviews)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: p.subtleGradient),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            AppState.formatInr(prod.currentBestPrice),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: p.primaryDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            AppState.formatInr(prod.mrp),
                            style: TextStyle(
                              fontSize: 14,
                              decoration: TextDecoration.lineThrough,
                              color: p.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          if (prod.discountPercent > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${prod.discountPercent}% OFF',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.success,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        prod.verdictReason,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Compare Across Stores RIGHT BELOW Product Header
          Row(
            children: [
              Text(
                'Compare Stores',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: p.softTint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${sortedOffers.length} offers',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: p.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...sortedOffers.asMap().entries.map((entry) {
            final idx = entry.key;
            final offer = entry.value;
            final isBest = idx == 0 && offer.isVerifiedOfficial;
            return VelvetCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StoreChip(
                        storeName: offer.storeName,
                        colorHex: offer.storeColorHex,
                      ),
                      const SizedBox(width: 8),
                      if (isBest)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Lowest Verified',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: p.success,
                            ),
                          ),
                        )
                      else if (!offer.isVerifiedOfficial)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Unverified · ${offer.sellerRating}★',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFBE123C),
                            ),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        AppState.formatInr(offer.effectivePrice),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: p.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${offer.sellerName} · ${offer.sellerRating}★ · Delivery: ${offer.deliveryEta}',
                    style: TextStyle(fontSize: 12, color: p.textSecondary),
                  ),
                  if (offer.authenticityWarning != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shield_outlined,
                              color: Color(0xFFE11D48), size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              offer.authenticityWarning!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF9F1239),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (offer.couponCode != null)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: offer.couponCode!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Coupon ${offer.couponCode} copied (-${AppState.formatInr(offer.couponDiscount)})'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.local_offer_outlined,
                                size: 15),
                            label: Text(
                              '${offer.couponCode} (-${AppState.formatInr(offer.couponDiscount)})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      if (offer.couponCode != null) const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StoreAssistantBrowserScreen(
                                  storeName: offer.storeName,
                                  initialUrl: offer.productUrl,
                                  palette: p,
                                  state: widget.state,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Shop Store',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),

          // 3. Smooth 90-Day Price History Graph
          VelvetCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Price History Graph',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                PriceHistoryChart(
                  history: prod.priceHistory,
                  averagePrice: prod.averagePrice,
                  lowestEverPrice: prod.lowestEverPrice,
                  palette: p,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatBox(
                      label: 'Lowest Ever',
                      value: AppState.formatInr(prod.lowestEverPrice),
                      color: p.success,
                    ),
                    const SizedBox(width: 8),
                    _StatBox(
                      label: '90D Average',
                      value: AppState.formatInr(prod.averagePrice),
                      color: p.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    _StatBox(
                      label: 'Peak MRP',
                      value: AppState.formatInr(prod.highestPrice),
                      color: p.danger,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. Compact Price Drop Alert Setter
          VelvetCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.notifications_active_outlined,
                        color: p.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Price Drop Alert',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      AppState.formatInr(_targetPrice),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: p.primaryDark,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _targetPrice.clamp(
                      prod.lowestEverPrice * 0.75, prod.highestPrice),
                  min: (prod.lowestEverPrice * 0.75).roundToDouble(),
                  max: prod.highestPrice.roundToDouble(),
                  activeColor: p.primary,
                  onChanged: (v) =>
                      setState(() => _targetPrice = (v / 10).round() * 10.0),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: Text(
                          'Lowest (${AppState.formatInr(prod.lowestEverPrice)})'),
                      onPressed: () =>
                          setState(() => _targetPrice = prod.lowestEverPrice),
                    ),
                    ActionChip(
                      label: const Text('-15% Drop'),
                      onPressed: () => setState(() => _targetPrice =
                          (prod.currentBestPrice * 0.85 / 10).round() * 10.0),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: VelvetGradientButton(
                    label: 'Notify Me at ${AppState.formatInr(_targetPrice)}',
                    icon: Icons.notifications_none_rounded,
                    palette: p,
                    onPressed: _saveAlert,
                  ),
                ),
              ],
            ),
          ),

          if (lookalikes.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Similar Picks & Pairings',
              style: GoogleFonts.playfairDisplay(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: lookalikes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) {
                  final l = lookalikes[i];
                  return SizedBox(
                    width: 230,
                    child: VelvetCard(
                      padding: const EdgeInsets.all(12),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(
                            state: widget.state,
                            product: l,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          ProductHeroAvatar(
                            emoji: l.emoji,
                            imageUrl: l.imageUrl,
                            category: l.category,
                            accentHex: l.accentHex,
                            size: 54,
                            discountPercent: l.discountPercent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l.brand,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: p.primary,
                                  ),
                                ),
                                Text(
                                  l.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppState.formatInr(l.currentBestPrice),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w800,
                                    color: p.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
