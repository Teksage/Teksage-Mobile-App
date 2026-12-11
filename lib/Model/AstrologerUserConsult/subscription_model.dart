class SubscriptionPlanModel {
  final String planName;
  final double localPlanPrice;
  final DateTime createdAt;
  final String status;
  final List<int> services;
  final String durationUnit;
  final int planId;
  final double foreignPlanPrice;
  final DateTime updatedAt;
  final String serviceType;
  final int durationValue;
  final double cgstPercentage;
  final double cgstAmount;
  final double sgstPercentage;
  final double sgstAmount;
  final double localTotalAmount;
  final double foreignTotalAmount;
  final String os;

  SubscriptionPlanModel({
    required this.planName,
    required this.localPlanPrice,
    required this.createdAt,
    required this.status,
    required this.services,
    required this.durationUnit,
    required this.planId,
    required this.foreignPlanPrice,
    required this.updatedAt,
    required this.serviceType,
    required this.durationValue,
    required this.cgstPercentage,
    required this.cgstAmount,
    required this.sgstPercentage,
    required this.sgstAmount,
    required this.localTotalAmount,
    required this.foreignTotalAmount,
    required this.os,
  });

  static List<int> _parseServices(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => int.tryParse('$e') ?? 0).where((e) => e > 0).toList();
    }
    // Family plan rows were stored as JSON `{}` — List.from(map) crashes the whole catalog.
    return const [];
  }

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      planName: json['plan_name'] ?? '',
      localPlanPrice: (json['local_plan_price'] ?? 0).toDouble(),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      status: json['status'] ?? '',
      services: _parseServices(json['plan_services']),
      durationUnit: json['tenure_count'] ?? '',
      planId: json['plan_id'] ?? 0,
      foreignPlanPrice: (json['foreign_plan_price'] ?? 0).toDouble(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      serviceType: json['plan_type'] ?? '',
      durationValue: json['tenure_value'] ?? 0,
      cgstPercentage: (json['cgst_percentage'] ?? 0).toDouble(),
      cgstAmount: (json['cgst'] ?? 0).toDouble(),
      sgstPercentage: (json['sgst_percentage'] ?? 0).toDouble(),
      sgstAmount: (json['sgst'] ?? 0).toDouble(),
      localTotalAmount: (json['local_total_amount'] ?? 0).toDouble(),
      foreignTotalAmount: (json['foreign_total_amount'] ?? 0).toDouble(),
      os: json['os_type'] ?? '',
    );
  }

  SubscriptionPlanModel copyWith({
    double? localPlanPrice,
    double? foreignPlanPrice,
    double? localTotalAmount,
    double? foreignTotalAmount,
    double? cgstAmount,
    double? sgstAmount,
  }) {
    return SubscriptionPlanModel(
      planName: planName,
      localPlanPrice: localPlanPrice ?? this.localPlanPrice,
      createdAt: createdAt,
      status: status,
      services: services,
      durationUnit: durationUnit,
      planId: planId,
      foreignPlanPrice: foreignPlanPrice ?? this.foreignPlanPrice,
      updatedAt: updatedAt,
      serviceType: serviceType,
      durationValue: durationValue,
      cgstPercentage: cgstPercentage,
      cgstAmount: cgstAmount ?? this.cgstAmount,
      sgstPercentage: sgstPercentage,
      sgstAmount: sgstAmount ?? this.sgstAmount,
      localTotalAmount: localTotalAmount ?? this.localTotalAmount,
      foreignTotalAmount: foreignTotalAmount ?? this.foreignTotalAmount,
      os: os,
    );
  }
}
