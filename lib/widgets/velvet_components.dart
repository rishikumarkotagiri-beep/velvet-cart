import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/velvet_theme.dart';

class VelvetCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final VoidCallback? onTap;
  final double borderRadius;

  const VelvetCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color,
    this.onTap,
    this.borderRadius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: primary.withValues(alpha: 0.13),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class VelvetGradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final VelvetPalette palette;

  const VelvetGradientButton({
    super.key,
    required this.label,
    required this.palette,
    this.icon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: onPressed == null
              ? [Colors.grey.shade300, Colors.grey.shade400]
              : [palette.primary, palette.primaryDark],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: onPressed == null
            ? null
            : [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: loading ? null : onPressed,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else ...[
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VerdictBadge extends StatelessWidget {
  final BuyVerdict verdict;
  final int aiScore;

  const VerdictBadge({
    super.key,
    required this.verdict,
    required this.aiScore,
  });

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    late final String text;
    late final IconData icon;

    switch (verdict) {
      case BuyVerdict.buyNow:
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        text = 'Buy Now · $aiScore%';
        icon = Icons.verified_rounded;
        break;
      case BuyVerdict.waitForDrop:
        bg = const Color(0xFFFFFBEB);
        fg = const Color(0xFFB45309);
        text = 'Wait for Drop';
        icon = Icons.schedule_rounded;
        break;
      case BuyVerdict.fakeSaleAlert:
        bg = const Color(0xFFFFF1F2);
        fg = const Color(0xFFBE123C);
        text = 'Price Hike Alert';
        icon = Icons.trending_up_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class StoreChip extends StatelessWidget {
  final String storeName;
  final int colorHex;

  const StoreChip({
    super.key,
    required this.storeName,
    required this.colorHex,
  });

  @override
  Widget build(BuildContext context) {
    final c = Color(colorHex);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            storeName,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: c.withValues(alpha: 0.95),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sleek luxury editorial vector visual when remote product image isn't present
class ProductHeroAvatar extends StatelessWidget {
  final String emoji;
  final String? imageUrl;
  final String? category;
  final int accentHex;
  final double size;
  final int? discountPercent;

  const ProductHeroAvatar({
    super.key,
    required this.emoji,
    this.imageUrl,
    this.category,
    required this.accentHex,
    this.size = 68,
    this.discountPercent,
  });

  IconData _iconFor() {
    final cat = (category ?? '').toLowerCase();
    if (cat.contains('makeup') || emoji == '💄' || emoji == '🌸') {
      return Icons.auto_fix_high_rounded;
    }
    if (cat.contains('hair') || emoji == '💇‍♀️') return Icons.air_rounded;
    if (cat.contains('skin') || emoji == '🍓' || emoji == '✨') {
      return Icons.spa_rounded;
    }
    if (cat.contains('dress') || cat.contains('fashion') || emoji == '👗') {
      return Icons.checkroom_rounded;
    }
    if (cat.contains('ethnic') || emoji == '🪷') {
      return Icons.diamond_outlined;
    }
    if (cat.contains('bag') || emoji == '👜') {
      return Icons.work_outline_rounded;
    }
    if (cat.contains('foot') || emoji == '👟') {
      return Icons.directions_walk_rounded;
    }
    if (cat.contains('tech') || emoji == '🎧') {
      return Icons.headphones_rounded;
    }
    if (emoji == '⌚') return Icons.watch_outlined;
    if (emoji == '🥤') return Icons.local_drink_outlined;
    return Icons.shopping_bag_outlined;
  }

  Widget _vectorFallback(Color c) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            c.withValues(alpha: 0.22),
            c.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.64,
            height: size * 0.64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          Icon(_iconFor(), size: size * 0.38, color: c),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Color(accentHex);
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.26),
            border: Border.all(color: c.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: c.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: hasImage
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(size * 0.24),
                  child: Image.network(
                    imageUrl!,
                    width: size,
                    height: size,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => _vectorFallback(c),
                  ),
                )
              : _vectorFallback(c),
        ),
        if (discountPercent != null && discountPercent! > 0)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [c, const Color(0xFFBE123C)]),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '-$discountPercent%',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

void showShareDealDialog(
  BuildContext context,
  ProductItem product,
  VelvetPalette palette,
) {
  final saved = (product.mrp - product.currentBestPrice)
      .clamp(0, 999999)
      .toDouble();
  final store = product.storeOffers.isNotEmpty
      ? product.storeOffers.first.storeName
      : product.brand;
  final message = '${product.title}\n'
      'Best Price: ${AppState.formatInr(product.currentBestPrice)} '
      '(MRP ${AppState.formatInr(product.mrp)} · ${product.discountPercent}% OFF)\n'
      'Saving ${AppState.formatInr(saved)} on $store via VelvetCart';

  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProductHeroAvatar(
              emoji: product.emoji,
              imageUrl: product.imageUrl,
              category: product.category,
              accentHex: product.accentHex,
              size: 72,
              discountPercent: product.discountPercent,
            ),
            const SizedBox(height: 12),
            Text(
              product.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.playfairDisplay(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppState.formatInr(product.currentBestPrice),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: palette.primaryDark,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppState.formatInr(product.mrp),
                  style: TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Save ${AppState.formatInr(saved)} on $store',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: palette.success,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: message));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Deal copied!')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      SharePlus.instance.share(ShareParams(text: message));
                    },
                    icon: const Icon(Icons.share_rounded, size: 16),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
