import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/catalog_data.dart';
import '../services/app_state.dart';
import '../theme/velvet_theme.dart';
import 'velvet_components.dart';

Widget buildStoreBrowserView({
  required String storeName,
  required String initialUrl,
  required VelvetPalette palette,
  AppState? state,
}) {
  return _WebStoreAssistantView(
    storeName: storeName,
    initialUrl: initialUrl,
    palette: palette,
  );
}

class _WebStoreAssistantView extends StatelessWidget {
  final String storeName;
  final String initialUrl;
  final VelvetPalette palette;

  const _WebStoreAssistantView({
    required this.storeName,
    required this.initialUrl,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final coupons = CatalogData.coupons
        .where((c) =>
            c.store.toLowerCase().contains(storeName.split(' ').first.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text('$storeName Assistant')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            VelvetCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shopping_bag_rounded, color: palette.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Shop $storeName with VelvetCart Protection',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'On Android APK this opens an embedded WebView with a floating Buyhatke-style Assistant pill. In your web browser, launch $storeName in a new tab and copy any verified coupon below!',
                    style: TextStyle(color: palette.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  VelvetGradientButton(
                    label: 'Open $storeName Storefront',
                    icon: Icons.open_in_new_rounded,
                    palette: palette,
                    onPressed: () async {
                      final uri = Uri.tryParse(initialUrl);
                      if (uri != null) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ready-to-Apply Coupons for $storeName',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            ...(coupons.isEmpty ? CatalogData.coupons.take(3) : coupons).map(
              (c) => VelvetCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              color: palette.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(c.title, style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: c.code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied ${c.code}!')),
                        );
                      },
                      child: const Text('Copy Code'),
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
