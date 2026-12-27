import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../data/catalog_data.dart';
import '../models/models.dart';
import '../theme/velvet_theme.dart';
import 'auth_service.dart';
import 'storage_service.dart';
import 'url_analyzer_service.dart';

class AppState extends ChangeNotifier {
  final StorageBackend _storage = StorageService.instance;
  final AuthService _auth = AuthService();

  bool _initialized = false;
  bool _seenOnboarding = false;
  UserAccount? _currentUser;
  String _apiBaseUrl = '';

  final List<ProductItem> _products = [...CatalogData.products];
  List<PriceAlertItem> _alerts = [];
  List<SpendRecord> _spendRecords = [];
  List<OutfitBoardItem> _outfitItems = [];
  Set<String> _savedDupeIds = {};
  Set<String> _saleReminders = {};
  String? _pendingSharedUrl;
  String _activeSearchQuery = '';
  int _selectedNavIndex = 0;

  bool get isInitialized => _initialized;
  bool get seenOnboarding => _seenOnboarding;
  bool get isAuthenticated => _currentUser != null;
  UserAccount? get currentUser => _currentUser;
  String get apiBaseUrl => _apiBaseUrl;
  int get selectedNavIndex => _selectedNavIndex;
  String? get pendingSharedUrl => _pendingSharedUrl;
  String get activeSearchQuery => _activeSearchQuery;

  VelvetPalette get palette =>
      VelvetPalette.fromKey(_currentUser?.themeKey ?? 'roseChampagne');

  List<ProductItem> get products => List.unmodifiable(_products);
  List<PriceAlertItem> get alerts => List.unmodifiable(_alerts);
  List<SpendRecord> get spendRecords => List.unmodifiable(_spendRecords);
  List<OutfitBoardItem> get outfitItems => List.unmodifiable(_outfitItems);
  Set<String> get savedDupeIds => Set.unmodifiable(_savedDupeIds);
  Set<String> get saleReminders => Set.unmodifiable(_saleReminders);

  int get triggeredAlertCount => _alerts.where((a) => a.triggered).length;

  double get totalSpendThisMonth =>
      _spendRecords.fold(0.0, (sum, r) => sum + r.amount);

  double get totalSavedInLens =>
      _spendRecords.fold(0.0, (sum, r) => sum + r.savedAmount);

  double get savingsJarProgress {
    final user = _currentUser;
    if (user == null || user.savingsGoalAmount <= 0) return 0;
    return (user.totalSaved / user.savingsGoalAmount).clamp(0.0, 1.0);
  }

  static final NumberFormat _inrFmt =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  static String formatInr(double value) => _inrFmt.format(value.round());

  Future<void> init() async {
    if (_initialized) return;
    await _storage.init();
    _seenOnboarding = await _storage.hasSeenOnboarding();
    _apiBaseUrl = await _storage.getApiBaseUrl();

    final sessionId = await _storage.getSessionUserId();
    if (sessionId != null) {
      final user = await _storage.findUserById(sessionId);
      if (user != null) {
        _currentUser = user;
        await _loadUserData(user.id);
      }
    }
    _initialized = true;
    notifyListeners();
  }

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  void openSearchInCompare(String query) {
    _activeSearchQuery = query.trim();
    _selectedNavIndex = 1;
    notifyListeners();
  }

  void setPendingSharedUrl(String? url) {
    _pendingSharedUrl = url;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _seenOnboarding = true;
    await _storage.setSeenOnboarding(true);
    notifyListeners();
  }

  Future<AuthResult> signIn(String email, String password) async {
    final res = await _auth.signIn(email: email, password: password);
    if (res.success && res.user != null) {
      _currentUser = res.user;
      await _loadUserData(res.user!.id);
      notifyListeners();
    }
    return res;
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String styleVibe = 'Soft Glam & Chic',
    String avatarEmoji = 'V',
  }) async {
    final res = await _auth.signUp(
      name: name,
      email: email,
      password: password,
      phone: phone,
      styleVibe: styleVibe,
      avatarEmoji: avatarEmoji,
    );
    if (res.success && res.user != null) {
      _currentUser = res.user;
      await _loadUserData(res.user!.id);
      notifyListeners();
    }
    return res;
  }

  Future<AuthResult> signInAsGuest() async {
    final res = await _auth.signInAsGuest();
    if (res.success && res.user != null) {
      _currentUser = res.user;
      await _loadUserData(res.user!.id);
      notifyListeners();
    }
    return res;
  }

  Future<AuthResult> resetPassword(String email, String newPassword) async {
    return _auth.resetPassword(email: email, newPassword: newPassword);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
    _alerts = [];
    _spendRecords = [];
    _outfitItems = [];
    _savedDupeIds = {};
    _saleReminders = {};
    _selectedNavIndex = 0;
    notifyListeners();
  }

  Future<void> _loadUserData(String userId) async {
    _alerts = await _storage.getAlerts(userId);
    _spendRecords = await _storage.getSpendRecords(userId);
    _outfitItems = await _storage.getOutfitItems(userId);
    _savedDupeIds = await _storage.getSavedDupeIds(userId);
    _saleReminders = await _storage.getSaleReminders(userId);

    // Seed initial helpful starter data if user has an empty workspace
    if (_alerts.isEmpty) {
      final starter1 = PriceAlertItem(
        id: 'al_starter_1',
        productId: 'mango-crossbody',
        productTitle: 'Mango Quilted Chain Crossbody Bag (Pearl Blush)',
        brand: 'Mango',
        emoji: '👜',
        currentPrice: 2790,
        targetPrice: 2350,
        storeName: 'Myntra',
        triggered: false,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      );
      final starter2 = PriceAlertItem(
        id: 'al_starter_2',
        productId: 'cosrx-snail-mucin',
        productTitle: 'COSRX Advanced Snail 96 Mucin Power Essence (100ml)',
        brand: 'COSRX',
        emoji: '✨',
        currentPrice: 899,
        targetPrice: 950,
        storeName: 'Purplle',
        triggered: true,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      );
      await _storage.saveAlert(userId, starter1);
      await _storage.saveAlert(userId, starter2);
      _alerts = [starter2, starter1];
    }

    if (_spendRecords.isEmpty) {
      final defaults = CatalogData.defaultSpendRecords();
      for (final rec in defaults) {
        await _storage.saveSpendRecord(userId, rec);
      }
      _spendRecords = defaults;
    }

    if (_outfitItems.isEmpty) {
      final defaults = CatalogData.defaultOutfitBoard();
      for (final item in defaults) {
        await _storage.saveOutfitItem(userId, item);
      }
      _outfitItems = defaults;
    }

    if (_saleReminders.isEmpty) {
      await _storage.toggleSaleReminder(userId, 's1', true);
      await _storage.toggleSaleReminder(userId, 's2', true);
      _saleReminders = {'s1', 's2'};
    }
  }

  Future<void> setThemeKey(String themeKey) async {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(themeKey: themeKey);
    _currentUser = updated;
    await _storage.saveUser(updated);
    notifyListeners();
  }

  Future<void> updateUserProfile({
    String? name,
    String? styleVibe,
    double? monthlyBudget,
    String? savingsGoalName,
    double? savingsGoalAmount,
    String? avatarEmoji,
    bool? pinEnabled,
  }) async {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      name: name,
      styleVibe: styleVibe,
      monthlyBudget: monthlyBudget,
      savingsGoalName: savingsGoalName,
      savingsGoalAmount: savingsGoalAmount,
      avatarEmoji: avatarEmoji,
      pinEnabled: pinEnabled,
    );
    _currentUser = updated;
    await _storage.saveUser(updated);
    notifyListeners();
  }

  Future<void> addSavingsToJar(double amount) async {
    final user = _currentUser;
    if (user == null || amount <= 0) return;
    final updated = user.copyWith(totalSaved: user.totalSaved + amount);
    _currentUser = updated;
    await _storage.saveUser(updated);
    notifyListeners();
  }

  Future<ProductItem> analyzeProductInput(
    String input, {
    String? domTitle,
    double? domPrice,
    double? domMrp,
    String? domImageUrl,
  }) async {
    final product = await UrlAnalyzerService.analyzeLinkOrQuery(
      input,
      domTitle: domTitle,
      domPrice: domPrice,
      domMrp: domMrp,
      domImageUrl: domImageUrl,
    );
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx == -1) {
      _products.insert(0, product);
    }
    notifyListeners();
    return product;
  }

  Future<PriceAlertItem> createOrUpdateAlert({
    required ProductItem product,
    required double targetPrice,
    bool notifyEmail = true,
    bool notifyPush = true,
  }) async {
    final user = _currentUser;
    final bestStore =
        product.storeOffers.isNotEmpty ? product.storeOffers.first.storeName : product.brand;
    final triggered = product.currentBestPrice <= targetPrice;

    final existingIdx =
        _alerts.indexWhere((a) => a.productId == product.id);
    final alert = PriceAlertItem(
      id: existingIdx >= 0
          ? _alerts[existingIdx].id
          : 'al_${DateTime.now().millisecondsSinceEpoch}',
      productId: product.id,
      productTitle: product.title,
      brand: product.brand,
      emoji: product.emoji,
      currentPrice: product.currentBestPrice,
      targetPrice: targetPrice,
      storeName: bestStore,
      triggered: triggered,
      notifyEmail: notifyEmail,
      notifyPush: notifyPush,
      createdAt: DateTime.now(),
    );

    if (existingIdx >= 0) {
      _alerts[existingIdx] = alert;
    } else {
      _alerts.insert(0, alert);
    }
    if (user != null) {
      await _storage.saveAlert(user.id, alert);
    }
    notifyListeners();
    return alert;
  }

  Future<void> deleteAlert(String alertId) async {
    _alerts.removeWhere((a) => a.id == alertId);
    if (_currentUser != null) {
      await _storage.deleteAlert(_currentUser!.id, alertId);
    }
    notifyListeners();
  }

  /// Simulates checking live store prices and triggers any pending target alert
  Future<PriceAlertItem?> checkLivePriceDrops() async {
    final idx = _alerts.indexWhere((a) => !a.triggered);
    if (idx == -1) return null;
    final target = _alerts[idx];
    final droppedPrice = (target.targetPrice - 40).clamp(99, target.currentPrice).toDouble();
    final updated = target.copyWith(
      currentPrice: droppedPrice,
      triggered: true,
    );
    _alerts[idx] = updated;
    if (_currentUser != null) {
      await _storage.saveAlert(_currentUser!.id, updated);
    }
    await addSavingsToJar((target.currentPrice - droppedPrice).clamp(50, 5000));
    notifyListeners();
    return updated;
  }

  Future<void> addSpendRecord({
    required String store,
    required String category,
    required String title,
    required double amount,
    required double savedAmount,
  }) async {
    final rec = SpendRecord(
      id: 'sp_${DateTime.now().millisecondsSinceEpoch}',
      store: store,
      category: category,
      title: title,
      amount: amount,
      savedAmount: savedAmount,
      date: DateTime.now(),
    );
    _spendRecords.insert(0, rec);
    if (_currentUser != null) {
      await _storage.saveSpendRecord(_currentUser!.id, rec);
    }
    if (savedAmount > 0) {
      await addSavingsToJar(savedAmount);
    }
    notifyListeners();
  }

  Future<void> deleteSpendRecord(String id) async {
    _spendRecords.removeWhere((r) => r.id == id);
    if (_currentUser != null) {
      await _storage.deleteSpendRecord(_currentUser!.id, id);
    }
    notifyListeners();
  }

  Future<void> addOutfitItem({
    required String occasion,
    required String itemName,
    required String store,
    required double estimatedPrice,
    required double targetBudget,
    String emoji = '👗',
  }) async {
    final item = OutfitBoardItem(
      id: 'ob_${DateTime.now().millisecondsSinceEpoch}',
      occasion: occasion,
      itemName: itemName,
      store: store,
      estimatedPrice: estimatedPrice,
      targetBudget: targetBudget,
      purchased: false,
      emoji: emoji,
    );
    _outfitItems.insert(0, item);
    if (_currentUser != null) {
      await _storage.saveOutfitItem(_currentUser!.id, item);
    }
    notifyListeners();
  }

  Future<void> toggleOutfitPurchased(OutfitBoardItem item) async {
    final updated = item.copyWith(purchased: !item.purchased);
    final idx = _outfitItems.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _outfitItems[idx] = updated;
    }
    if (_currentUser != null) {
      await _storage.saveOutfitItem(_currentUser!.id, updated);
    }
    notifyListeners();
  }

  Future<void> deleteOutfitItem(String id) async {
    _outfitItems.removeWhere((e) => e.id == id);
    if (_currentUser != null) {
      await _storage.deleteOutfitItem(_currentUser!.id, id);
    }
    notifyListeners();
  }

  Future<void> toggleSavedDupe(String dupeId) async {
    final saved = !_savedDupeIds.contains(dupeId);
    if (saved) {
      _savedDupeIds.add(dupeId);
    } else {
      _savedDupeIds.remove(dupeId);
    }
    if (_currentUser != null) {
      await _storage.toggleSavedDupeId(_currentUser!.id, dupeId, saved);
    }
    notifyListeners();
  }

  Future<void> toggleSaleReminder(String saleId) async {
    final enabled = !_saleReminders.contains(saleId);
    if (enabled) {
      _saleReminders.add(saleId);
    } else {
      _saleReminders.remove(saleId);
    }
    if (_currentUser != null) {
      await _storage.toggleSaleReminder(_currentUser!.id, saleId, enabled);
    }
    notifyListeners();
  }

  Future<void> setApiBaseUrl(String url) async {
    _apiBaseUrl = url.trim();
    await _storage.setApiBaseUrl(_apiBaseUrl);
    notifyListeners();
  }

  Future<String> testBackendHealth(String url) async {
    final clean = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.isEmpty) return 'Enter a backend server URL first.';
    try {
      final resp = await http
          .get(Uri.parse('$clean/api/health'))
          .timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        return 'Connected! VelvetCart API v${data['version'] ?? '1.0'} (${data['status'] ?? 'ok'})';
      }
      return 'Server responded with HTTP ${resp.statusCode}';
    } catch (e) {
      return 'Could not reach server ($e). Local mode stays active!';
    }
  }
}
