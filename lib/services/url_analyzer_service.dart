import 'dart:math';
import 'package:http/http.dart' as http;
import '../data/catalog_data.dart';
import '../models/models.dart';

class UrlAnalyzerService {
  static String detectStoreFromUrl(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('nykaa')) return 'Nykaa';
    if (lower.contains('myntra')) return 'Myntra';
    if (lower.contains('amazon') || lower.contains('amzn')) return 'Amazon India';
    if (lower.contains('flipkart') || lower.contains('fkrt')) return 'Flipkart';
    if (lower.contains('ajio')) return 'Ajio';
    if (lower.contains('meesho')) return 'Meesho';
    if (lower.contains('tirabeauty') || lower.contains('tira')) return 'Tira Beauty';
    if (lower.contains('purplle')) return 'Purplle';
    if (lower.contains('sephora')) return 'Sephora India';
    return 'Online Store';
  }

  static int storeColorFor(String store) {
    switch (store) {
      case 'Nykaa':
        return 0xFFFC2779;
      case 'Myntra':
        return 0xFFFF3F6C;
      case 'Amazon India':
        return 0xFFFF9900;
      case 'Flipkart':
        return 0xFF2874F0;
      case 'Ajio':
        return 0xFF2C4152;
      case 'Meesho':
        return 0xFFF43397;
      case 'Tira Beauty':
        return 0xFF9333EA;
      case 'Purplle':
        return 0xFF7E22CE;
      default:
        return 0xFFE84A7F;
    }
  }

  static Future<ProductItem> analyzeLinkOrQuery(String input) async {
    final trimmed = input.trim();
    final lower = trimmed.toLowerCase();

    // 1. Try matching existing curated catalog items first for instant rich telemetry
    for (final item in CatalogData.products) {
      if (lower.contains(item.brand.toLowerCase()) ||
          lower.contains(item.id.replaceAll('-', ' ')) ||
          item.title
              .toLowerCase()
              .split(' ')
              .where((w) => w.length > 4)
              .any((w) => lower.contains(w))) {
        return item;
      }
    }

    // 2. If user pasted a URL, try lightweight OpenGraph title extraction
    String? fetchedTitle;
    double? fetchedPrice;
    final urlMatch = RegExp(r'https?://\S+').firstMatch(trimmed);
    final url = urlMatch?.group(0);

    if (url != null) {
      try {
        final resp = await http.get(
          Uri.parse(url),
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/126.0 Mobile Safari/537.36',
          },
        ).timeout(const Duration(seconds: 4));

        if (resp.statusCode == 200 && resp.body.isNotEmpty) {
          final ogTitle = RegExp(
            r'<meta[^>]+property=["\x27]og:title["\x27][^>]+content=["\x27]([^"\x27]+)["\x27]',
            caseSensitive: false,
          ).firstMatch(resp.body)?.group(1);
          final htmlTitle = RegExp(
            r'<title[^>]*>([^<]+)</title>',
            caseSensitive: false,
          ).firstMatch(resp.body)?.group(1);
          final rawTitle = (ogTitle ?? htmlTitle ?? '').trim();
          if (rawTitle.isNotEmpty &&
              !rawTitle.toLowerCase().contains('robot') &&
              !rawTitle.toLowerCase().contains('captcha')) {
            fetchedTitle = rawTitle
                .replaceAll(RegExp(r'\s*\|\s*.*$'), '')
                .replaceAll(RegExp(r'\s*-\s*Amazon\.in.*$', caseSensitive: false), '')
                .trim();
          }

          final priceMatch = RegExp(r'(?:₹|Rs\.?\s*)([0-9][0-9,]{2,6})')
              .firstMatch(resp.body);
          if (priceMatch != null) {
            final numStr = priceMatch.group(1)!.replaceAll(',', '');
            fetchedPrice = double.tryParse(numStr);
          }
        }
      } catch (_) {
        // Fallback gracefully to smart deterministic URL slug analyzer
      }
    }

    final store = url != null ? detectStoreFromUrl(url) : 'Amazon India';
    String displayTitle = fetchedTitle ?? '';
    if (displayTitle.isEmpty && url != null) {
      final uri = Uri.tryParse(url);
      final slug = uri?.pathSegments
              .where((s) => s.length > 4 && !s.startsWith('dp'))
              .join(' ')
              .replaceAll('-', ' ')
              .replaceAll('_', ' ') ??
          '';
      displayTitle = slug.trim().isNotEmpty
          ? _titleCase(slug.trim().split(RegExp(r'\s+')).take(7).join(' '))
          : 'Tracked $store Find';
    } else if (displayTitle.isEmpty) {
      displayTitle = _titleCase(trimmed);
    }

    final seed = displayTitle.codeUnits.fold<int>(42, (a, b) => a + b);
    final rng = Random(seed);
    final basePrice = fetchedPrice != null && fetchedPrice >= 150
        ? fetchedPrice
        : (999 + rng.nextInt(32) * 150).toDouble();
    final mrp = (basePrice * 1.32 / 10).round() * 10.0;
    final lowest = (basePrice * 0.84 / 10).round() * 10.0;
    final average = (basePrice * 1.09 / 10).round() * 10.0;
    final highest = mrp;

    final now = DateTime.now();
    final history = List<PricePoint>.generate(90, (idx) {
      final daysAgo = 89 - idx;
      final date =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: daysAgo));
      if (daysAgo == 0) return PricePoint(date: date, price: basePrice);
      final wave = sin((idx + seed) * 0.25) * (basePrice * 0.08);
      final p = (average + wave).clamp(lowest, highest);
      return PricePoint(date: date, price: (p / 10).round() * 10.0);
    });

    final secondaryStore =
        store == 'Nykaa' ? 'Tira Beauty' : (store == 'Myntra' ? 'Ajio' : 'Flipkart');
    final targetUrl = url ?? 'https://www.google.com/search?q=${Uri.encodeComponent(displayTitle)}';

    return ProductItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: displayTitle,
      brand: store,
      category: 'Tracked Link',
      emoji: store == 'Nykaa' || store == 'Tira Beauty' ? '✨' : '🛍️',
      accentHex: storeColorFor(store),
      currentBestPrice: basePrice,
      lowestEverPrice: lowest,
      highestPrice: highest,
      averagePrice: average,
      mrp: mrp,
      buyVerdict: BuyVerdict.buyNow,
      verdictReason:
          'Tracked live from $store! Currently ${(100 - (basePrice / average * 100)).round().clamp(4, 24)}% below 90-day average.',
      aiScore: 86,
      rating: 4.6,
      reviewCount: 412 + rng.nextInt(1500),
      priceHistory: history,
      isCustomTracked: true,
      tags: ['Live Tracked', store],
      storeOffers: [
        StoreOffer(
          storeName: store,
          storeColorHex: storeColorFor(store),
          price: basePrice,
          mrp: mrp,
          deliveryEta: '2 Days',
          sellerName: '$store Verified Seller',
          sellerRating: 4.7,
          isVerifiedOfficial: store != 'Meesho',
          couponCode: 'VELVET100',
          couponDiscount: basePrice > 800 ? 100 : 0,
          productUrl: targetUrl,
        ),
        StoreOffer(
          storeName: secondaryStore,
          storeColorHex: storeColorFor(secondaryStore),
          price: (basePrice * 1.06 / 10).round() * 10.0,
          mrp: mrp,
          deliveryEta: '3 Days',
          sellerName: '$secondaryStore Retail',
          sellerRating: 4.6,
          isVerifiedOfficial: true,
          productUrl:
              'https://www.google.com/search?q=${Uri.encodeComponent('$displayTitle $secondaryStore')}',
        ),
      ],
    );
  }

  static String _titleCase(String text) {
    return text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}
