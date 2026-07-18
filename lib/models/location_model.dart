class LocationModel {
  final String id;
  final String name;
  final String country;
  final double shippingCost;
  final double taxRate; // as a percentage (e.g., 16 for 16%)
  final int deliveryDaysMin;
  final int deliveryDaysMax;

  LocationModel({
    required this.id,
    required this.name,
    required this.country,
    required this.shippingCost,
    required this.taxRate,
    required this.deliveryDaysMin,
    required this.deliveryDaysMax,
  });

  double calculateTax(double subtotal) => subtotal * (taxRate / 100);

  String get deliveryEstimate => deliveryDaysMin == deliveryDaysMax
      ? '$deliveryDaysMin business days'
      : '$deliveryDaysMin-$deliveryDaysMax business days';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'shippingCost': shippingCost,
        'taxRate': taxRate,
        'deliveryDaysMin': deliveryDaysMin,
        'deliveryDaysMax': deliveryDaysMax,
      };

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'] as String,
      name: json['name'] as String,
      country: json['country'] as String,
      shippingCost: (json['shippingCost'] as num).toDouble(),
      taxRate: (json['taxRate'] as num).toDouble(),
      deliveryDaysMin: json['deliveryDaysMin'] as int,
      deliveryDaysMax: json['deliveryDaysMax'] as int,
    );
  }
}

// Demo locations with realistic Kenyan data
final List<LocationModel> demoLocations = [
  LocationModel(
    id: 'nairobi',
    name: 'Nairobi',
    country: 'Kenya',
    shippingCost: 200,
    taxRate: 16,
    deliveryDaysMin: 1,
    deliveryDaysMax: 2,
  ),
  LocationModel(
    id: 'mombasa',
    name: 'Mombasa',
    country: 'Kenya',
    shippingCost: 350,
    taxRate: 16,
    deliveryDaysMin: 2,
    deliveryDaysMax: 3,
  ),
  LocationModel(
    id: 'kisumu',
    name: 'Kisumu',
    country: 'Kenya',
    shippingCost: 400,
    taxRate: 16,
    deliveryDaysMin: 3,
    deliveryDaysMax: 5,
  ),
  LocationModel(
    id: 'nakuru',
    name: 'Nakuru',
    country: 'Kenya',
    shippingCost: 300,
    taxRate: 16,
    deliveryDaysMin: 2,
    deliveryDaysMax: 3,
  ),
  LocationModel(
    id: 'eldoret',
    name: 'Eldoret',
    country: 'Kenya',
    shippingCost: 350,
    taxRate: 16,
    deliveryDaysMin: 2,
    deliveryDaysMax: 4,
  ),
  LocationModel(
    id: 'kigali',
    name: 'Kigali',
    country: 'Rwanda',
    shippingCost: 500,
    taxRate: 18,
    deliveryDaysMin: 5,
    deliveryDaysMax: 7,
  ),
  LocationModel(
    id: 'dar_es_salaam',
    name: 'Dar es Salaam',
    country: 'Tanzania',
    shippingCost: 450,
    taxRate: 18,
    deliveryDaysMin: 4,
    deliveryDaysMax: 6,
  ),
];
