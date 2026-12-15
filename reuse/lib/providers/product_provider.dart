import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/hive_service.dart';
import '../services/supabase_service.dart';
import '../utils/constants.dart';

/// State management utama untuk katalog, pencarian, My Items, dan mutasi produk.
class ProductProvider extends ChangeNotifier {
  final SupabaseService _supabaseService;
  final HiveService _hiveService;

  ProductProvider(this._supabaseService, this._hiveService);

  List<Product> _allProducts = [];
  String _searchQuery = '';
  String _selectedCategory = defaultCategory;
  ProductStatus _myItemsFilter = ProductStatus.available;
  bool _isLoading = false;
  bool _fromCache = false;
  final Queue<String> _snackbarQueue = Queue<String>();

  List<Product> get allProducts => List.unmodifiable(_allProducts);
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ProductStatus get myItemsFilter => _myItemsFilter;
  bool get isLoading => _isLoading;
  bool get fromCache => _fromCache;
  String? get snackbarMessage =>
      _snackbarQueue.isEmpty ? null : _snackbarQueue.first;

  /// Produk untuk Home: filter berdasarkan searchQuery (name, location, description)
  /// AND selectedCategory (case-insensitive). Semua status tetap ditampilkan.
  List<Product> get filteredHomeProducts {
    final query = _searchQuery.trim().toLowerCase();
    final category = _selectedCategory.toLowerCase();
    final isAllCategory = category == defaultCategory.toLowerCase();

    return _allProducts.where((product) {
      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.location.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);

      final matchesCategory =
          isAllCategory || product.category.toLowerCase() == category;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  /// Produk untuk My Items: milik device_id perangkat ini AND status sesuai filter,
  /// diurutkan dari yang terbaru (createdAt desc).
  List<Product> get myItemsProducts {
    final myDeviceId = _hiveService.deviceId;
    final items = _allProducts
        .where((p) => p.deviceId == myDeviceId && p.status == _myItemsFilter)
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Product? findById(String id) {
    for (final product in _allProducts) {
      if (product.id == id) return product;
    }
    return null;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setMyItemsFilter(ProductStatus status) {
    if (_myItemsFilter == status) return;
    _myItemsFilter = status;
    notifyListeners();
  }

  void _enqueueSnackbar(String message) {
    _snackbarQueue.addLast(message);
    notifyListeners();
  }

  void clearSnackbar() {
    if (_snackbarQueue.isEmpty) return;
    _snackbarQueue.removeFirst();
    notifyListeners();
  }

  /// Fetch dari Supabase, simpan ke Hive cache.
  /// Jika fetch gagal dan cache tersedia, gunakan cache dengan flag fromCache = true.
  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final products = await _supabaseService.getProducts();
      _allProducts = products;
      _fromCache = false;

      final encoded = jsonEncode(products.map((p) => p.toMap()).toList());
      await _hiveService.cacheProducts(encoded);
    } catch (_) {
      final cachedJson = _hiveService.cachedProductsJson;
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final decoded = jsonDecode(cachedJson) as List<dynamic>;
        _allProducts = decoded
            .map((e) => Product.fromMap(e as Map<String, dynamic>))
            .toList();
        _fromCache = true;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> publishProduct({
    required String name,
    required String category,
    required int price,
    required String condition,
    required String description,
    required String location,
    required String whatsapp,
    String imageUrl = '',
  }) async {
    final newProduct = Product(
      id: '',
      deviceId: _hiveService.deviceId,
      name: name.trim(),
      category: category,
      price: price,
      condition: condition,
      description: description.trim(),
      location: location.trim(),
      imageUrl: imageUrl.trim(),
      sellerName: _hiveService.sellerName,
      whatsapp: whatsapp.trim(),
      status: ProductStatus.available,
      createdAt: DateTime.now(),
    );

    await _supabaseService.insertProduct(newProduct);
    await loadProducts();
    _enqueueSnackbar('✓ Barang berhasil dipublikasikan');
  }

  Future<void> updateProduct(Product product) async {
    await _supabaseService.updateProduct(product);
    await loadProducts();
    _enqueueSnackbar('✓ Barang berhasil diperbarui');
  }

  Future<void> deleteProduct(String id) async {
    await _supabaseService.deleteProduct(id);
    await loadProducts();
    _enqueueSnackbar('✓ Barang berhasil dihapus');
  }

  Future<void> toggleStatus(Product product) async {
    final nextStatus = product.status == ProductStatus.available
        ? ProductStatus.sold
        : ProductStatus.available;

    await _supabaseService.updateStatus(product.id, nextStatus.value);
    await loadProducts();

    _enqueueSnackbar(
      nextStatus == ProductStatus.sold
          ? '✓ Barang ditandai sebagai terjual'
          : '✓ Barang tersedia kembali',
    );
  }
}
