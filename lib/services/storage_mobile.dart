import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';
import 'storage_service.dart';
import 'storage_web.dart';

StorageBackend createStorageBackend() => MobileSqliteStorage();

class MobileSqliteStorage implements StorageBackend {
  Database? _db;
  late SharedPreferences _prefs;
  WebPrefsStorage? _fallback;

  @override
  Future<void> init() async {
    if (_db != null || _fallback != null) return;
    _prefs = await SharedPreferences.getInstance();
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'velvet_cart_v1.db');
      _db = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE users (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              email TEXT UNIQUE NOT NULL,
              phone TEXT,
              passwordHash TEXT NOT NULL,
              salt TEXT NOT NULL,
              styleVibe TEXT,
              themeKey TEXT,
              monthlyBudget REAL,
              savingsGoalName TEXT,
              savingsGoalAmount REAL,
              totalSaved REAL,
              avatarEmoji TEXT,
              pinEnabled INTEGER,
              pinCode TEXT,
              createdAt TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE alerts (
              id TEXT PRIMARY KEY,
              userId TEXT NOT NULL,
              productId TEXT NOT NULL,
              productTitle TEXT NOT NULL,
              brand TEXT NOT NULL,
              emoji TEXT,
              currentPrice REAL,
              targetPrice REAL,
              storeName TEXT,
              triggered INTEGER,
              notifyEmail INTEGER,
              notifyPush INTEGER,
              createdAt TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE spend_records (
              id TEXT PRIMARY KEY,
              userId TEXT NOT NULL,
              store TEXT NOT NULL,
              category TEXT NOT NULL,
              title TEXT NOT NULL,
              amount REAL NOT NULL,
              savedAmount REAL NOT NULL,
              date TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE outfit_board (
              id TEXT PRIMARY KEY,
              userId TEXT NOT NULL,
              occasion TEXT NOT NULL,
              itemName TEXT NOT NULL,
              store TEXT NOT NULL,
              estimatedPrice REAL NOT NULL,
              targetBudget REAL NOT NULL,
              purchased INTEGER NOT NULL,
              emoji TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE user_flags (
              userId TEXT NOT NULL,
              flagType TEXT NOT NULL,
              itemId TEXT NOT NULL,
              PRIMARY KEY (userId, flagType, itemId)
            )
          ''');
        },
      );
    } catch (_) {
      final fb = WebPrefsStorage();
      await fb.init();
      _fallback = fb;
    }
  }

  Database get _database {
    final db = _db;
    if (db == null) throw StateError('Database not initialized');
    return db;
  }

  @override
  Future<bool> hasSeenOnboarding() async =>
      _fallback?.hasSeenOnboarding() ??
      Future.value(_prefs.getBool('seen_onboarding') ?? false);

  @override
  Future<void> setSeenOnboarding(bool seen) async =>
      _fallback?.setSeenOnboarding(seen) ??
      _prefs.setBool('seen_onboarding', seen);

  @override
  Future<String?> getSessionUserId() async =>
      _fallback?.getSessionUserId() ??
      Future.value(_prefs.getString('session_user_id'));

  @override
  Future<void> setSessionUserId(String? userId) async {
    if (_fallback != null) return _fallback!.setSessionUserId(userId);
    if (userId == null) {
      await _prefs.remove('session_user_id');
    } else {
      await _prefs.setString('session_user_id', userId);
    }
  }

  @override
  Future<String> getApiBaseUrl() async =>
      _fallback?.getApiBaseUrl() ??
      Future.value(_prefs.getString('api_base_url') ?? '');

  @override
  Future<void> setApiBaseUrl(String url) async =>
      _fallback?.setApiBaseUrl(url) ??
      _prefs.setString('api_base_url', url.trim());

  @override
  Future<UserAccount?> findUserByEmail(String email) async {
    if (_fallback != null) return _fallback!.findUserByEmail(email);
    final rows = await _database.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  @override
  Future<UserAccount?> findUserById(String id) async {
    if (_fallback != null) return _fallback!.findUserById(id);
    final rows = await _database.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  @override
  Future<void> saveUser(UserAccount user) async {
    if (_fallback != null) return _fallback!.saveUser(user);
    await _database.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<PriceAlertItem>> getAlerts(String userId) async {
    if (_fallback != null) return _fallback!.getAlerts(userId);
    final rows = await _database.query(
      'alerts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return rows.map(PriceAlertItem.fromMap).toList();
  }

  @override
  Future<void> saveAlert(String userId, PriceAlertItem alert) async {
    if (_fallback != null) return _fallback!.saveAlert(userId, alert);
    final data = alert.toMap()..['userId'] = userId;
    await _database.insert(
      'alerts',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteAlert(String userId, String alertId) async {
    if (_fallback != null) return _fallback!.deleteAlert(userId, alertId);
    await _database.delete(
      'alerts',
      where: 'userId = ? AND id = ?',
      whereArgs: [userId, alertId],
    );
  }

  @override
  Future<List<SpendRecord>> getSpendRecords(String userId) async {
    if (_fallback != null) return _fallback!.getSpendRecords(userId);
    final rows = await _database.query(
      'spend_records',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return rows.map(SpendRecord.fromMap).toList();
  }

  @override
  Future<void> saveSpendRecord(String userId, SpendRecord record) async {
    if (_fallback != null) return _fallback!.saveSpendRecord(userId, record);
    final data = record.toMap()..['userId'] = userId;
    await _database.insert(
      'spend_records',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteSpendRecord(String userId, String recordId) async {
    if (_fallback != null) {
      return _fallback!.deleteSpendRecord(userId, recordId);
    }
    await _database.delete(
      'spend_records',
      where: 'userId = ? AND id = ?',
      whereArgs: [userId, recordId],
    );
  }

  @override
  Future<List<OutfitBoardItem>> getOutfitItems(String userId) async {
    if (_fallback != null) return _fallback!.getOutfitItems(userId);
    final rows = await _database.query(
      'outfit_board',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return rows.map(OutfitBoardItem.fromMap).toList();
  }

  @override
  Future<void> saveOutfitItem(String userId, OutfitBoardItem item) async {
    if (_fallback != null) return _fallback!.saveOutfitItem(userId, item);
    final data = item.toMap()..['userId'] = userId;
    await _database.insert(
      'outfit_board',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteOutfitItem(String userId, String itemId) async {
    if (_fallback != null) return _fallback!.deleteOutfitItem(userId, itemId);
    await _database.delete(
      'outfit_board',
      where: 'userId = ? AND id = ?',
      whereArgs: [userId, itemId],
    );
  }

  @override
  Future<Set<String>> getSavedDupeIds(String userId) async {
    if (_fallback != null) return _fallback!.getSavedDupeIds(userId);
    final rows = await _database.query(
      'user_flags',
      where: 'userId = ? AND flagType = ?',
      whereArgs: [userId, 'dupe'],
    );
    return rows.map((r) => r['itemId'] as String).toSet();
  }

  @override
  Future<void> toggleSavedDupeId(
      String userId, String dupeId, bool saved) async {
    if (_fallback != null) {
      return _fallback!.toggleSavedDupeId(userId, dupeId, saved);
    }
    if (saved) {
      await _database.insert(
        'user_flags',
        {'userId': userId, 'flagType': 'dupe', 'itemId': dupeId},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      await _database.delete(
        'user_flags',
        where: 'userId = ? AND flagType = ? AND itemId = ?',
        whereArgs: [userId, 'dupe', dupeId],
      );
    }
  }

  @override
  Future<Set<String>> getSaleReminders(String userId) async {
    if (_fallback != null) return _fallback!.getSaleReminders(userId);
    final rows = await _database.query(
      'user_flags',
      where: 'userId = ? AND flagType = ?',
      whereArgs: [userId, 'sale'],
    );
    return rows.map((r) => r['itemId'] as String).toSet();
  }

  @override
  Future<void> toggleSaleReminder(
      String userId, String saleId, bool enabled) async {
    if (_fallback != null) {
      return _fallback!.toggleSaleReminder(userId, saleId, enabled);
    }
    if (enabled) {
      await _database.insert(
        'user_flags',
        {'userId': userId, 'flagType': 'sale', 'itemId': saleId},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      await _database.delete(
        'user_flags',
        where: 'userId = ? AND flagType = ? AND itemId = ?',
        whereArgs: [userId, 'sale', saleId],
      );
    }
  }
}
