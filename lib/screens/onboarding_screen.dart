import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/velvet_theme.dart';
import '../widgets/velvet_components.dart';

class OnboardingScreen extends StatefulWidget {
  final VelvetPalette palette;
  final VoidCallback onComplete;

  const OnboardingScreen({
    super.key,
    required this.palette,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<_SlideData> _slides = const [
    _SlideData(
      badge: 'PRICE HISTORY & FAKE-SALE GUARD',
      emoji: '📈',
      title: 'Shop Smarter,\nNever Overpay',
      subtitle:
          'Inspect 90-day price graphs across Nykaa, Myntra, Amazon, Flipkart & Ajio. Spot fake MRP markups before every sale!',
      highlights: [
        '90-day interactive price trend chart',
        'Verified vs risky 3rd-party seller badges',
        'Instant target price drop alerts',
      ],
    ),
    _SlideData(
      badge: 'GLOWDUPES & AUTO-COUPONS',
      emoji: '💄',
      title: 'Luxury Vibe,\nSmart Girl Budget',
      subtitle:
          'Discover 90%+ match beauty & fashion dupes and auto-test hidden promo codes + bank offers in one tap.',
      highlights: [
        'Charlotte Tilbury, Dyson & Rare Beauty dupes',
        'One-tap Auto-Coupon cart optimizer',
        'Compare Blinkit, Zepto, Flights & Cabs too',
      ],
    ),
    _SlideData(
      badge: 'SPEND LENS & OUTFIT PLANNER',
      emoji: '🎀',
      title: 'Plan Looks &\nGrow Your Glow Jar',
      subtitle:
          'Track multi-store spending, plan wedding & date-night capsule budgets, and share chic Girl Math cards with besties!',
      highlights: [
        'Dream Splurge Savings Jar tracker',
        'Occasion wardrobe & vanity budget boards',
        'Big Indian Sale drop countdown reminders',
      ],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: p.subtleGradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        width: 34,
                        height: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'VelvetCart',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: p.primaryDark,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.onComplete,
                      child: Text(
                        'Skip',
                        style: GoogleFonts.plusJakartaSans(
                          color: p.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (ctx, i) {
                    final s = _slides[i];
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 26, vertical: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 108,
                              height: 108,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: p.heroGradient),
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.primary.withValues(alpha: 0.28),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                s.emoji,
                                style: const TextStyle(fontSize: 48),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: p.softTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                s.badge,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  color: p.primaryDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              s.title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 28,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              s.subtitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                height: 1.45,
                                color: p.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            VelvetCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 12),
                              child: Column(
                                children: s.highlights
                                    .map(
                                      (h) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 4),
                                        child: Row(
                                          children: [
                                            Icon(Icons.auto_awesome,
                                                size: 16, color: p.primary),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                h,
                                                style: GoogleFonts
                                                    .plusJakartaSans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: p.textPrimary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 8, 26, 26),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _slides.length,
                        (idx) => AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _page == idx ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _page == idx
                                ? p.primary
                                : p.primary.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: VelvetGradientButton(
                        label: _page == _slides.length - 1
                            ? 'Enter VelvetCart Boutique ✨'
                            : 'Next',
                        icon: _page == _slides.length - 1
                            ? Icons.arrow_forward_rounded
                            : null,
                        palette: p,
                        onPressed: () {
                          if (_page < _slides.length - 1) {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                            );
                          } else {
                            widget.onComplete();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideData {
  final String badge;
  final String emoji;
  final String title;
  final String subtitle;
  final List<String> highlights;

  const _SlideData({
    required this.badge,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.highlights,
  });
}
