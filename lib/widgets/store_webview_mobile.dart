import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data/catalog_data.dart';
import '../screens/product_detail_screen.dart';
import '../services/app_state.dart';
import '../services/url_analyzer_service.dart';
import '../theme/velvet_theme.dart';

Widget buildStoreBrowserView({
  required String storeName,
  required String initialUrl,
  required VelvetPalette palette,
  AppState? state,
}) {
  return _MobileStoreBrowser(
    storeName: storeName,
    initialUrl: initialUrl,
    palette: palette,
    state: state,
  );
}

class _MobileStoreBrowser extends StatefulWidget {
  final String storeName;
  final String initialUrl;
  final VelvetPalette palette;
  final AppState? state;

  const _MobileStoreBrowser({
    required this.storeName,
    required this.initialUrl,
    required this.palette,
    this.state,
  });

  @override
  State<_MobileStoreBrowser> createState() => _MobileStoreBrowserState();
}

class _MobileStoreBrowserState extends State<_MobileStoreBrowser> {
  late final WebViewController _controller;
  String _currentUrl = '';
  int _progress = 0;
  bool _extracting = false;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.initialUrl;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
          onPageFinished: (url) {
            if (mounted) setState(() => _currentUrl = url);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  Future<Map<String, dynamic>> _extractLiveDomProduct() async {
    const js = r'''
      (function() {
        function txt(sel) {
          var el = document.querySelector(sel);
          return el ? (el.innerText || el.textContent || '').trim() : '';
        }
        function attr(sel, a) {
          var el = document.querySelector(sel);
          return el ? (el.getAttribute(a) || '').trim() : '';
        }
        function parseNum(s) {
          if (!s) return null;
          var cleaned = s.replace(/[^0-9.]/g, '');
          var v = parseFloat(cleaned);
          return (!isNaN(v) && v >= 49 && v < 5000000) ? v : null;
        }
        var title = txt('#productTitle') || txt('#title') || txt('h1') ||
                    attr('meta[property="og:title"]', 'content') || document.title || '';
        var priceSelectors = [
          '.priceToPay .a-price-whole',
          '#corePriceDisplay_desktop_feature_div .a-price-whole',
          '#corePrice_feature_div .a-price-whole',
          '#corePrice_mobile_feature_div .a-price-whole',
          '.a-price .a-price-whole',
          '#priceblock_ourprice',
          '#priceblock_dealprice',
          '.Nx9bqj.CxhGGd',
          '.Nx9bqj',
          '.pdp-price strong',
          '.css-1jczs19',
          'meta[property="product:price:amount"]'
        ];
        var price = null;
        for (var i = 0; i < priceSelectors.length; i++) {
          var s = priceSelectors[i];
          var raw = s.indexOf('meta[') === 0 ? attr(s, 'content') : txt(s);
          price = parseNum(raw);
          if (price) break;
        }
        var mrpSelectors = [
          '.basisPrice .a-text-price .a-offscreen',
          '#corePriceDisplay_desktop_feature_div .a-text-price .a-offscreen',
          '.a-text-price .a-offscreen',
          '.yRaY8j.A6+E6v',
          '.pdp-mrp s',
          '.css-1h0b712'
        ];
        var mrp = null;
        for (var j = 0; j < mrpSelectors.length; j++) {
          var m = parseNum(txt(mrpSelectors[j]));
          if (m && (!price || m >= price)) {
            mrp = m;
            break;
          }
        }
        var img = attr('#landingImage', 'src') ||
                  attr('#imgBlkFront', 'src') ||
                  attr('meta[property="og:image"]', 'content') ||
                  attr('img.DByuf4', 'src') || '';
        return JSON.stringify({
          title: title,
          price: price,
          mrp: mrp,
          imageUrl: img,
          url: window.location.href
        });
      })();
    ''';

    try {
      final raw = await _controller.runJavaScriptReturningResult(js);
      String decoded = raw.toString();
      if (decoded.startsWith('"') && decoded.endsWith('"')) {
        decoded = jsonDecode(decoded) as String;
      }
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      return map;
    } catch (_) {
      return {'url': _currentUrl};
    }
  }

  Future<void> _analyzeAndOpenDetail() async {
    setState(() => _extracting = true);
    final dom = await _extractLiveDomProduct();
    final targetUrl = (dom['url'] as String?)?.isNotEmpty == true
        ? dom['url'] as String
        : _currentUrl;
    final domTitle = dom['title'] as String?;
    final domPrice = (dom['price'] as num?)?.toDouble();
    final domMrp = (dom['mrp'] as num?)?.toDouble();
    final domImg = dom['imageUrl'] as String?;

    final item = widget.state != null
        ? await widget.state!.analyzeProductInput(
            targetUrl,
            domTitle: domTitle,
            domPrice: domPrice,
            domMrp: domMrp,
            domImageUrl: domImg,
          )
        : await UrlAnalyzerService.analyzeLinkOrQuery(
            targetUrl,
            domTitle: domTitle,
            domPrice: domPrice,
            domMrp: domMrp,
            domImageUrl: domImg,
          );

    if (!mounted) return;
    setState(() => _extracting = false);

    if (widget.state != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
            state: widget.state!,
            product: item,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tracked "${item.title}" • Best: ${AppState.formatInr(item.currentBestPrice)}',
          ),
        ),
      );
    }
  }

  void _showCouponsSheet() {
    final store = UrlAnalyzerService.detectStoreFromUrl(_currentUrl);
    final coupons = CatalogData.coupons
        .where((c) => c.store.toLowerCase().contains(store.split(' ').first.toLowerCase()))
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: widget.palette.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'VelvetCart Coupons · $store',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: widget.palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (coupons.isNotEmpty) ...[
              ...coupons.map(
                (c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: widget.palette.softTint,
                    child: Icon(Icons.local_offer,
                        color: widget.palette.primary, size: 18),
                  ),
                  title: Text(c.code,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(c.title, style: const TextStyle(fontSize: 12)),
                  trailing: TextButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: c.code));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Copied ${c.code} to clipboard!')),
                      );
                    },
                    child: const Text('Copy'),
                  ),
                ),
              ),
            ] else
              Text(
                'No store-specific coupon active right now — tap Track & Graph to inspect price history!',
                style: TextStyle(color: widget.palette.textSecondary, fontSize: 13),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _analyzeAndOpenDetail();
                },
                icon: const Icon(Icons.show_chart_rounded),
                label: const Text('Open Full Price Graph & Alerts'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.storeName, style: const TextStyle(fontSize: 16)),
              Text(
                'VelvetCart Protected Browser',
                style: TextStyle(fontSize: 11, color: p.textSecondary),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => _controller.reload(),
            ),
          ],
          bottom: _progress < 100
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(
                    value: _progress / 100,
                    color: p.primary,
                  ),
                )
              : null,
        ),
        body: Column(
          children: [
            Expanded(child: WebViewWidget(controller: _controller)),
            SafeArea(
              top: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: p.border)),
                  boxShadow: [
                    BoxShadow(
                      color: p.primary.withValues(alpha: 0.1),
                      blurRadius: 14,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () async {
                        if (await _controller.canGoBack()) {
                          await _controller.goBack();
                        }
                      },
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 18),
                    ),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 11),
                        ),
                        onPressed: _extracting ? null : _analyzeAndOpenDetail,
                        icon: _extracting
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.show_chart_rounded, size: 17),
                        label: Text(
                          _extracting ? 'Reading Page...' : 'Price Graph & Track',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.primaryDark,
                        side: BorderSide(color: p.border),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 11),
                      ),
                      onPressed: _showCouponsSheet,
                      icon: const Icon(Icons.local_offer_outlined, size: 16),
                      label: const Text('Coupons',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
