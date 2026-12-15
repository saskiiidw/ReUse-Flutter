import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

/// Hive boxes (Box\<String\> tanpa TypeAdapter custom):
/// - `session`: device_id + seller_name (pengganti "data lokal = milikku")
/// - `product_cache`: JSON daftar produk + timestamp (baca offline)
class HiveService {
  static const String sessionBoxName = 'session';
  static const String productCacheBoxName = 'product_cache';

  static const String deviceIdKey = 'device_id';
  static const String sellerNameKey = 'seller_name';
  static const String productsJsonKey = 'products_json';
  static const String cachedAtKey = 'cached_at';

  Box<String>? _sessionBox;
  Box<String>? _productCacheBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _sessionBox = await Hive.openBox<String>(sessionBoxName);
    _productCacheBox = await Hive.openBox<String>(productCacheBoxName);

    // device_id dibuat sekali saat first-run (uuid v4)
    if (_sessionBox!.get(deviceIdKey) == null) {
      await _sessionBox!.put(deviceIdKey, const Uuid().v4());
    }
  }

  // ---------- Session ----------

  String get deviceId => _sessionBox?.get(deviceIdKey) ?? '';

  String get sellerName => _sessionBox?.get(sellerNameKey) ?? 'Saya';

  Future<void> setSellerName(String name) =>
      _sessionBox!.put(sellerNameKey, name);

  // ---------- Product cache ----------

  Future<void> cacheProducts(String productsJson) async {
    await _productCacheBox?.put(productsJsonKey, productsJson);
    await _productCacheBox?.put(
      cachedAtKey,
      DateTime.now().toIso8601String(),
    );
  }

  String? get cachedProductsJson =>
      _productCacheBox?.get(productsJsonKey);

  DateTime? get cachedAt {
    final raw = _productCacheBox?.get(cachedAtKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> clearProductCache() async {
    await _productCacheBox?.delete(productsJsonKey);
    await _productCacheBox?.delete(cachedAtKey);
  }
}
