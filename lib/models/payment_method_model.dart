// Never persist a full PAN or CVV — see PaymentProvider.addPaymentMethod().
// Only the last 4 digits are kept locally for display; a real integration
// must tokenize the card via a PCI-compliant provider (Stripe, M-Pesa) and
// store only the resulting token here.
class PaymentMethodModel {
  final String id;
  final String type; // mpesa, airtel, card, wallet, cod
  final String? phone; // For M-Pesa, Airtel
  final String? cardLast4;
  final String? cardholderName;
  final String? expiryDate; // MM/YY format
  final bool isDefault;
  final DateTime createdAt;

  PaymentMethodModel({
    required this.id,
    required this.type,
    this.phone,
    this.cardLast4,
    this.cardholderName,
    this.expiryDate,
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
        if (cardLast4 != null && cardLast4!.isNotEmpty) {
          return '**** **** **** $cardLast4';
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
    String? cardLast4,
    String? cardholderName,
    String? expiryDate,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      type: type ?? this.type,
      phone: phone ?? this.phone,
      cardLast4: cardLast4 ?? this.cardLast4,
      cardholderName: cardholderName ?? this.cardholderName,
      expiryDate: expiryDate ?? this.expiryDate,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'phone': phone,
        'cardLast4': cardLast4,
        'cardholderName': cardholderName,
        'expiryDate': expiryDate,
        'isDefault': isDefault,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as String,
      type: json['type'] as String,
      phone: json['phone'] as String?,
      cardLast4: json['cardLast4'] as String?,
      cardholderName: json['cardholderName'] as String?,
      expiryDate: json['expiryDate'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
