import 'product.dart';

class OrderItem {
  final Product product;

  bool completed;

  OrderItem({required this.product, this.completed = false});

  void complete() {
    completed = true;
  }

  void reset() {
    completed = false;
  }
}
