import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data/catalog_data.dart';
import '../services/app_state.dart';
import '../services/url_analyzer_service.dart';
import '../theme/velvet_theme.dart';

Widget buildStoreBrowserView({
  required String storeName,
  required String initialUrl,
  required VelvetPalette palette,
}) {
  return _MobileStoreBrowser(
    storeName: storeName,
    initialUrl: initialUrl,
    palette: palette,
  );
}

class _MobileStoreBrowser extends StatefulWidget {
  final String storeName;
  final String initialUrl;
  final VelvetPalette palette;

  const _MobileStoreBrowser({
    required this.storeName,
    required this.initialUrl,
    required this.palette,
  });

  @override
  State<_MobileStoreBrowser> createState() => _MobileStoreBrowserState();
}

class _MobileStoreBrowserState extends State<_MobileStoreBrowser> {
  late final WebViewController _controller;
  String _currentUrl = '';
  int _progress = 0;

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

  void _showAssistantSheet() {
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
                Text(
                  'VelvetCart Assistant · $store',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: widget.palette.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _currentUrl,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: widget.palette.textSecondary),
            ),
            const SizedBox(height: 16),
            if (coupons.isNotEmpty) ...[
              Text(
                'Auto-Coupons Found for $store',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              ...coupons.map(
                (c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: widget.palette.softTint,
                    child: Icon(Icons.local_offer, color: widget.palette.primary, size: 18),
                  ),
                  title: Text(c.code, style: const TextStyle(fontWeight: FontWeight.w800)),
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
                'No store-specific coupon active yet — check our Price Graph & Tracker below!',
                style: TextStyle(color: widget.palette.textSecondary, fontSize: 13),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final item = await UrlAnalyzerService.analyzeLinkOrQuery(_currentUrl);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Tracked "${item.title}" • Best Est: ${AppState.formatInr(item.currentBestPrice)}',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.show_chart_rounded),
                label: const Text('Analyze Page Price History'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.storeName, style: const TextStyle(fontSize: 16)),
            Text(
              'VelvetCart Protected Browser',
              style: TextStyle(fontSize: 11, color: widget.palette.textSecondary),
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
                  color: widget.palette.primary,
                ),
              )
            : null,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          Positioned(
            bottom: 20,
            right: 16,
            left: 16,
            child: Center(
              child: FloatingActionButton.extended(
                backgroundColor: widget.palette.primary,
                foregroundColor: Colors.white,
                onPressed: _showAssistantSheet,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('VelvetCart Price & Coupons'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
