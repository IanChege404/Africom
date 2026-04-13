class AddressModel {
  final String id;
  final String fullName;
  final String phone;
  final String country;
  final String region; // Kenya county, Uganda district, Tanzania region
  final String town;
  final String street;
  final String? landmark;
  final bool isDefault;
  final DateTime createdAt;

  AddressModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.country,
    required this.region,
    required this.town,
    required this.street,
    this.landmark,
    this.isDefault = false,
    required this.createdAt,
  });

  AddressModel copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? country,
    String? region,
    String? town,
    String? street,
    String? landmark,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return AddressModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      country: country ?? this.country,
      region: region ?? this.region,
      town: town ?? this.town,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Convert to JSON for SharedPreferences storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        'country': country,
        'region': region,
        'town': town,
        'street': street,
        'landmark': landmark,
        'isDefault': isDefault,
        'createdAt': createdAt.toIso8601String(),
      };

  // Create from JSON
  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      country: json['country'] as String,
      region: json['region'] as String,
      town: json['town'] as String,
      street: json['street'] as String,
      landmark: json['landmark'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  String toString() {
    return '$street, $town, $region, $country';
  }
}
