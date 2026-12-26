import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/app_state.dart';
import '../theme/velvet_theme.dart';
import '../widgets/velvet_components.dart';

class ProfileTab extends StatefulWidget {
  final AppState state;

  const ProfileTab({super.key, required this.state});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late TextEditingController _apiCtrl;
  String? _apiStatus;
  bool _testingApi = false;

  @override
  void initState() {
    super.initState();
    _apiCtrl = TextEditingController(text: widget.state.apiBaseUrl);
  }

  @override
  void dispose() {
    _apiCtrl.dispose();
    super.dispose();
  }

  void _showEditProfileDialog() {
    final user = widget.state.currentUser;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.name);
    final budgetCtrl =
        TextEditingController(text: user.monthlyBudget.round().toString());
    final goalNameCtrl = TextEditingController(text: user.savingsGoalName);
    final goalAmtCtrl =
        TextEditingController(text: user.savingsGoalAmount.round().toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit Boutique Profile & Goals',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Display Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: budgetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Monthly Shopping Budget (₹)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: goalNameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Glow Savings Jar Goal Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: goalAmtCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Goal Target Amount (₹)'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: VelvetGradientButton(
                label: 'Save Changes',
                palette: widget.state.palette,
                onPressed: () async {
                  await widget.state.updateUserProfile(
                    name: nameCtrl.text.trim().isNotEmpty
                        ? nameCtrl.text.trim()
                        : null,
                    monthlyBudget: double.tryParse(budgetCtrl.text.trim()),
                    savingsGoalName: goalNameCtrl.text.trim().isNotEmpty
                        ? goalNameCtrl.text.trim()
                        : null,
                    savingsGoalAmount: double.tryParse(goalAmtCtrl.text.trim()),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    final user = widget.state.currentUser;
    final presets = [
      VelvetPalette.roseChampagne,
      VelvetPalette.lavenderCloud,
      VelvetPalette.peachSorbet,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'Your VelvetCart Studio',
          style: GoogleFonts.playfairDisplay(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        VelvetCard(
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: p.heroGradient),
                  borderRadius: BorderRadius.circular(22),
                ),
                alignment: Alignment.center,
                child: Text(
                  user?.avatarEmoji ?? '🌸',
                  style: const TextStyle(fontSize: 30),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Guest Shopper',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 19, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      user?.email ?? '',
                      style: TextStyle(fontSize: 12, color: p.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.softTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        user?.styleVibe ?? 'Soft Glam & Chic',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: p.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _showEditProfileDialog,
                icon: Icon(Icons.edit_rounded, color: p.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Theme Studio
        VelvetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aesthetic Theme Studio ✨',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Switch your VelvetCart color vibe anytime',
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
              const SizedBox(height: 12),
              ...presets.map((preset) {
                final active = user?.themeKey == preset.id;
                return GestureDetector(
                  onTap: () => widget.state.setThemeKey(preset.id),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: active ? preset.softTint : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? preset.primary : preset.border,
                        width: active ? 1.8 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: preset.heroGradient),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(preset.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5)),
                              Text(preset.subtitle,
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: preset.textSecondary)),
                            ],
                          ),
                        ),
                        if (active)
                          Icon(Icons.check_circle_rounded,
                              color: preset.primary),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Stats & Preferences
        VelvetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart Shopping Stats',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              _ProfileRow(
                icon: Icons.favorite_rounded,
                label: 'Saved Beauty Dupes',
                value: '${widget.state.savedDupeIds.length}',
                palette: p,
              ),
              _ProfileRow(
                icon: Icons.notifications_active_rounded,
                label: 'Active Price Alerts',
                value: '${widget.state.alerts.length}',
                palette: p,
              ),
              _ProfileRow(
                icon: Icons.calendar_today_rounded,
                label: 'Sale Drop Reminders',
                value: '${widget.state.saleReminders.length}',
                palette: p,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Privacy App Lock (PIN 2026)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                value: user?.pinEnabled ?? false,
                activeThumbColor: p.primary,
                onChanged: (v) =>
                    widget.state.updateUserProfile(pinEnabled: v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Optional Cloud Backend API Sync
        VelvetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Optional Cloud Backend Sync',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Works 100% offline with on-device SQLite. Optionally connect your VelvetCart Node.js API URL.',
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _apiCtrl,
                decoration: const InputDecoration(
                  hintText: 'https://your-velvetcart-api.example.com',
                  prefixIcon: Icon(Icons.cloud_outlined),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await widget.state.setApiBaseUrl(_apiCtrl.text);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('API URL saved!')),
                        );
                      },
                      child: const Text('Save URL'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _testingApi
                          ? null
                          : () async {
                              setState(() => _testingApi = true);
                              final msg = await widget.state
                                  .testBackendHealth(_apiCtrl.text);
                              if (!mounted) return;
                              setState(() {
                                _testingApi = false;
                                _apiStatus = msg;
                              });
                            },
                      child: Text(_testingApi ? 'Testing...' : 'Test Ping'),
                    ),
                  ),
                ],
              ),
              if (_apiStatus != null) ...[
                const SizedBox(height: 8),
                Text(
                  _apiStatus!,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.primaryDark),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        VelvetCard(
          color: p.softTint.withValues(alpha: 0.45),
          child: Row(
            children: [
              Icon(Icons.android_rounded, color: p.primary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Get VelvetCart Android APK',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Open source on GitHub (rishikumarkotagiri-beep/velvet-cart)',
                      style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () async {
                  final uri = Uri.parse(
                      'https://github.com/rishikumarkotagiri-beep/velvet-cart/releases');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                child: const Text('APK Releases'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: p.danger,
            side: BorderSide(color: p.danger.withValues(alpha: 0.4)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: () => widget.state.signOut(),
          icon: const Icon(Icons.logout_rounded),
          label: const Text(
            'Sign Out of VelvetCart',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'VelvetCart v1.0.0 · Smart Chic Buyhatke Edition',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: p.textSecondary),
        ),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VelvetPalette palette;

  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 17, color: palette.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: palette.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
