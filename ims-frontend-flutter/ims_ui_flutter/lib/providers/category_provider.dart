import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../core/api_service.dart';

class CategoryProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/api/categories/all');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['categories'] ?? [];
        _categories = data.map((item) => Category.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addCategory(Category category) async {
    try {
      final response = await _apiService.post('/api/categories/add', data: category.toJson());
      if (response.statusCode == 200) {
        await fetchCategories();
        return null;
      }
      return 'Failed to add category';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }

  Future<String?> updateCategory(int id, Category category) async {
    try {
      final response = await _apiService.put('/api/categories/update/$id', data: category.toJson());
      if (response.statusCode == 200) {
        await fetchCategories();
        return null;
      }
      return 'Failed to update category';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }

  Future<String?> deleteCategory(int id) async {
    try {
      final response = await _apiService.delete('/api/categories/delete/$id');
      if (response.statusCode == 200) {
        await fetchCategories();
        return null;
      }
      return 'Failed to delete category';
    } catch (e) {
      return _apiService.getErrorMessage(e);
    }
  }
}
