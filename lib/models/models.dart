import 'dart:convert';

class UserAccount {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String passwordHash;
  final String salt;
  final String styleVibe;
  final String themeKey;
  final double monthlyBudget;
  final String savingsGoalName;
  final double savingsGoalAmount;
  final double totalSaved;
  final String avatarEmoji;
  final bool pinEnabled;
  final String pinCode;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.salt,
    required this.styleVibe,
    required this.themeKey,
    required this.monthlyBudget,
    required this.savingsGoalName,
    required this.savingsGoalAmount,
    required this.totalSaved,
    required this.avatarEmoji,
    required this.pinEnabled,
    required this.pinCode,
    required this.createdAt,
  });

  UserAccount copyWith({
    String? name,
    String? email,
    String? phone,
    String? passwordHash,
    String? salt,
    String? styleVibe,
    String? themeKey,
    double? monthlyBudget,
    String? savingsGoalName,
    double? savingsGoalAmount,
    double? totalSaved,
    String? avatarEmoji,
    bool? pinEnabled,
    String? pinCode,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      styleVibe: styleVibe ?? this.styleVibe,
      themeKey: themeKey ?? this.themeKey,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      savingsGoalName: savingsGoalName ?? this.savingsGoalName,
      savingsGoalAmount: savingsGoalAmount ?? this.savingsGoalAmount,
      totalSaved: totalSaved ?? this.totalSaved,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      pinCode: pinCode ?? this.pinCode,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'passwordHash': passwordHash,
        'salt': salt,
        'styleVibe': styleVibe,
        'themeKey': themeKey,
        'monthlyBudget': monthlyBudget,
        'savingsGoalName': savingsGoalName,
        'savingsGoalAmount': savingsGoalAmount,
        'totalSaved': totalSaved,
        'avatarEmoji': avatarEmoji,
        'pinEnabled': pinEnabled ? 1 : 0,
        'pinCode': pinCode,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromMap(Map<String, dynamic> map) => UserAccount(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        phone: (map['phone'] ?? '') as String,
        passwordHash: map['passwordHash'] as String,
        salt: map['salt'] as String,
        styleVibe: (map['styleVibe'] ?? 'Soft Glam & Chic') as String,
        themeKey: (map['themeKey'] ?? 'roseChampagne') as String,
        monthlyBudget: (map['monthlyBudget'] as num?)?.toDouble() ?? 15000.0,
        savingsGoalName:
            (map['savingsGoalName'] ?? 'Dyson Airwrap Fund') as String,
        savingsGoalAmount:
            (map['savingsGoalAmount'] as num?)?.toDouble() ?? 45900.0,
        totalSaved: (map['totalSaved'] as num?)?.toDouble() ?? 8450.0,
        avatarEmoji: (map['avatarEmoji'] ?? '✨') as String,
        pinEnabled: (map['pinEnabled'] == 1 || map['pinEnabled'] == true),
        pinCode: (map['pinCode'] ?? '2026') as String,
        createdAt: DateTime.tryParse((map['createdAt'] ?? '') as String) ??
            DateTime.now(),
      );
}

class PricePoint {
  final DateTime date;
  final double price;

  const PricePoint({required this.date, required this.price});

  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'price': price,
      };

  factory PricePoint.fromMap(Map<String, dynamic> map) => PricePoint(
        date: DateTime.parse(map['date'] as String),
        price: (map['price'] as num).toDouble(),
      );
}

class StoreOffer {
  final String storeName;
  final int storeColorHex;
  final double price;
  final double mrp;
  final double shippingFee;
  final String deliveryEta;
  final String sellerName;
  final double sellerRating;
  final bool isVerifiedOfficial;
  final String? authenticityWarning;
  final String? couponCode;
  final double couponDiscount;
  final String productUrl;

  const StoreOffer({
    required this.storeName,
    required this.storeColorHex,
    required this.price,
    required this.mrp,
    this.shippingFee = 0,
    required this.deliveryEta,
    required this.sellerName,
    required this.sellerRating,
    this.isVerifiedOfficial = true,
    this.authenticityWarning,
    this.couponCode,
    this.couponDiscount = 0,
    required this.productUrl,
  });

  double get effectivePrice => (price + shippingFee - couponDiscount).clamp(0, 9999999);
}

enum BuyVerdict { buyNow, waitForDrop, fakeSaleAlert }

class ProductItem {
  final String id;
  final String title;
  final String brand;
  final String category;
  final String emoji;
  final String? imageUrl;
  final int accentHex;
  final double currentBestPrice;
  final double lowestEverPrice;
  final double highestPrice;
  final double averagePrice;
  final double mrp;
  final BuyVerdict buyVerdict;
  final String verdictReason;
  final int aiScore;
  final double rating;
  final int reviewCount;
  final List<PricePoint> priceHistory;
  final List<StoreOffer> storeOffers;
  final List<String> lookalikeIds;
  final List<String> tags;
  final bool isCustomTracked;

  const ProductItem({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.emoji,
    this.imageUrl,
    required this.accentHex,
    required this.currentBestPrice,
    required this.lowestEverPrice,
    required this.highestPrice,
    required this.averagePrice,
    required this.mrp,
    required this.buyVerdict,
    required this.verdictReason,
    required this.aiScore,
    required this.rating,
    required this.reviewCount,
    required this.priceHistory,
    required this.storeOffers,
    this.lookalikeIds = const [],
    this.tags = const [],
    this.isCustomTracked = false,
  });

  int get discountPercent =>
      mrp > 0 ? (((mrp - currentBestPrice) / mrp) * 100).round().clamp(0, 99) : 0;

  double get potentialDropSavings =>
      (currentBestPrice - lowestEverPrice).clamp(0, 9999999);
}

class PriceAlertItem {
  final String id;
  final String productId;
  final String productTitle;
  final String brand;
  final String emoji;
  final double currentPrice;
  final double targetPrice;
  final String storeName;
  final bool triggered;
  final bool notifyEmail;
  final bool notifyPush;
  final DateTime createdAt;

  const PriceAlertItem({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.brand,
    required this.emoji,
    required this.currentPrice,
    required this.targetPrice,
    required this.storeName,
    this.triggered = false,
    this.notifyEmail = true,
    this.notifyPush = true,
    required this.createdAt,
  });

  PriceAlertItem copyWith({
    double? currentPrice,
    double? targetPrice,
    bool? triggered,
    bool? notifyEmail,
    bool? notifyPush,
  }) {
    return PriceAlertItem(
      id: id,
      productId: productId,
      productTitle: productTitle,
      brand: brand,
      emoji: emoji,
      currentPrice: currentPrice ?? this.currentPrice,
      targetPrice: targetPrice ?? this.targetPrice,
      storeName: storeName,
      triggered: triggered ?? this.triggered,
      notifyEmail: notifyEmail ?? this.notifyEmail,
      notifyPush: notifyPush ?? this.notifyPush,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'productTitle': productTitle,
        'brand': brand,
        'emoji': emoji,
        'currentPrice': currentPrice,
        'targetPrice': targetPrice,
        'storeName': storeName,
        'triggered': triggered ? 1 : 0,
        'notifyEmail': notifyEmail ? 1 : 0,
        'notifyPush': notifyPush ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PriceAlertItem.fromMap(Map<String, dynamic> map) => PriceAlertItem(
        id: map['id'] as String,
        productId: map['productId'] as String,
        productTitle: map['productTitle'] as String,
        brand: map['brand'] as String,
        emoji: (map['emoji'] ?? '🛍️') as String,
        currentPrice: (map['currentPrice'] as num).toDouble(),
        targetPrice: (map['targetPrice'] as num).toDouble(),
        storeName: map['storeName'] as String,
        triggered: map['triggered'] == 1 || map['triggered'] == true,
        notifyEmail: map['notifyEmail'] == 1 || map['notifyEmail'] == true,
        notifyPush: map['notifyPush'] == 1 || map['notifyPush'] == true,
        createdAt: DateTime.tryParse((map['createdAt'] ?? '') as String) ??
            DateTime.now(),
      );
}

class CouponItem {
  final String id;
  final String store;
  final int storeColorHex;
  final String code;
  final String title;
  final String description;
  final int discountPercent;
  final double flatDiscount;
  final double maxDiscount;
  final double minSpend;
  final String bankOffer;
  final String expiryLabel;
  final int successRate;
  final String category;

  const CouponItem({
    required this.id,
    required this.store,
    required this.storeColorHex,
    required this.code,
    required this.title,
    required this.description,
    this.discountPercent = 0,
    this.flatDiscount = 0,
    required this.maxDiscount,
    required this.minSpend,
    required this.bankOffer,
    required this.expiryLabel,
    required this.successRate,
    required this.category,
  });

  double computeSavings(double cartTotal) {
    if (cartTotal < minSpend) return 0;
    final pctSaving = cartTotal * (discountPercent / 100.0);
    final raw = flatDiscount > 0 ? flatDiscount : pctSaving;
    return raw.clamp(0, maxDiscount);
  }
}

class BeautyDupe {
  final String id;
  final String luxuryName;
  final String luxuryBrand;
  final double luxuryPrice;
  final String luxuryShade;
  final String dupeName;
  final String dupeBrand;
  final double dupePrice;
  final int matchPercent;
  final String keyIngredients;
  final String whyGirlsLoveIt;
  final String bestStore;
  final String emoji;
  final double rating;
  final String category;

  const BeautyDupe({
    required this.id,
    required this.luxuryName,
    required this.luxuryBrand,
    required this.luxuryPrice,
    required this.luxuryShade,
    required this.dupeName,
    required this.dupeBrand,
    required this.dupePrice,
    required this.matchPercent,
    required this.keyIngredients,
    required this.whyGirlsLoveIt,
    required this.bestStore,
    required this.emoji,
    required this.rating,
    required this.category,
  });

  double get amountSaved => (luxuryPrice - dupePrice).clamp(0, 999999);
  int get percentSaved =>
      luxuryPrice > 0 ? ((amountSaved / luxuryPrice) * 100).round() : 0;
}

class SpendRecord {
  final String id;
  final String store;
  final String category;
  final String title;
  final double amount;
  final double savedAmount;
  final DateTime date;

  const SpendRecord({
    required this.id,
    required this.store,
    required this.category,
    required this.title,
    required this.amount,
    required this.savedAmount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'store': store,
        'category': category,
        'title': title,
        'amount': amount,
        'savedAmount': savedAmount,
        'date': date.toIso8601String(),
      };

  factory SpendRecord.fromMap(Map<String, dynamic> map) => SpendRecord(
        id: map['id'] as String,
        store: map['store'] as String,
        category: map['category'] as String,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        savedAmount: (map['savedAmount'] as num).toDouble(),
        date: DateTime.tryParse((map['date'] ?? '') as String) ?? DateTime.now(),
      );
}

class OutfitBoardItem {
  final String id;
  final String occasion;
  final String itemName;
  final String store;
  final double estimatedPrice;
  final double targetBudget;
  final bool purchased;
  final String emoji;

  const OutfitBoardItem({
    required this.id,
    required this.occasion,
    required this.itemName,
    required this.store,
    required this.estimatedPrice,
    required this.targetBudget,
    this.purchased = false,
    this.emoji = '👗',
  });

  OutfitBoardItem copyWith({
    bool? purchased,
    double? estimatedPrice,
    double? targetBudget,
  }) {
    return OutfitBoardItem(
      id: id,
      occasion: occasion,
      itemName: itemName,
      store: store,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      targetBudget: targetBudget ?? this.targetBudget,
      purchased: purchased ?? this.purchased,
      emoji: emoji,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'occasion': occasion,
        'itemName': itemName,
        'store': store,
        'estimatedPrice': estimatedPrice,
        'targetBudget': targetBudget,
        'purchased': purchased ? 1 : 0,
        'emoji': emoji,
      };

  factory OutfitBoardItem.fromMap(Map<String, dynamic> map) => OutfitBoardItem(
        id: map['id'] as String,
        occasion: map['occasion'] as String,
        itemName: map['itemName'] as String,
        store: map['store'] as String,
        estimatedPrice: (map['estimatedPrice'] as num).toDouble(),
        targetBudget: (map['targetBudget'] as num).toDouble(),
        purchased: map['purchased'] == 1 || map['purchased'] == true,
        emoji: (map['emoji'] ?? '👗') as String,
      );
}

class SaleEvent {
  final String id;
  final String title;
  final String platform;
  final int daysAway;
  final String dateRange;
  final String expectedDiscount;
  final String topCategories;
  final String proTip;
  final String emoji;

  const SaleEvent({
    required this.id,
    required this.title,
    required this.platform,
    required this.daysAway,
    required this.dateRange,
    required this.expectedDiscount,
    required this.topCategories,
    required this.proTip,
    required this.emoji,
  });
}

class QuickCompareQuote {
  final String provider;
  final int colorHex;
  final double price;
  final String eta;
  final String badge;
  final String extraNote;
  final bool isCheapest;

  const QuickCompareQuote({
    required this.provider,
    required this.colorHex,
    required this.price,
    required this.eta,
    required this.badge,
    required this.extraNote,
    this.isCheapest = false,
  });
}

String encodeJsonList(List<Map<String, dynamic>> items) => jsonEncode(items);
