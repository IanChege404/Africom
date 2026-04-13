import 'cart_item_model.dart';
import 'address_model.dart';

class OrderModel {
  final String orderId;
  final List<CartItem> cartItems;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double tax;
  final double total;
  final String status; // processing, shipped, delivered, cancelled
  final AddressModel deliveryAddress;
  final String paymentMethod; // mpesa, airtel, card, cod, wallet
  final DateTime createdAt;
  final DateTime estimatedDelivery;
  final String? paymentPhone; // M-Pesa or Airtel phone
  final String? cardLast4; // Last 4 digits for card payments

  OrderModel({
    required this.orderId,
    required this.cartItems,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.tax,
    required this.total,
    required this.status,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.createdAt,
    required this.estimatedDelivery,
    this.paymentPhone,
    this.cardLast4,
  });

  OrderModel copyWith({
    String? orderId,
    List<CartItem>? cartItems,
    double? subtotal,
    double? deliveryFee,
    double? discount,
    double? tax,
    double? total,
    String? status,
    AddressModel? deliveryAddress,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? estimatedDelivery,
    String? paymentPhone,
    String? cardLast4,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      cartItems: cartItems ?? this.cartItems,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
      paymentPhone: paymentPhone ?? this.paymentPhone,
      cardLast4: cardLast4 ?? this.cardLast4,
    );
  }

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'cartItems': cartItems.map((item) {
          return {
            'id': item.id,
            'productId': item.productId,
            'name': item.name,
            'image': item.image,
            'price': item.price,
            'quantity': item.quantity,
            'size': item.size,
            'color': item.color,
          };
        }).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'discount': discount,
        'tax': tax,
        'total': total,
        'status': status,
        'deliveryAddress': deliveryAddress.toJson(),
        'paymentMethod': paymentMethod,
        'createdAt': createdAt.toIso8601String(),
        'estimatedDelivery': estimatedDelivery.toIso8601String(),
        'paymentPhone': paymentPhone,
        'cardLast4': cardLast4,
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderId: json['orderId'] as String,
      cartItems: (json['cartItems'] as List<dynamic>).map((item) {
        return CartItem(
          id: item['id'] as String,
          productId: item['productId'] as String,
          name: item['name'] as String,
          image: item['image'] as String,
          price: (item['price'] as num).toDouble(),
          quantity: item['quantity'] as int,
          size: item['size'] as String?,
          color: item['color'] as String?,
        );
      }).toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      status: json['status'] as String,
      deliveryAddress: AddressModel.fromJson(
          json['deliveryAddress'] as Map<String, dynamic>),
      paymentMethod: json['paymentMethod'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      estimatedDelivery: DateTime.parse(json['estimatedDelivery'] as String),
      paymentPhone: json['paymentPhone'] as String?,
      cardLast4: json['cardLast4'] as String?,
    );
  }
}
