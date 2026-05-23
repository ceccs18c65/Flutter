import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/menu_model.dart';

class MenuProvider extends ChangeNotifier {
  static const String _apiUrl =
      'https://faheemkodi.github.io/mock-menu-api/menu.json';

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  int _selectedCategoryIndex = 0;
  int get selectedCategoryIndex => _selectedCategoryIndex;

  List<Dish> get currentDishes =>
      _categories.isEmpty ? [] : _categories[_selectedCategoryIndex].dishes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> fetchMenu() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final menuData = MenuData.fromJson(data);
        _categories = menuData.categories;
        _selectedCategoryIndex = 0;
      } else {
        _error = 'Failed to load menu (${response.statusCode})';
      }
    } catch (e) {
      _error = 'Network error: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectCategory(int index) {
    _selectedCategoryIndex = index;
    notifyListeners();
  }
}
