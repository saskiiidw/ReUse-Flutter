import 'package:url_launcher/url_launcher.dart';

import '../models/product.dart';
import '../utils/formatter.dart';

/// Padanan logika chat WhatsApp di ProductDetailScreen.kt (§3.9).
class WaService {
  /// `08xx...` -> `62xx...` (meniru startsWith("0") di Kotlin).
  static String normalizePhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.startsWith('0')) {
      return '62${cleaned.substring(1)}';
    }
    return cleaned;
  }

  static String buildMessage(String productName, int price) {
    return 'Halo, saya tertarik dengan barang $productName '
        '(${formatRupiah(price)}) di ReUse. Apakah masih ada?';
  }

  static Uri buildUrl(String phone, String message) {
    return Uri.parse(
      'https://api.whatsapp.com/send'
      '?phone=${Uri.encodeComponent(normalizePhone(phone))}'
      '&text=${Uri.encodeComponent(message)}',
    );
  }

  /// Buka WhatsApp untuk produk tertentu dengan template pesan (§3.9).
  /// Return true jika berhasil diluncurkan.
  static Future<bool> chatProduct(Product product) async {
    final url = buildUrl(
      product.whatsapp,
      buildMessage(product.name, product.price),
    );
    return _launch(url);
  }

  static Future<bool> _launch(Uri url) async {
    return launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
