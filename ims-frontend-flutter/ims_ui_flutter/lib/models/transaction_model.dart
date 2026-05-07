import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'product_model.dart';
import 'supplier_model.dart';
import 'user_model.dart';

// IMPORTANT: These enum names MUST match the backend Java enum string values exactly.
enum TransactionType { PURCHASE, SALE, RETURN_TO_SUPPLIER }

enum TransactionStatus { COMPLETED, CANCELLED, PENDING, PROCESSING }

class Transaction {
  final int? id;
  final int totalProducts;
  final double totalPrice;
  final double? purchasePrice;
  final TransactionType transactionType;
  final TransactionStatus status;
  final String? description;
  final DateTime? updatedAt;
  final DateTime? createdAt;
  final User? user;
  final Product? product;
  final Supplier? supplier;

  Transaction({
    this.id,
    required this.totalProducts,
    required this.totalPrice,
    this.purchasePrice,
    required this.transactionType,
    required this.status,
    this.description,
    this.updatedAt,
    this.createdAt,
    this.user,
    this.product,
    this.supplier,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return DateTime.now();
      try {
        // First try standard ISO 8601
        return DateTime.parse(dateStr);
      } catch (_) {
        try {
          // Then try the backend specific format
          return DateFormat("yyyy-MM-dd HH:mm:ss").parse(dateStr);
        } catch (e) {
          debugPrint('Error parsing date "$dateStr": $e');
          return DateTime.now();
        }
      }
    }

    return Transaction(
      id: json['id'],
      totalProducts: json['totalProducts'] ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
      transactionType: TransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['transactionType'],
        orElse: () => TransactionType.PURCHASE,
      ),
      status: TransactionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => TransactionStatus.PENDING,
      ),
      description: json['description'],
      updatedAt: parseDate(json['updatedAt']),
      createdAt: parseDate(json['createdAt']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      product: json['product'] != null ? Product.fromJson(json['product']) : null,
      supplier: json['supplier'] != null ? Supplier.fromJson(json['supplier']) : null,
    );
  }
}
