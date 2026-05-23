import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/menu_model.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => _items;

  List<CartItem> get cartList => _items.values.toList();

  int get totalCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.values.fold(
        0.0,
        (sum, item) => sum + (double.tryParse(item.dish.price) ?? 0) * item.quantity,
      );

  int getQuantity(int dishId) => _items[dishId]?.quantity ?? 0;

  void addItem(Dish dish) {
    if (_items.containsKey(dish.id)) {
      _items[dish.id]!.quantity++;
    } else {
      _items[dish.id] = CartItem(dish: dish);
    }
    notifyListeners();
  }

  void removeItem(Dish dish) {
    if (!_items.containsKey(dish.id)) return;
    if (_items[dish.id]!.quantity <= 1) {
      _items.remove(dish.id);
    } else {
      _items[dish.id]!.quantity--;
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
