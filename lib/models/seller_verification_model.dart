enum VerificationStatus { pending, inReview, approved, rejected }

class SellerVerificationModel {
  final String id;
  final String sellerId;
  final String businessName;
  final String businessRegistration;
  final String taxIdentificationNumber;
  final String businessAddress;
  final String businessPhone;
  final String ownerName;
  final String ownerIdNumber;
  final String ownerIdType; // national_id, passport, etc
  final List<String> businessDocuments; // URLs
  final List<String> ownerDocuments; // URLs
  final VerificationStatus status;
  final DateTime submittedAt;
  final DateTime? verifiedAt;
  final String? rejectionReason;
  final String? verifierNotes;
  final String? bankAccountNumber;
  final String? bankAccountName;
  final String? bankCode;

  SellerVerificationModel({
    required this.id,
    required this.sellerId,
    required this.businessName,
    required this.businessRegistration,
    required this.taxIdentificationNumber,
    required this.businessAddress,
    required this.businessPhone,
    required this.ownerName,
    required this.ownerIdNumber,
    required this.ownerIdType,
    required this.businessDocuments,
    required this.ownerDocuments,
    required this.status,
    required this.submittedAt,
    this.verifiedAt,
    this.rejectionReason,
    this.verifierNotes,
    this.bankAccountNumber,
    this.bankAccountName,
    this.bankCode,
  });

  SellerVerificationModel copyWith({
    String? id,
    String? sellerId,
    String? businessName,
    String? businessRegistration,
    String? taxIdentificationNumber,
    String? businessAddress,
    String? businessPhone,
    String? ownerName,
    String? ownerIdNumber,
    String? ownerIdType,
    List<String>? businessDocuments,
    List<String>? ownerDocuments,
    VerificationStatus? status,
    DateTime? submittedAt,
    DateTime? verifiedAt,
    String? rejectionReason,
    String? verifierNotes,
    String? bankAccountNumber,
    String? bankAccountName,
    String? bankCode,
  }) {
    return SellerVerificationModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      businessName: businessName ?? this.businessName,
      businessRegistration: businessRegistration ?? this.businessRegistration,
      taxIdentificationNumber:
          taxIdentificationNumber ?? this.taxIdentificationNumber,
      businessAddress: businessAddress ?? this.businessAddress,
      businessPhone: businessPhone ?? this.businessPhone,
      ownerName: ownerName ?? this.ownerName,
      ownerIdNumber: ownerIdNumber ?? this.ownerIdNumber,
      ownerIdType: ownerIdType ?? this.ownerIdType,
      businessDocuments: businessDocuments ?? this.businessDocuments,
      ownerDocuments: ownerDocuments ?? this.ownerDocuments,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      verifierNotes: verifierNotes ?? this.verifierNotes,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankCode: bankCode ?? this.bankCode,
    );
  }

  bool get isApproved => status == VerificationStatus.approved;
  bool get isPending => status == VerificationStatus.pending;
  bool get isRejected => status == VerificationStatus.rejected;
  bool get isInReview => status == VerificationStatus.inReview;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sellerId': sellerId,
        'businessName': businessName,
        'businessRegistration': businessRegistration,
        'taxIdentificationNumber': taxIdentificationNumber,
        'businessAddress': businessAddress,
        'businessPhone': businessPhone,
        'ownerName': ownerName,
        'ownerIdNumber': ownerIdNumber,
        'ownerIdType': ownerIdType,
        'businessDocuments': businessDocuments,
        'ownerDocuments': ownerDocuments,
        'status': status.toString().split('.').last,
        'submittedAt': submittedAt.toIso8601String(),
        'verifiedAt': verifiedAt?.toIso8601String(),
        'rejectionReason': rejectionReason,
        'verifierNotes': verifierNotes,
        'bankAccountNumber': bankAccountNumber,
        'bankAccountName': bankAccountName,
        'bankCode': bankCode,
      };

  factory SellerVerificationModel.fromJson(Map<String, dynamic> json) {
    return SellerVerificationModel(
      id: json['id'] as String,
      sellerId: json['sellerId'] as String,
      businessName: json['businessName'] as String,
      businessRegistration: json['businessRegistration'] as String,
      taxIdentificationNumber: json['taxIdentificationNumber'] as String,
      businessAddress: json['businessAddress'] as String,
      businessPhone: json['businessPhone'] as String,
      ownerName: json['ownerName'] as String,
      ownerIdNumber: json['ownerIdNumber'] as String,
      ownerIdType: json['ownerIdType'] as String,
      businessDocuments:
          List<String>.from(json['businessDocuments'] as List? ?? []),
      ownerDocuments: List<String>.from(json['ownerDocuments'] as List? ?? []),
      status: VerificationStatus.values.firstWhere(
        (e) => e.toString().split('.').last == (json['status'] as String),
        orElse: () => VerificationStatus.pending,
      ),
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'] as String)
          : null,
      rejectionReason: json['rejectionReason'] as String?,
      verifierNotes: json['verifierNotes'] as String?,
      bankAccountNumber: json['bankAccountNumber'] as String?,
      bankAccountName: json['bankAccountName'] as String?,
      bankCode: json['bankCode'] as String?,
    );
  }
}
