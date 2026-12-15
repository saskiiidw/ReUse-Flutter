// Konstanta aplikasi — port dari konstanta UI Kotlin (§3.2, §3.3).

library;

/// 8 kategori (CategoryChips.kt). Dipakai juga di dropdown Sell/Edit
/// tanpa item pertama "Semua".
const List<String> categories = [
  'Semua',
  'Fashion',
  'Sepatu',
  'Elektronik',
  'Tas',
  'Buku',
  'Gaming',
  'Lainnya',
];

/// Kategori untuk dropdown Sell/Edit (tanpa "Semua", default "Fashion").
const List<String> productCategories = [
  'Fashion',
  'Sepatu',
  'Elektronik',
  'Tas',
  'Buku',
  'Gaming',
  'Lainnya',
];

/// 3 kondisi barang (SellScreen.kt).
const List<String> conditions = ['Baik', 'Sangat Baik', 'Seperti Baru'];

/// Kategori default filter Home.
const String defaultCategory = 'Semua';

/// Kondisi default form Sell/Edit.
const String defaultCondition = 'Baik';

/// Nama asset fallback — dipakai saat imageUrl kosong / gagal load.
const String fallbackImageAsset = 'product_converse';
