class CartItem {
  final String id;
  final String productId;
  final String name;
  final double price;
  final String image;
  int quantity;
  final String? size;
  final String? color;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.image,
    required this.quantity,
    this.size,
    this.color,
  });

  /// Creates a copy of this CartItem with optionally replaced values
  CartItem copyWith({
    String? id,
    String? productId,
    String? name,
    double? price,
    String? image,
    int? quantity,
    String? size,
    String? color,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      image: image ?? this.image,
      quantity: quantity ?? this.quantity,
      size: size ?? this.size,
      color: color ?? this.color,
    );
  }

  /// Returns the total price for this item (price * quantity)
  double get totalPrice => price * quantity;

  /// Alias for totalPrice - returns the subtotal for this item
  double get subtotal => price * quantity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          productId == other.productId &&
          size == other.size &&
          color == other.color;

  @override
  int get hashCode =>
      id.hashCode ^
      productId.hashCode ^
      (size?.hashCode ?? 0) ^
      (color?.hashCode ?? 0);
}
