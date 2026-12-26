import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:velvet_cart/main.dart';
import 'package:velvet_cart/services/app_state.dart';
import 'package:velvet_cart/services/url_analyzer_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('UrlAnalyzerService detects stores accurately', () {
    expect(UrlAnalyzerService.detectStoreFromUrl('https://www.nykaa.com/lip'), 'Nykaa');
    expect(UrlAnalyzerService.detectStoreFromUrl('https://www.myntra.com/dress'), 'Myntra');
    expect(UrlAnalyzerService.detectStoreFromUrl('https://amzn.in/d/123'), 'Amazon India');
    expect(UrlAnalyzerService.detectStoreFromUrl('https://www.flipkart.com/p'), 'Flipkart');
    expect(UrlAnalyzerService.detectStoreFromUrl('https://www.tirabeauty.com/x'), 'Tira Beauty');
  });

  testWidgets('Onboarding completes and navigates to Login screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init();

    await tester.pumpWidget(VelvetCartApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('VelvetCart'), findsWidgets);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In to VelvetCart'), findsOneWidget);
    expect(find.textContaining('Instant 1-Tap Demo'), findsOneWidget);
  });

  testWidgets('Demo Login enters Discover Home, navigates Product Detail & tabs', (tester) async {
    SharedPreferences.setMockInitialValues({'seen_onboarding': true});
    final state = AppState();
    await state.init();

    await tester.pumpWidget(VelvetCartApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Instant 1-Tap Demo'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hey, Ananya'), findsOneWidget);
    expect(find.textContaining('GLOW SAVINGS JAR'), findsOneWidget);

    // Switch to Compare Hub
    await tester.tap(find.byIcon(Icons.insights_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Track & Compare Hub'), findsOneWidget);

    // Switch to GlowDupes Studio
    await tester.tap(find.byIcon(Icons.local_offer_rounded));
    await tester.pumpAndSettle();
    expect(find.text('GlowDupes & AI Studio'), findsOneWidget);

    // Switch to Spend & Plan tab
    await tester.tap(find.byIcon(Icons.pie_chart_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Spend Lens & Planner'), findsOneWidget);

    // Switch to Studio Profile & switch theme
    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Your VelvetCart Studio'), findsOneWidget);
    expect(find.text('Lavender Cloud'), findsOneWidget);
  });

  test('Sign up, price alert creation, and theme switch persist in AppState', () async {
    SharedPreferences.setMockInitialValues({'seen_onboarding': true});
    final state = AppState();
    await state.init();

    final res = await state.signUp(
      name: 'Meera Nair',
      email: 'meera@velvetcart.in',
      password: 'Password123',
      styleVibe: 'Ethnic Royalty',
    );
    expect(res.success, true);
    expect(state.currentUser?.name, 'Meera Nair');

    await state.setThemeKey('lavenderCloud');
    expect(state.palette.id, 'lavenderCloud');

    final alert = await state.createOrUpdateAlert(
      product: state.products.first,
      targetPrice: 38000,
    );
    expect(alert.targetPrice, 38000);
    expect(state.alerts.any((a) => a.id == alert.id), true);
  });

  test('UrlAnalyzerService extracts exact Amazon price/MRP and decodes HTML entities', () {
    const sampleHtml = '''
      <html>
        <head>
          <title>SOLARA Air Fryer For Home 4.5L, Roast &amp; Bake : Amazon.in: Home &amp; Kitchen</title>
          <meta property="og:image" content="https://m.media-amazon.com/images/I/test.jpg" />
        </head>
        <body>
          <div>FREE delivery on orders over ₹499. Save ₹500 with bank offer!</div>
          <div id="corePriceDisplay_desktop_feature_div">
            <span class="priceToPay"><span class="a-price-whole">3,999</span></span>
            <span class="basisPrice"><span class="a-text-price"><span class="a-offscreen">₹9,999</span></span></span>
          </div>
        </body>
      </html>
    ''';

    final meta = UrlAnalyzerService.extractMetaFromHtml(sampleHtml);
    expect(meta.title, 'SOLARA Air Fryer For Home 4.5L, Roast & Bake');
    expect(meta.price, 3999);
    expect(meta.mrp, 9999);
    expect(meta.imageUrl, 'https://m.media-amazon.com/images/I/test.jpg');
  });
}

