import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/product.dart';

/// Padanan ProductDao.kt — semua query produk via Supabase PostgREST.
///
/// Pemetaan DAO lama -> Supabase:
/// - SELECT * ORDER BY id DESC            -> select().order('created_at', ascending: false)
/// - SELECT * WHERE status ORDER BY id    -> eq('device_id').eq('status').order(...)
/// - SELECT * WHERE id = :id              -> eq('id').single()
/// - INSERT / UPDATE / DELETE             -> insert / update / delete
class SupabaseService {
  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError('Supabase belum dikonfigurasi');
    }
    return Supabase.instance.client;
  }

  static const String _table = 'products';

  /// Home: semua produk, terbaru di atas (meniru ORDER BY id DESC).
  Future<List<Product>> getProducts() async {
    final data = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    return (data as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// My Items: produk milik perangkat ini, terbaru di atas.
  Future<List<Product>> getProductsByDeviceAndStatus(
    String deviceId,
    String status,
  ) async {
    final data = await _client
        .from(_table)
        .select()
        .eq('device_id', deviceId)
        .eq('status', status)
        .order('created_at', ascending: false);
    return (data as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Detail & Edit: satu produk berdasarkan id.
  Future<Product> getProductById(String id) async {
    final data =
        await _client.from(_table).select().eq('id', id).single();
    return Product.fromMap(data);
  }

  /// Publish: insert dan kembalikan row hasil insert (meniru
  /// INSERT ... ON CONFLICT REPLACE lama yang mengembalikan id).
  Future<Product> insertProduct(Product product) async {
    final row = {...product.toMap()}..remove('id');
    final data = await _client.from(_table).insert(row).select().single();
    return Product.fromMap(data);
  }

  /// Edit produk (id, device_id, created_at tidak berubah).
  Future<void> updateProduct(Product product) async {
    final row = {
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'condition': product.condition,
      'description': product.description,
      'location': product.location,
      'image_url': product.imageUrl,
      'seller_name': product.sellerName,
      'whatsapp': product.whatsapp,
      'status': product.status.value,
    };
    await _client.from(_table).update(row).eq('id', product.id);
  }

  /// Hapus produk.
  Future<void> deleteProduct(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }

  /// Toggle status terjual/tersedia.
  Future<void> updateStatus(String id, String status) async {
    await _client.from(_table).update({'status': status}).eq('id', id);
  }
}
