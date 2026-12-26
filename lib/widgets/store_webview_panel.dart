import 'package:material_ui/material_ui.dart';
import '../theme/velvet_theme.dart';
import 'store_webview_mobile.dart'
    if (dart.library.js_interop) 'store_webview_web.dart' as impl;

class StoreAssistantBrowserScreen extends StatelessWidget {
  final String storeName;
  final String initialUrl;
  final VelvetPalette palette;

  const StoreAssistantBrowserScreen({
    super.key,
    required this.storeName,
    required this.initialUrl,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return impl.buildStoreBrowserView(
      storeName: storeName,
      initialUrl: initialUrl,
      palette: palette,
    );
  }
}
