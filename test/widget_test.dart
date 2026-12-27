import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:velvet_cart/main.dart';
import 'package:velvet_cart/screens/product_detail_screen.dart';
import 'package:velvet_cart/services/app_state.dart';
import 'package:velvet_cart/services/search_service.dart';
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

  testWidgets('Onboarding leads to empty-field Login screen without default user', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init();

    await tester.pumpWidget(VelvetCartApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('VelvetCart'), findsWidgets);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('ananya@velvetcart.in'), findsNothing);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('Guest Login enters Discover Home, navigates all 5 tabs & clean Profile', (tester) async {
    SharedPreferences.setMockInitialValues({'seen_onboarding': true});
    final state = AppState();
    await state.init();

    await tester.pumpWidget(VelvetCartApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hello, Guest'), findsOneWidget);

    // Switch to Search & Compare
    await tester.tap(find.byIcon(Icons.search_rounded).last);
    await tester.pumpAndSettle();
    expect(find.text('Search & Compare'), findsWidgets);

    // Switch to GlowDupes Studio
    await tester.tap(find.byIcon(Icons.local_offer_rounded));
    await tester.pumpAndSettle();
    expect(find.text('GlowDupes & AI Studio'), findsOneWidget);

    // Switch to Spend & Plan tab
    await tester.tap(find.byIcon(Icons.pie_chart_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Spend Lens & Planner'), findsOneWidget);

    // Switch to clean Profile & ensure clutter is removed
    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Your Profile'), findsOneWidget);
    expect(find.text('Optional Cloud Backend Sync'), findsNothing);
    expect(find.text('Get VelvetCart Android APK'), findsNothing);
    expect(find.text('Lavender Cloud'), findsOneWidget);
  });

  testWidgets('ProductDetailScreen places Compare Stores right below Product card above Price Graph', (tester) async {
    SharedPreferences.setMockInitialValues({'seen_onboarding': true});
    final state = AppState();
    await state.init();
    await state.signInAsGuest();

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          state: state,
          product: state.products.first,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Compare Stores'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Price History Graph'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Price History Graph'), findsOneWidget);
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

  test('SearchService returns results for arbitrary keyword like ram', () async {
    final results = await SearchService.searchLiveProducts('ram');
    expect(results, isNotEmpty);
    expect(results.first.storeOffers.length, greaterThanOrEqualTo(2));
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
