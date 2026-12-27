import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_state.dart';
import '../theme/velvet_theme.dart';
import '../widgets/velvet_components.dart';

class ProfileTab extends StatelessWidget {
  final AppState state;

  const ProfileTab({super.key, required this.state});

  void _showEditProfileDialog(BuildContext context) {
    final user = state.currentUser;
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
              'Edit Profile & Budget',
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
              decoration:
                  const InputDecoration(labelText: 'Savings Goal Name'),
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
                palette: state.palette,
                onPressed: () async {
                  await state.updateUserProfile(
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
    final p = state.palette;
    final user = state.currentUser;
    final presets = [
      VelvetPalette.roseChampagne,
      VelvetPalette.lavenderCloud,
      VelvetPalette.peachSorbet,
    ];

    final initial = (user?.name.trim().isNotEmpty == true)
        ? user!.name.trim()[0].toUpperCase()
        : 'V';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'Your Profile',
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
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: p.heroGradient),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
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
                onPressed: () => _showEditProfileDialog(context),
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
                'Color Theme',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Personalize your VelvetCart look',
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
              const SizedBox(height: 12),
              ...presets.map((preset) {
                final active = user?.themeKey == preset.id;
                return GestureDetector(
                  onTap: () => state.setThemeKey(preset.id),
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
                            gradient:
                                LinearGradient(colors: preset.heroGradient),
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

        // Shopping Summary
        VelvetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Shopping Summary',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              _ProfileRow(
                icon: Icons.favorite_rounded,
                label: 'Saved Beauty Dupes',
                value: '${state.savedDupeIds.length}',
                palette: p,
              ),
              _ProfileRow(
                icon: Icons.notifications_active_rounded,
                label: 'Active Price Alerts',
                value: '${state.alerts.length}',
                palette: p,
              ),
              _ProfileRow(
                icon: Icons.calendar_today_rounded,
                label: 'Sale Reminders',
                value: '${state.saleReminders.length}',
                palette: p,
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
          onPressed: () => state.signOut(),
          icon: const Icon(Icons.logout_rounded),
          label: const Text(
            'Sign Out',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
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
      padding: const EdgeInsets.symmetric(vertical: 6),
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
