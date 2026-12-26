import '../models/models.dart';
import 'storage_mobile.dart' if (dart.library.js_interop) 'storage_web.dart'
    as impl;

abstract class StorageBackend {
  Future<void> init();
  Future<bool> hasSeenOnboarding();
  Future<void> setSeenOnboarding(bool seen);

  Future<String?> getSessionUserId();
  Future<void> setSessionUserId(String? userId);

  Future<String> getApiBaseUrl();
  Future<void> setApiBaseUrl(String url);

  Future<UserAccount?> findUserByEmail(String email);
  Future<UserAccount?> findUserById(String id);
  Future<void> saveUser(UserAccount user);

  Future<List<PriceAlertItem>> getAlerts(String userId);
  Future<void> saveAlert(String userId, PriceAlertItem alert);
  Future<void> deleteAlert(String userId, String alertId);

  Future<List<SpendRecord>> getSpendRecords(String userId);
  Future<void> saveSpendRecord(String userId, SpendRecord record);
  Future<void> deleteSpendRecord(String userId, String recordId);

  Future<List<OutfitBoardItem>> getOutfitItems(String userId);
  Future<void> saveOutfitItem(String userId, OutfitBoardItem item);
  Future<void> deleteOutfitItem(String userId, String itemId);

  Future<Set<String>> getSavedDupeIds(String userId);
  Future<void> toggleSavedDupeId(String userId, String dupeId, bool saved);

  Future<Set<String>> getSaleReminders(String userId);
  Future<void> toggleSaleReminder(String userId, String saleId, bool enabled);
}

class StorageService {
  static final StorageBackend instance = impl.createStorageBackend();
}
