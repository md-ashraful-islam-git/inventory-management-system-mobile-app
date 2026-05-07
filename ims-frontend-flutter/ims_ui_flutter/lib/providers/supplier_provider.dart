import 'package:flutter/material.dart';
import '../models/supplier_model.dart';
import '../core/api_service.dart';

class SupplierProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Supplier> _suppliers = [];
  bool _isLoading = false;

  List<Supplier> get suppliers => _suppliers;
  bool get isLoading => _isLoading;

  Future<void> fetchSuppliers() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/api/suppliers/all');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['suppliers'] ?? [];
        _suppliers = data.map((item) => Supplier.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching suppliers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addSupplier(Supplier supplier) async {
    try {
      final response = await _apiService.post('/api/suppliers/add', data: supplier.toJson());
      if (response.statusCode == 200) {
        await fetchSuppliers();
        return null;
      }
      return 'Failed to add supplier';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }

  Future<String?> updateSupplier(int id, Supplier supplier) async {
    try {
      final response = await _apiService.put('/api/suppliers/update/$id', data: supplier.toJson());
      if (response.statusCode == 200) {
        await fetchSuppliers();
        return null;
      }
      return 'Failed to update supplier';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }

  Future<String?> deleteSupplier(int id) async {
    try {
      final response = await _apiService.delete('/api/suppliers/delete/$id');
      if (response.statusCode == 200) {
        await fetchSuppliers();
        return null;
      }
      return 'Failed to delete supplier';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }
}
