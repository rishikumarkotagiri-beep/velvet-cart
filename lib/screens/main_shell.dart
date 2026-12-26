import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_state.dart';
import 'compare_tab.dart';
import 'glow_studio_tab.dart';
import 'home_tab.dart';
import 'product_detail_screen.dart';
import 'profile_tab.dart';
import 'spend_plan_tab.dart';

class MainShell extends StatefulWidget {
  final AppState state;

  const MainShell({super.key, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _shareChannel = MethodChannel('com.velvetcart/share');

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _initShareListener();
    }
  }

  Future<void> _initShareListener() async {
    _shareChannel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedText' && call.arguments is String) {
        await _handleIncomingUrl(call.arguments as String);
      }
    });
    try {
      final initial =
          await _shareChannel.invokeMethod<String>('getInitialSharedText');
      if (initial != null && initial.trim().isNotEmpty) {
        await _handleIncomingUrl(initial);
      }
    } catch (_) {
      // Safe fallback on unsupported platforms
    }
  }

  Future<void> _handleIncomingUrl(String sharedText) async {
    final prod = await widget.state.analyzeProductInput(sharedText);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductDetailScreen(state: widget.state, product: prod),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    final idx = widget.state.selectedNavIndex;

    final screens = [
      HomeTab(state: widget.state),
      CompareTab(state: widget.state),
      GlowStudioTab(state: widget.state),
      SpendPlanTab(state: widget.state),
      ProfileTab(state: widget.state),
    ];

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [p.scaffoldBg, p.subtleGradient.last],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: idx,
            children: screens,
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: p.border),
            boxShadow: [
              BoxShadow(
                color: p.primary.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.auto_awesome_rounded,
                label: 'Discover',
                active: idx == 0,
                onTap: () => widget.state.setNavIndex(0),
              ),
              _NavItem(
                icon: Icons.insights_rounded,
                label: 'Compare',
                active: idx == 1,
                badge: widget.state.triggeredAlertCount,
                onTap: () => widget.state.setNavIndex(1),
              ),
              _NavItem(
                icon: Icons.local_offer_rounded,
                label: 'Dupes',
                active: idx == 2,
                onTap: () => widget.state.setNavIndex(2),
              ),
              _NavItem(
                icon: Icons.pie_chart_rounded,
                label: 'Plan',
                active: idx == 3,
                onTap: () => widget.state.setNavIndex(3),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Studio',
                active: idx == 4,
                onTap: () => widget.state.setNavIndex(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    this.badge = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: active ? 14 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: active ? cs.primary.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: active ? cs.primary : Colors.black45,
                ),
                if (badge > 0)
                  Positioned(
                    top: -4,
                    right: -5,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: cs.error,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (active) ...[
              const SizedBox(width: 5),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
