import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/dashboard_stats_model.dart';
import '../core/api_service.dart';

class TransactionProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  int _totalPages = 0;
  int _totalElements = 0;
  DashboardStats? _stats;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;
  DashboardStats? get stats => _stats;

  Future<void> fetchTransactions({int page = 0, int size = 10, String? searchText}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/api/transactions/all', queryParameters: {
        'page': page,
        'size': size,
        if (searchText != null && searchText.isNotEmpty) 'searchText': searchText,
      });
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['transactions'] ?? [];
        debugPrint('Fetched ${data.length} transactions from API');
        if (data.isEmpty) {
          debugPrint('DEBUG: Full API Response: ${response.data}');
        }
        try {
          _transactions = data.map((item) {
            try {
              return Transaction.fromJson(item);
            } catch (itemError) {
              debugPrint('Mapping Error for individual transaction item: $itemError\nItem Data: $item');
              rethrow;
            }
          }).toList();
        } catch (e) {
          debugPrint('Mapping Error in transactions list: $e');
        }
        _totalPages = response.data['totalPages'] ?? 0;
        _totalElements = (response.data['totalElement'] ?? response.data['totalElements'] ?? 0).toInt();
        debugPrint('Total elements: $_totalElements, Total pages: $_totalPages');
      }
    } catch (e) {
      debugPrint('Error fetching transactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStats() async {
    try {
      final response = await _apiService.get('/api/dashboard/stats');
      if (response.statusCode == 200) {
        if (response.data['dashboard'] != null) {
          _stats = DashboardStats.fromJson(response.data['dashboard']);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error fetching stats: $e');
    }
  }


  /// [newSellingPrice]
  /// [purchasePrice]
  Future<String?> purchase(
    int productId,
    int supplierId,
    int quantity,
    String description,
    double newSellingPrice,
    double purchasePrice,
  ) async {
    try {
      final response = await _apiService.post('/api/transactions/purchase', data: {
        'productId': productId,
        'supplierId': supplierId,
        'quantity': quantity,
        'description': description,
        'newSellingPrice': newSellingPrice,
        'purchasePrice': purchasePrice,
      });
      if (response.statusCode == 200) {
        return null; // success
      }
      return 'Failed to complete purchase';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }


  Future<String?> sell(int productId, int quantity, String description) async {
    try {
      final response = await _apiService.post('/api/transactions/sell', data: {
        'productId': productId,
        'quantity': quantity,
        'description': description,
      });
      if (response.statusCode == 200) {
        return null; // success
      }
      return 'Failed to complete sale';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }

  Future<String?> updateTransactionStatus(int id, TransactionStatus status) async {
    try {
      final response = await _apiService.put('/api/transactions/update/$id', data: {}, queryParameters: {
        'status': status.toString().split('.').last,
      });
      if (response.statusCode == 200) {
        await fetchTransactions();
        return null;
      }
      return 'Failed to update status';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }
}
