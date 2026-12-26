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
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final box = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: primary.withValues(alpha: 0.14),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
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
    return box;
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
                  color: palette.primary.withValues(alpha: 0.32),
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
        text = 'Buy Now • $aiScore%';
        icon = Icons.verified_rounded;
        break;
      case BuyVerdict.waitForDrop:
        bg = const Color(0xFFFFFBEB);
        fg = const Color(0xFFB45309);
        text = 'Wait for Drop';
        icon = Icons.hourglass_top_rounded;
        break;
      case BuyVerdict.fakeSaleAlert:
        bg = const Color(0xFFFFF1F2);
        fg = const Color(0xFFBE123C);
        text = 'Fake Sale Alert';
        icon = Icons.warning_amber_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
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

class ProductHeroAvatar extends StatelessWidget {
  final String emoji;
  final String? imageUrl;
  final int accentHex;
  final double size;
  final int? discountPercent;

  const ProductHeroAvatar({
    super.key,
    required this.emoji,
    this.imageUrl,
    required this.accentHex,
    this.size = 68,
    this.discountPercent,
  });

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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                c.withValues(alpha: 0.18),
                c.withValues(alpha: 0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            border: Border.all(color: c.withValues(alpha: 0.22)),
          ),
          alignment: Alignment.center,
          child: hasImage
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(size * 0.26),
                  child: Image.network(
                    imageUrl!,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Text(
                      emoji,
                      style: TextStyle(fontSize: size * 0.46),
                    ),
                  ),
                )
              : Text(
                  emoji,
                  style: TextStyle(fontSize: size * 0.46),
                ),
        ),
        if (discountPercent != null && discountPercent! > 0)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE11D48),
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

void showGirlMathShareDialog(
  BuildContext context,
  ProductItem product,
  VelvetPalette palette,
) {
  final saved = (product.mrp - product.currentBestPrice).clamp(0, 999999).toDouble();
  final message =
      '✨ VelvetCart Girl Math ✨\n${product.emoji} ${product.title}\n'
      'MRP: ${AppState.formatInr(product.mrp)} → Best Price: ${AppState.formatInr(product.currentBestPrice)} '
      '(${product.discountPercent}% OFF)\n'
      'You literally made ${AppState.formatInr(saved)} today! 💖\n'
      'Best Store: ${product.storeOffers.isNotEmpty ? product.storeOffers.first.storeName : product.brand}';

  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.heroGradient,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: palette.primary.withValues(alpha: 0.35),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('✨ GIRL MATH RECEIPT ✨',
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                )),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(product.emoji, style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppState.formatInr(product.mrp),
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: palette.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppState.formatInr(product.currentBestPrice),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: palette.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: palette.softTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Girl Math Profit: +${AppState.formatInr(saved)} saved 💅',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: palette.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: message));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Deal card copied for besties! 💌')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: palette.primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      SharePlus.instance.share(ShareParams(text: message));
                    },
                    icon: const Icon(Icons.ios_share_rounded, size: 16),
                    label: const Text('Send Bestie'),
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
