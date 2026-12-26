import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'storage_service.dart';

StorageBackend createStorageBackend() => WebPrefsStorage();

class WebPrefsStorage implements StorageBackend {
  late SharedPreferences _prefs;

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<Map<String, dynamic>> _readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> list) async {
    await _prefs.setString(key, jsonEncode(list));
  }

  @override
  Future<bool> hasSeenOnboarding() async =>
      _prefs.getBool('seen_onboarding') ?? false;

  @override
  Future<void> setSeenOnboarding(bool seen) async =>
      _prefs.setBool('seen_onboarding', seen);

  @override
  Future<String?> getSessionUserId() async =>
      _prefs.getString('session_user_id');

  @override
  Future<void> setSessionUserId(String? userId) async {
    if (userId == null) {
      await _prefs.remove('session_user_id');
    } else {
      await _prefs.setString('session_user_id', userId);
    }
  }

  @override
  Future<String> getApiBaseUrl() async =>
      _prefs.getString('api_base_url') ?? '';

  @override
  Future<void> setApiBaseUrl(String url) async =>
      _prefs.setString('api_base_url', url.trim());

  @override
  Future<UserAccount?> findUserByEmail(String email) async {
    final lower = email.trim().toLowerCase();
    for (final m in _readList('vc_users')) {
      if ((m['email'] as String).toLowerCase() == lower) {
        return UserAccount.fromMap(m);
      }
    }
    return null;
  }

  @override
  Future<UserAccount?> findUserById(String id) async {
    for (final m in _readList('vc_users')) {
      if (m['id'] == id) {
        return UserAccount.fromMap(m);
      }
    }
    return null;
  }

  @override
  Future<void> saveUser(UserAccount user) async {
    final list = _readList('vc_users');
    list.removeWhere((m) => m['id'] == user.id);
    list.add(user.toMap());
    await _writeList('vc_users', list);
  }

  @override
  Future<List<PriceAlertItem>> getAlerts(String userId) async {
    return _readList('vc_alerts_$userId').map(PriceAlertItem.fromMap).toList();
  }

  @override
  Future<void> saveAlert(String userId, PriceAlertItem alert) async {
    final list = _readList('vc_alerts_$userId');
    list.removeWhere((m) => m['id'] == alert.id);
    list.insert(0, alert.toMap());
    await _writeList('vc_alerts_$userId', list);
  }

  @override
  Future<void> deleteAlert(String userId, String alertId) async {
    final list = _readList('vc_alerts_$userId');
    list.removeWhere((m) => m['id'] == alertId);
    await _writeList('vc_alerts_$userId', list);
  }

  @override
  Future<List<SpendRecord>> getSpendRecords(String userId) async {
    return _readList('vc_spend_$userId').map(SpendRecord.fromMap).toList();
  }

  @override
  Future<void> saveSpendRecord(String userId, SpendRecord record) async {
    final list = _readList('vc_spend_$userId');
    list.removeWhere((m) => m['id'] == record.id);
    list.insert(0, record.toMap());
    await _writeList('vc_spend_$userId', list);
  }

  @override
  Future<void> deleteSpendRecord(String userId, String recordId) async {
    final list = _readList('vc_spend_$userId');
    list.removeWhere((m) => m['id'] == recordId);
    await _writeList('vc_spend_$userId', list);
  }

  @override
  Future<List<OutfitBoardItem>> getOutfitItems(String userId) async {
    return _readList('vc_outfit_$userId')
        .map(OutfitBoardItem.fromMap)
        .toList();
  }

  @override
  Future<void> saveOutfitItem(String userId, OutfitBoardItem item) async {
    final list = _readList('vc_outfit_$userId');
    list.removeWhere((m) => m['id'] == item.id);
    list.add(item.toMap());
    await _writeList('vc_outfit_$userId', list);
  }

  @override
  Future<void> deleteOutfitItem(String userId, String itemId) async {
    final list = _readList('vc_outfit_$userId');
    list.removeWhere((m) => m['id'] == itemId);
    await _writeList('vc_outfit_$userId', list);
  }

  @override
  Future<Set<String>> getSavedDupeIds(String userId) async {
    return (_prefs.getStringList('vc_dupes_$userId') ?? []).toSet();
  }

  @override
  Future<void> toggleSavedDupeId(
      String userId, String dupeId, bool saved) async {
    final set = await getSavedDupeIds(userId);
    if (saved) {
      set.add(dupeId);
    } else {
      set.remove(dupeId);
    }
    await _prefs.setStringList('vc_dupes_$userId', set.toList());
  }

  @override
  Future<Set<String>> getSaleReminders(String userId) async {
    return (_prefs.getStringList('vc_sales_$userId') ?? []).toSet();
  }

  @override
  Future<void> toggleSaleReminder(
      String userId, String saleId, bool enabled) async {
    final set = await getSaleReminders(userId);
    if (enabled) {
      set.add(saleId);
    } else {
      set.remove(saleId);
    }
    await _prefs.setStringList('vc_sales_$userId', set.toList());
  }
}
