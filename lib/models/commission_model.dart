enum CommissionStatus { pending, processed, paid, cancelled }

class CommissionModel {
  final String id;
  final String sellerId;
  final String orderId;
  final double orderAmount;
  final double commissionRate; // percentage
  final double commissionAmount;
  final double discountAmount;
  final double netAmount; // amount seller receives
  final CommissionStatus status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final String? payoutId;
  final String? paymentMethod; // mpesa, bank_transfer, etc
  final String? notes;

  CommissionModel({
    required this.id,
    required this.sellerId,
    required this.orderId,
    required this.orderAmount,
    required this.commissionRate,
    required this.commissionAmount,
    required this.discountAmount,
    required this.netAmount,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.payoutId,
    this.paymentMethod,
    this.notes,
  });

  CommissionModel copyWith({
    String? id,
    String? sellerId,
    String? orderId,
    double? orderAmount,
    double? commissionRate,
    double? commissionAmount,
    double? discountAmount,
    double? netAmount,
    CommissionStatus? status,
    DateTime? createdAt,
    DateTime? paidAt,
    String? payoutId,
    String? paymentMethod,
    String? notes,
  }) {
    return CommissionModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      orderId: orderId ?? this.orderId,
      orderAmount: orderAmount ?? this.orderAmount,
      commissionRate: commissionRate ?? this.commissionRate,
      commissionAmount: commissionAmount ?? this.commissionAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      netAmount: netAmount ?? this.netAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      payoutId: payoutId ?? this.payoutId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
    );
  }

  bool get isPaid => status == CommissionStatus.paid;
  bool get isPending => status == CommissionStatus.pending;
  bool get isProcessed => status == CommissionStatus.processed;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sellerId': sellerId,
        'orderId': orderId,
        'orderAmount': orderAmount,
        'commissionRate': commissionRate,
        'commissionAmount': commissionAmount,
        'discountAmount': discountAmount,
        'netAmount': netAmount,
        'status': status.toString().split('.').last,
        'createdAt': createdAt.toIso8601String(),
        'paidAt': paidAt?.toIso8601String(),
        'payoutId': payoutId,
        'paymentMethod': paymentMethod,
        'notes': notes,
      };

  factory CommissionModel.fromJson(Map<String, dynamic> json) {
    return CommissionModel(
      id: json['id'] as String,
      sellerId: json['sellerId'] as String,
      orderId: json['orderId'] as String,
      orderAmount: (json['orderAmount'] as num).toDouble(),
      commissionRate: (json['commissionRate'] as num).toDouble(),
      commissionAmount: (json['commissionAmount'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      netAmount: (json['netAmount'] as num).toDouble(),
      status: CommissionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == (json['status'] as String),
        orElse: () => CommissionStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'] as String)
          : null,
      payoutId: json['payoutId'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

class CommissionStatementModel {
  final String id;
  final String sellerId;
  final DateTime periodStart;
  final DateTime periodEnd;
  final double totalSales;
  final double totalCommission;
  final double totalDiscount;
  final double netEarnings;
  final int totalOrders;
  final List<CommissionModel> commissions;
  final DateTime generatedAt;

  CommissionStatementModel({
    required this.id,
    required this.sellerId,
    required this.periodStart,
    required this.periodEnd,
    required this.totalSales,
    required this.totalCommission,
    required this.totalDiscount,
    required this.netEarnings,
    required this.totalOrders,
    required this.commissions,
    required this.generatedAt,
  });

  CommissionStatementModel copyWith({
    String? id,
    String? sellerId,
    DateTime? periodStart,
    DateTime? periodEnd,
    double? totalSales,
    double? totalCommission,
    double? totalDiscount,
    double? netEarnings,
    int? totalOrders,
    List<CommissionModel>? commissions,
    DateTime? generatedAt,
  }) {
    return CommissionStatementModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      totalSales: totalSales ?? this.totalSales,
      totalCommission: totalCommission ?? this.totalCommission,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      netEarnings: netEarnings ?? this.netEarnings,
      totalOrders: totalOrders ?? this.totalOrders,
      commissions: commissions ?? this.commissions,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sellerId': sellerId,
        'periodStart': periodStart.toIso8601String(),
        'periodEnd': periodEnd.toIso8601String(),
        'totalSales': totalSales,
        'totalCommission': totalCommission,
        'totalDiscount': totalDiscount,
        'netEarnings': netEarnings,
        'totalOrders': totalOrders,
        'commissions': commissions.map((c) => c.toJson()).toList(),
        'generatedAt': generatedAt.toIso8601String(),
      };

  factory CommissionStatementModel.fromJson(Map<String, dynamic> json) {
    return CommissionStatementModel(
      id: json['id'] as String,
      sellerId: json['sellerId'] as String,
      periodStart: DateTime.parse(json['periodStart'] as String),
      periodEnd: DateTime.parse(json['periodEnd'] as String),
      totalSales: (json['totalSales'] as num).toDouble(),
      totalCommission: (json['totalCommission'] as num).toDouble(),
      totalDiscount: (json['totalDiscount'] as num).toDouble(),
      netEarnings: (json['netEarnings'] as num).toDouble(),
      totalOrders: json['totalOrders'] as int,
      commissions: (json['commissions'] as List?)
              ?.map((c) => CommissionModel.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );
  }
}
