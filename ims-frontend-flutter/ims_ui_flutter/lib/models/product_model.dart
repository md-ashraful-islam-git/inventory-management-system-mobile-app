class Product {
  final int? id;
  final int? productId;
  final int? categoryId;
  final int? supplierId;
  final String name;
  final String sku;
  final double? price;
  final double? purchasePrice;
  final int? stockQuantity;
  final String? description;
  final String? imageUrl;
  final DateTime? expiryDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    this.id,
    this.productId,
    this.categoryId,
    this.supplierId,
    required this.name,
    required this.sku,
    this.price,
    this.purchasePrice,
    this.stockQuantity,
    this.description,
    this.imageUrl,
    this.expiryDate,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return null;
      return DateTime.tryParse(dateStr);
    }

    return Product(
      id: json['id'],
      productId: json['productId'],
      categoryId: json['categoryId'],
      supplierId: json['supplierId'],
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      price: (json['price'] as num?)?.toDouble(),
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
      stockQuantity: json['stockQuantity'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      expiryDate: parseDate(json['expiryDate']),
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'sku': sku,
      'description': description,
      'imageUrl': imageUrl,
    };
    if (expiryDate != null) data['expiryDate'] = expiryDate!.toIso8601String().split('T').first + " 00:00:00";
    // Only include price/stock if they are explicitly set (for update flow)
    if (price != null) data['price'] = price;
    if (purchasePrice != null) data['purchasePrice'] = purchasePrice;
    if (stockQuantity != null) data['stockQuantity'] = stockQuantity;
    if (id != null) data['id'] = id;
    if (productId != null) data['productId'] = productId;
    if (categoryId != null) data['categoryId'] = categoryId;
    if (supplierId != null) data['supplierId'] = supplierId;
    return data;
  }
}
