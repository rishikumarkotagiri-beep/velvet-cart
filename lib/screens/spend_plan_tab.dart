import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../data/catalog_data.dart';
import '../services/app_state.dart';
import '../widgets/spend_donut_chart.dart';
import '../widgets/velvet_components.dart';

class SpendPlanTab extends StatefulWidget {
  final AppState state;

  const SpendPlanTab({super.key, required this.state});

  @override
  State<SpendPlanTab> createState() => _SpendPlanTabState();
}

class _SpendPlanTabState extends State<SpendPlanTab> {
  int _subTab = 0; // 0: Spend Lens, 1: Outfit Planner, 2: Sale Calendar
  String _selectedOccasion = 'All';

  void _showAddSpendModal() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final savedCtrl = TextEditingController(text: '250');
    String store = 'Nykaa';
    String category = 'Beauty & Skincare';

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
        child: StatefulBuilder(
          builder: (ctx, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Log Purchase to Spend Lens',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                    labelText: 'What did you buy?',
                    hintText: 'e.g. Nykaa Matte Lipstick'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: store,
                      decoration: const InputDecoration(labelText: 'Store'),
                      items: const [
                        'Nykaa',
                        'Myntra',
                        'Amazon India',
                        'Ajio',
                        'Zepto',
                        'Flipkart',
                        'Uber',
                      ]
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => store = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        'Beauty & Skincare',
                        'Fashion',
                        'Ethnic & Festive',
                        'Quick Grocery',
                        'Lifestyle',
                        'Rides & Travel',
                      ]
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => category = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Paid (₹)', prefixText: '₹ '),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: savedCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Saved (₹)', prefixText: '₹ '),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: VelvetGradientButton(
                  label: 'Save to Spend Lens ✨',
                  palette: widget.state.palette,
                  onPressed: () async {
                    final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                    final sav = double.tryParse(savedCtrl.text.trim()) ?? 0;
                    if (titleCtrl.text.trim().isEmpty || amt <= 0) return;
                    await widget.state.addSpendRecord(
                      store: store,
                      category: category,
                      title: titleCtrl.text.trim(),
                      amount: amt,
                      savedAmount: sav,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddOutfitModal() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final budgetCtrl = TextEditingController(text: '3000');
    String occasion = 'Wedding Sangeet';
    String store = 'Myntra';
    String emoji = '👗';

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
        child: StatefulBuilder(
          builder: (ctx, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add to Outfit & Vanity Board',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Piece / Product Name',
                    hintText: 'e.g. Pearl Kundan Jhumkas'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: occasion,
                      decoration: const InputDecoration(labelText: 'Occasion'),
                      items: const [
                        'Wedding Sangeet',
                        'Date Night',
                        'Vacay Glow',
                        'College Fit',
                        'Office Chic',
                      ]
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => occasion = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: store,
                      decoration: const InputDecoration(labelText: 'Store'),
                      items: const ['Myntra', 'Nykaa', 'Ajio', 'Tira', 'Amazon']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => store = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Est. Price (₹)', prefixText: '₹ '),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: budgetCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Target Budget (₹)', prefixText: '₹ '),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['👗', '👠', '👜', '💄', '🪷', '💍']
                    .map(
                      (em) => ChoiceChip(
                        label: Text(em, style: const TextStyle(fontSize: 16)),
                        selected: emoji == em,
                        onSelected: (_) => setModalState(() => emoji = em),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: VelvetGradientButton(
                  label: 'Add to Moodboard ✨',
                  palette: widget.state.palette,
                  onPressed: () async {
                    final est = double.tryParse(priceCtrl.text.trim()) ?? 0;
                    final bud = double.tryParse(budgetCtrl.text.trim()) ?? est;
                    if (nameCtrl.text.trim().isEmpty || est <= 0) return;
                    await widget.state.addOutfitItem(
                      occasion: occasion,
                      itemName: nameCtrl.text.trim(),
                      store: store,
                      estimatedPrice: est,
                      targetBudget: bud,
                      emoji: emoji,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'Spend Lens & Planner',
          style: GoogleFonts.playfairDisplay(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Multi-store expense tracker, outfit budget boards & sale calendar',
          style: TextStyle(fontSize: 12.5, color: p.textSecondary),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _SubTabChip(
              label: 'Spend Lens',
              active: _subTab == 0,
              onTap: () => setState(() => _subTab = 0),
            ),
            const SizedBox(width: 8),
            _SubTabChip(
              label: 'Outfit Board',
              active: _subTab == 1,
              onTap: () => setState(() => _subTab = 1),
            ),
            const SizedBox(width: 8),
            _SubTabChip(
              label: 'Sale Drops',
              active: _subTab == 2,
              onTap: () => setState(() => _subTab = 2),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_subTab == 0) _buildSpendLens(),
        if (_subTab == 1) _buildOutfitBoard(),
        if (_subTab == 2) _buildSaleCalendar(),
      ],
    );
  }

  Widget _buildSpendLens() {
    final p = widget.state.palette;
    final records = widget.state.spendRecords;
    final total = widget.state.totalSpendThisMonth;
    final budget = widget.state.currentUser?.monthlyBudget ?? 18000;
    final ratio = budget > 0 ? (total / budget).clamp(0.0, 1.0) : 0.0;

    final Map<String, double> byStore = {};
    for (final r in records) {
      byStore[r.store] = (byStore[r.store] ?? 0) + r.amount;
    }
    final colors = [
      p.primary,
      p.accent,
      p.secondary,
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
      const Color(0xFF0EA5E9),
    ];
    int cIdx = 0;
    final slices = byStore.entries
        .map((e) => SpendSlice(
              label: e.key,
              amount: e.value,
              color: colors[(cIdx++) % colors.length],
            ))
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VelvetCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Store Spend Breakdown',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Saved ${AppState.formatInr(widget.state.totalSavedInLens)}',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: p.success),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SpendDonutChart(slices: slices, total: total, palette: p),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Monthly Budget Used',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.textSecondary),
                  ),
                  Text(
                    '${AppState.formatInr(total)} / ${AppState.formatInr(budget)}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: total > budget ? p.danger : p.primaryDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: p.softTint,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      total > budget ? p.danger : p.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Orders & Receipts',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 18, fontWeight: FontWeight.w700),
            ),
            FilledButton.icon(
              onPressed: _showAddSpendModal,
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Log Order'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...records.map(
          (r) => VelvetCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: p.softTint,
                  child: Text(
                    r.store.substring(0, 1),
                    style: TextStyle(
                        color: p.primaryDark, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13.5)),
                      Text(
                        '${r.store} · ${r.category} · ${DateFormat('dd MMM').format(r.date)}',
                        style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      AppState.formatInr(r.amount),
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800, color: p.textPrimary),
                    ),
                    if (r.savedAmount > 0)
                      Text(
                        'Saved ${AppState.formatInr(r.savedAmount)}',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: p.success),
                      ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline,
                      size: 18, color: p.textSecondary),
                  onPressed: () => widget.state.deleteSpendRecord(r.id),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutfitBoard() {
    final p = widget.state.palette;
    final items = widget.state.outfitItems;
    final occasions = [
      'All',
      'Wedding Sangeet',
      'Date Night',
      'Vacay Glow',
      'College Fit',
      'Office Chic',
    ];

    final filtered = items
        .where((i) =>
            _selectedOccasion == 'All' || i.occasion == _selectedOccasion)
        .toList();
    final totalEst =
        filtered.fold<double>(0, (s, item) => s + item.estimatedPrice);
    final totalCap =
        filtered.fold<double>(0, (s, item) => s + item.targetBudget);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VelvetCard(
          color: p.softTint.withValues(alpha: 0.55),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wardrobe & Vanity Budget',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Planned: ${AppState.formatInr(totalEst)} · Cap: ${AppState.formatInr(totalCap)}',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: totalEst <= totalCap ? p.success : p.danger),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _showAddOutfitModal,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Add Piece'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: occasions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final occ = occasions[i];
              final sel = _selectedOccasion == occ;
              return GestureDetector(
                onTap: () => setState(() => _selectedOccasion = occ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel ? p.primary : p.softTint,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: sel ? p.primary : p.border),
                  ),
                  child: Text(
                    occ,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: sel ? Colors.white : p.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ...filtered.map(
          (item) => VelvetCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Checkbox(
                  value: item.purchased,
                  activeColor: p.primary,
                  onChanged: (_) => widget.state.toggleOutfitPurchased(item),
                ),
                Text(item.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemName,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          decoration: item.purchased
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        '${item.occasion} · ${item.store} · Target ${AppState.formatInr(item.targetBudget)}',
                        style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
                Text(
                  AppState.formatInr(item.estimatedPrice),
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800, color: p.primaryDark),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded,
                      size: 18, color: p.textSecondary),
                  onPressed: () => widget.state.deleteOutfitItem(item.id),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaleCalendar() {
    final p = widget.state.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: CatalogData.saleCalendar.map((sale) {
        final reminded = widget.state.saleReminders.contains(sale.id);
        return VelvetCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(sale.emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sale.title,
                          style: GoogleFonts.playfairDisplay(
                              fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${sale.platform} · ${sale.dateRange}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: p.heroGradient),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'In ${sale.daysAway}d',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${sale.expectedDiscount} · ${sale.topCategories}',
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryDark),
              ),
              const SizedBox(height: 4),
              Text(
                'Pro Tip: ${sale.proTip}',
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => widget.state.toggleSaleReminder(sale.id),
                  icon: Icon(
                    reminded
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    size: 16,
                  ),
                  label: Text(reminded ? 'Reminder On 🔔' : 'Remind Me'),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _SubTabChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SubTabChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? c.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: active ? c.primary : c.primary.withValues(alpha: 0.2)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : c.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
