class PaymentMethodModel {
  final String id;
  final String type; // mpesa, airtel, card, wallet, cod
  final String? phone; // For M-Pesa, Airtel
  final String? cardNumber;
  final String? cardholderName;
  final String? expiryDate; // MM/YY format
  final String? cvv;
  final bool isDefault;
  final DateTime createdAt;

  PaymentMethodModel({
    required this.id,
    required this.type,
    this.phone,
    this.cardNumber,
    this.cardholderName,
    this.expiryDate,
    this.cvv,
    this.isDefault = false,
    required this.createdAt,
  });

  // For display purposes: show last 4 digits or phone
  String get displayValue {
    switch (type) {
      case 'mpesa':
      case 'airtel':
        return phone ?? 'Unknown';
      case 'card':
        if (cardNumber != null && cardNumber!.length >= 4) {
          return '**** **** **** ${cardNumber!.substring(cardNumber!.length - 4)}';
        }
        return 'Card';
      case 'wallet':
        return 'Afri Wallet';
      case 'cod':
        return 'Cash on Delivery';
      default:
        return 'Unknown';
    }
  }

  PaymentMethodModel copyWith({
    String? id,
    String? type,
    String? phone,
    String? cardNumber,
    String? cardholderName,
    String? expiryDate,
    String? cvv,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      type: type ?? this.type,
      phone: phone ?? this.phone,
      cardNumber: cardNumber ?? this.cardNumber,
      cardholderName: cardholderName ?? this.cardholderName,
      expiryDate: expiryDate ?? this.expiryDate,
      cvv: cvv ?? this.cvv,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'phone': phone,
        'cardNumber': cardNumber,
        'cardholderName': cardholderName,
        'expiryDate': expiryDate,
        'cvv': cvv,
        'isDefault': isDefault,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as String,
      type: json['type'] as String,
      phone: json['phone'] as String?,
      cardNumber: json['cardNumber'] as String?,
      cardholderName: json['cardholderName'] as String?,
      expiryDate: json['expiryDate'] as String?,
      cvv: json['cvv'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
