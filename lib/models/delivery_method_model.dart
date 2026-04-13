class DeliveryMethodModel {
  final String id;
  final String name; // Standard, Express, Boda Same-Day, Store Pickup
  final double costKES;
  final double costUGX;
  final double costTZS;
  final int estimatedDays; // 0 for same-day, 1 for next day, etc.
  final String description;
  final String icon; // emoji or icon name

  DeliveryMethodModel({
    required this.id,
    required this.name,
    required this.costKES,
    required this.costUGX,
    required this.costTZS,
    required this.estimatedDays,
    required this.description,
    required this.icon,
  });

  // Get cost based on currency code
  double getCost(String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'KES':
        return costKES;
      case 'UGX':
        return costUGX;
      case 'TZS':
        return costTZS;
      default:
        return costKES;
    }
  }

  @override
  String toString() => name;
}

// Predefined delivery methods
final deliveryMethods = [
  DeliveryMethodModel(
    id: 'standard',
    name: 'Standard Delivery',
    costKES: 150.0,
    costUGX: 5000.0,
    costTZS: 400.0,
    estimatedDays: 3,
    description: '2–4 business days',
    icon: '🚚',
  ),
  DeliveryMethodModel(
    id: 'express',
    name: 'Express Delivery',
    costKES: 350.0,
    costUGX: 11000.0,
    costTZS: 900.0,
    estimatedDays: 1,
    description: 'Next business day',
    icon: '⚡',
  ),
  DeliveryMethodModel(
    id: 'boda',
    name: 'Boda Same-Day',
    costKES: 200.0,
    costUGX: 6500.0,
    costTZS: 500.0,
    estimatedDays: 0,
    description: 'Same day delivery (Kenya urban areas)',
    icon: '🏍️',
  ),
  DeliveryMethodModel(
    id: 'pickup',
    name: 'Store Pickup',
    costKES: 0.0,
    costUGX: 0.0,
    costTZS: 0.0,
    estimatedDays: 0,
    description: 'Free pickup at store',
    icon: '🏪',
  ),
];
