class CartItem {
  double price;
  int quantity;

  CartItem({required this.price, required this.quantity});

  double get subtotal => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'price': price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}
