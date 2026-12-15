import 'dart:convert';

enum ProductStatus { available, sold }

extension ProductStatusX on ProductStatus {
  String get value => this == ProductStatus.available ? 'AVAILABLE' : 'SOLD';

  static ProductStatus fromValue(String value) =>
      value == 'SOLD' ? ProductStatus.sold : ProductStatus.available;
}

class Product {
  final String id;
  final String deviceId;
  final String name;
  final String category;
  final int price;
  final String condition;
  final String description;
  final String location;
  final String imageUrl;
  final String sellerName;
  final String whatsapp;
  final ProductStatus status;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.deviceId,
    required this.name,
    required this.category,
    required this.price,
    required this.condition,
    required this.description,
    required this.location,
    required this.imageUrl,
    required this.sellerName,
    required this.whatsapp,
    required this.status,
    required this.createdAt,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      deviceId: (map['device_id'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      category: (map['category'] ?? '') as String,
      price: (map['price'] as num?)?.toInt() ?? 0,
      condition: (map['condition'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      location: (map['location'] ?? '') as String,
      imageUrl: (map['image_url'] ?? '') as String,
      sellerName: (map['seller_name'] ?? '') as String,
      whatsapp: (map['whatsapp'] ?? '') as String,
      status: ProductStatusX.fromValue((map['status'] ?? 'AVAILABLE') as String),
      createdAt: DateTime.tryParse((map['created_at'] ?? '') as String) ??
          DateTime.now(),
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) => Product.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'device_id': deviceId,
      'name': name,
      'category': category,
      'price': price,
      'condition': condition,
      'description': description,
      'location': location,
      'image_url': imageUrl,
      'seller_name': sellerName,
      'whatsapp': whatsapp,
      'status': status.value,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory Product.fromJsonString(String source) =>
      Product.fromJson(jsonDecode(source) as Map<String, dynamic>);

  String toJsonString() => jsonEncode(toMap());

  Product copyWith({
    String? id,
    String? deviceId,
    String? name,
    String? category,
    int? price,
    String? condition,
    String? description,
    String? location,
    String? imageUrl,
    String? sellerName,
    String? whatsapp,
    ProductStatus? status,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      sellerName: sellerName ?? this.sellerName,
      whatsapp: whatsapp ?? this.whatsapp,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
