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
  bool _notifyEmail = true;
  bool _notifyPush = true;

  @override
  void initState() {
    super.initState();
    _targetPrice = (widget.product.currentBestPrice * 0.88 / 10).round() * 10.0;
    if (_targetPrice < widget.product.lowestEverPrice) {
      _targetPrice = widget.product.lowestEverPrice;
    }
  }

  Future<void> _saveAlert() async {
    final alert = await widget.state.createOrUpdateAlert(
      product: widget.product,
      targetPrice: _targetPrice,
      notifyEmail: _notifyEmail,
      notifyPush: _notifyPush,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alert.triggered
              ? 'Price is already at or below ${AppState.formatInr(_targetPrice)}! Deal active!'
              : 'Price alert set for ${AppState.formatInr(_targetPrice)} on ${widget.product.title} 🔔',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    final prod = widget.product;
    final lookalikes = widget.state.products
        .where((item) => prod.lookalikeIds.contains(item.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(prod.brand),
        actions: [
          IconButton(
            tooltip: 'Girl Math Card',
            icon: Icon(Icons.auto_awesome, color: p.primary),
            onPressed: () => showGirlMathShareDialog(context, prod, p),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          // Product Overview Hero
          VelvetCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductHeroAvatar(
                      emoji: prod.emoji,
                      imageUrl: prod.imageUrl,
                      accentHex: prod.accentHex,
                      size: 76,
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
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 18,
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
                                '${prod.rating} (${prod.reviewCount} reviews)',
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
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: p.subtleGradient),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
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
                              fontSize: 15,
                              decoration: TextDecoration.lineThrough,
                              color: p.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          OutlinedButton.icon(
                            onPressed: () =>
                                showGirlMathShareDialog(context, prod, p),
                            icon: const Icon(Icons.ios_share_rounded, size: 15),
                            label: const Text('Girl Math'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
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
          const SizedBox(height: 16),

          // 90-Day Price History Graph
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

          // Set Target Price Drop Alert
          VelvetCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.notifications_active_rounded, color: p.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Set Price Drop Alert',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Notify me when price drops to:',
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                    Text(
                      AppState.formatInr(_targetPrice),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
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
                      label: Text('Lowest (${AppState.formatInr(prod.lowestEverPrice)})'),
                      onPressed: () =>
                          setState(() => _targetPrice = prod.lowestEverPrice),
                    ),
                    ActionChip(
                      label: const Text('-15% Drop'),
                      onPressed: () => setState(() => _targetPrice =
                          (prod.currentBestPrice * 0.85 / 10).round() * 10.0),
                    ),
                    ActionChip(
                      label: const Text('-25% Drop'),
                      onPressed: () => setState(() => _targetPrice =
                          (prod.currentBestPrice * 0.75 / 10).round() * 10.0),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('Push Alert',
                            style: TextStyle(fontSize: 12)),
                        value: _notifyPush,
                        activeColor: p.primary,
                        onChanged: (v) =>
                            setState(() => _notifyPush = v ?? true),
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('Email Alert',
                            style: TextStyle(fontSize: 12)),
                        value: _notifyEmail,
                        activeColor: p.primary,
                        onChanged: (v) =>
                            setState(() => _notifyEmail = v ?? true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: VelvetGradientButton(
                    label: 'Watch Price & Save Alert',
                    icon: Icons.favorite_border_rounded,
                    palette: p,
                    onPressed: _saveAlert,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Cross-Store Price Comparison + Seller Authenticity Check
          Text(
            'Compare Across Stores & Seller Trust',
            style: GoogleFonts.playfairDisplay(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...prod.storeOffers.map(
            (offer) => VelvetCard(
              margin: const EdgeInsets.only(bottom: 12),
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
                      if (offer.isVerifiedOfficial)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.verified_user_rounded,
                                  size: 12, color: Color(0xFF059669)),
                              const SizedBox(width: 4),
                              Text(
                                'Official · ${offer.sellerRating}★',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF047857),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Risky Seller · ${offer.sellerRating}★',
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
                  const SizedBox(height: 8),
                  Text(
                    'Seller: ${offer.sellerName} · Delivery: ${offer.deliveryEta}',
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
                                      'Coupon ${offer.couponCode} copied (-${AppState.formatInr(offer.couponDiscount)})!'),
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
                          icon: const Icon(Icons.open_in_browser_rounded,
                              size: 16),
                          label: const Text('Shop Smart',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (lookalikes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Look-Alikes & Pairings Girls Love',
              style: GoogleFonts.playfairDisplay(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 136,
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
