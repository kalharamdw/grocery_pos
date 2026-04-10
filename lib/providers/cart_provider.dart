import 'package:flutter/material.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  List<Product> cart = [];
  double total = 0;

  void add(Product p) {
    final i = cart.indexWhere((e) => e.barcode == p.barcode);

    if (i >= 0) {
      cart[i].quantity++;
    } else {
      cart.add(p);
    }

    calculate();
    notifyListeners();
  }

  void calculate() {
    total = cart.fold(
        0, (sum, item) => sum + item.price * item.quantity);
  }

  void clear() {
    cart.clear();
    total = 0;
    notifyListeners();
  }
}