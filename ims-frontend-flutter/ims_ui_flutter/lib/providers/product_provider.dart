import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../core/api_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Product> _products = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  Future<void> fetchProducts({String? searchText}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get(
        '/api/products/all',
        queryParameters: searchText != null ? {'searchText': searchText} : null,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['products'] ?? [];
        _products = data.map((item) => Product.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// [imageFile] — use XFile from image_picker. Works on both web and mobile.
  Future<String?> addProduct(Product product, {XFile? imageFile}) async {
    try {
      final response = await _apiService.postMultipart(
        '/api/products/add',
        product.toJson(),
        imageFile: imageFile,
      );
      if (response.statusCode == 200) {
        await fetchProducts();
        return null;
      }
      return 'Failed to add product';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }


  Future<String?> updateProduct(Product product, {XFile? imageFile}) async {
    try {
      final data = product.toJson();
      final response = await _apiService.putMultipart(
        '/api/products/update',
        data,
        imageFile: imageFile,
      );
      if (response.statusCode == 200) {
        await fetchProducts();
        return null;
      }
      return 'Failed to update product';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }

  Future<String?> deleteProduct(int id) async {
    try {
      final response = await _apiService.delete('/api/products/delete/$id');
      if (response.statusCode == 200) {
        await fetchProducts();
        return null;
      }
      return 'Failed to delete product';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }
}
