import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/store_webview_panel.dart';
import '../widgets/velvet_components.dart';
import 'product_detail_screen.dart';

class HomeTab extends StatefulWidget {
  final AppState state;

  const HomeTab({super.key, required this.state});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _linkCtrl = TextEditingController();
  bool _analyzing = false;

  final List<_QuickStore> _stores = const [
    _QuickStore('Nykaa', 'N', 0xFFFC2779, 'https://www.nykaa.com'),
    _QuickStore('Myntra', 'M', 0xFFFF3F6C, 'https://www.myntra.com'),
    _QuickStore('Tira', 'T', 0xFF9333EA, 'https://www.tirabeauty.com'),
    _QuickStore('Ajio', 'A', 0xFF2C4152, 'https://www.ajio.com'),
    _QuickStore('Amazon', 'a', 0xFFFF9900, 'https://www.amazon.in'),
    _QuickStore('Flipkart', 'F', 0xFF2874F0, 'https://www.flipkart.com'),
    _QuickStore('Purplle', 'P', 0xFF7E22CE, 'https://www.purplle.com'),
    _QuickStore('Meesho', 'm', 0xFFF43397, 'https://www.meesho.com'),
  ];

  @override
  void dispose() {
    _linkCtrl.dispose();
    super.dispose();
  }

  Future<void> _analyzeOrSearch([String? customText]) async {
    final text = (customText ?? _linkCtrl.text).trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Search a product name or paste a store link'),
        ),
      );
      return;
    }

    // If URL, open ProductDetailScreen directly with scraped price & comparison
    if (RegExp(r'https?://\S+').hasMatch(text)) {
      setState(() => _analyzing = true);
      final prod = await widget.state.analyzeProductInput(text);
      if (!mounted) return;
      setState(() => _analyzing = false);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ProductDetailScreen(state: widget.state, product: prod),
        ),
      );
      return;
    }

    // Otherwise open live multi-store search in Search & Compare tab
    widget.state.openSearchInCompare(text);
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    final txt = data?.text?.trim() ?? '';
    if (txt.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clipboard is empty.')),
      );
      return;
    }
    _linkCtrl.text = txt;
    await _analyzeOrSearch(txt);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    final user = widget.state.currentUser;
    final products = widget.state.products;
    final triggeredCount = widget.state.triggeredAlertCount;
    final jarProgress = widget.state.savingsJarProgress;
    final initial = (user?.name.trim().isNotEmpty == true)
        ? user!.name.trim()[0].toUpperCase()
        : 'V';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        // Top Header
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: p.heroGradient),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${user?.name.split(' ').first ?? 'Shopper'}',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  Text(
                    user?.styleVibe ?? 'Smart Chic Shopper',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton.filledTonal(
                  style: IconButton.styleFrom(
                    backgroundColor: p.softTint,
                    foregroundColor: p.primaryDark,
                  ),
                  onPressed: () => widget.state.setNavIndex(1),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                if (triggeredCount > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: p.danger,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$triggeredCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Universal Search & Link Bar
        VelvetCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search Products or Paste Store Link',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _linkCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _analyzeOrSearch(),
                      decoration: InputDecoration(
                        hintText: 'Search "air fryer", "ram", or paste URL',
                        prefixIcon:
                            Icon(Icons.search_rounded, color: p.primary),
                        suffixIcon: IconButton(
                          tooltip: 'Paste link',
                          icon: const Icon(Icons.content_paste_go_rounded,
                              size: 19),
                          onPressed: _pasteFromClipboard,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  VelvetGradientButton(
                    label: 'Search',
                    palette: p,
                    loading: _analyzing,
                    onPressed: () => _analyzeOrSearch(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    label: const Text('Lipstick'),
                    onPressed: () => _analyzeOrSearch('lipstick'),
                  ),
                  ActionChip(
                    label: const Text('Air Fryer'),
                    onPressed: () => _analyzeOrSearch('air fryer'),
                  ),
                  ActionChip(
                    label: const Text('Satin Dress'),
                    onPressed: () => _analyzeOrSearch('satin dress'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Savings Progress Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.heroGradient,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: p.primary.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'TOTAL SAVINGS TRACKER',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(jarProgress * 100).round()}% of goal',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppState.formatInr(user?.totalSaved ?? 0),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Goal: ${user?.savingsGoalName ?? 'Wishlist'} (${AppState.formatInr(user?.savingsGoalAmount ?? 25000)})',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: p.primaryDark,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      final dropped = await widget.state.checkLivePriceDrops();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            dropped != null
                                ? 'Price Drop! ${dropped.brand} hit ${AppState.formatInr(dropped.currentPrice)}'
                                : 'All active alerts checked — prices are up to date.',
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Check Drops',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: jarProgress,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Store Browser Shortcuts
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Shop Across Stores',
              style: GoogleFonts.playfairDisplay(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
            ),
            Text(
              'Live Price Helper',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: p.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _stores.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (ctx, idx) {
              final st = _stores[idx];
              final brandColor = Color(st.colorHex);
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StoreAssistantBrowserScreen(
                      storeName: st.name,
                      initialUrl: st.url,
                      palette: p,
                      state: widget.state,
                    ),
                  ),
                ),
                child: Container(
                  width: 78,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: brandColor.withValues(alpha: 0.22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: p.primary.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: brandColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          st.monogram,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: brandColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        st.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Trending Price Drops
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Trending Price Drops',
              style: GoogleFonts.playfairDisplay(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => widget.state.setNavIndex(1),
              child: Text('See All',
                  style: TextStyle(
                      color: p.primaryDark, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...products.take(6).map((prod) => _ProductRowCard(
              product: prod,
              state: widget.state,
            )),
      ],
    );
  }
}

class _ProductRowCard extends StatelessWidget {
  final ProductItem product;
  final AppState state;

  const _ProductRowCard({required this.product, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = state.palette;
    return VelvetCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(state: state, product: product),
        ),
      ),
      child: Row(
        children: [
          ProductHeroAvatar(
            emoji: product.emoji,
            imageUrl: product.imageUrl,
            category: product.category,
            accentHex: product.accentHex,
            size: 68,
            discountPercent: product.discountPercent,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      product.brand,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: p.primary,
                      ),
                    ),
                    const Spacer(),
                    VerdictBadge(
                      verdict: product.buyVerdict,
                      aiScore: product.aiScore,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      AppState.formatInr(product.currentBestPrice),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: p.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppState.formatInr(product.mrp),
                      style: TextStyle(
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                        color: p.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Low ${AppState.formatInr(product.lowestEverPrice)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: p.success,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStore {
  final String name;
  final String monogram;
  final int colorHex;
  final String url;

  const _QuickStore(this.name, this.monogram, this.colorHex, this.url);
}
