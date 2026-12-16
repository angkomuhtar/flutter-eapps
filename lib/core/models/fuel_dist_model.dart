double? _toDouble(dynamic v) => (v as num?)?.toDouble();

class FuelSessionModel {
  final int id;
  final String status;
  final String shift;
  final FuelTruckModel fuelTruck;
  final FlowmeterModel flowmeter;
  final FuelmanModel fuelman;
  final FuelDriverModel driver;
  final DateTime openedAt;
  final double openingMeter;
  final double openingGapLiters;
  final DateTime? closedAt;
  final double? closingMeter;
  final double? closingGapLiters;
  final double stock_liters;
  final dynamic closedBy;
  final List<FuelIssueModel> issues;
  final FuelIssueSummaryModel issueSummary;

  FuelSessionModel({
    required this.id,
    required this.status,
    required this.shift,
    required this.fuelTruck,
    required this.flowmeter,
    required this.fuelman,
    required this.driver,
    required this.openedAt,
    required this.openingMeter,
    required this.openingGapLiters,
    this.closedAt,
    this.closingMeter,
    this.closingGapLiters,
    this.closedBy,
    required this.stock_liters,
    required this.issues,
    required this.issueSummary,
  });

  bool get isOpen => status == 'open';

  factory FuelSessionModel.fromJson(Map<String, dynamic> json) {
    return FuelSessionModel(
      id: json['id'],
      status: json['status'],
      shift: json['shift'],
      fuelTruck: FuelTruckModel.fromJson(json['fuel_truck']),
      flowmeter: FlowmeterModel.fromJson(json['flowmeter']),
      fuelman: FuelmanModel.fromJson(json['fuelman']),
      driver: FuelDriverModel.fromJson(json['driver']),
      openedAt: DateTime.parse(json['opened_at']),
      openingMeter: _toDouble(json['opening_meter']) ?? 0,
      openingGapLiters: _toDouble(json['opening_gap_liters']) ?? 0,
      closedAt: json['closed_at'] != null
          ? DateTime.parse(json['closed_at'])
          : null,
      closingMeter: _toDouble(json['closing_meter']),
      closingGapLiters: _toDouble(json['closing_gap_liters']),
      stock_liters: (json['stock_liters'] as num).toDouble(),
      closedBy: json['closed_by'],
      issues: (json['issues'] as List<dynamic>? ?? [])
          .map((e) => FuelIssueModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      issueSummary: FuelIssueSummaryModel.fromJson(json['issue_summary']),
    );
  }
}

class FuelTruckModel {
  final int id;
  final String code;
  final String name;
  final int? capacityLiters;
  final LocationModel? location;
  final FlowmeterModel? flowmeter;

  FuelTruckModel({
    required this.id,
    required this.code,
    required this.name,
    this.capacityLiters,
    this.location,
    this.flowmeter,
  });

  factory FuelTruckModel.fromJson(Map<String, dynamic> json) {
    return FuelTruckModel(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      capacityLiters: json['capacity_liters'],
      location: json['location'] == null
          ? null
          : LocationModel.fromJson(json['location']),
      flowmeter: json['flowmeter'] == null
          ? null
          : FlowmeterModel.fromJson(json['flowmeter']),
    );
  }
}

class FlowmeterModel {
  final int id;
  final String code;
  final num? current_reading;

  FlowmeterModel({required this.id, required this.code, this.current_reading});

  factory FlowmeterModel.fromJson(Map<String, dynamic> json) {
    return FlowmeterModel(
      id: json['id'],
      code: json['code'],
      current_reading: json['current_reading'],
    );
  }
}

class FuelmanModel {
  final int id;
  final String name;

  FuelmanModel({required this.id, required this.name});

  factory FuelmanModel.fromJson(Map<String, dynamic> json) {
    return FuelmanModel(id: json['id'], name: json['name']);
  }
}

class FuelDriverModel {
  final int hrmUserId;
  final String name;

  FuelDriverModel({required this.hrmUserId, required this.name});

  factory FuelDriverModel.fromJson(Map<String, dynamic> json) {
    return FuelDriverModel(hrmUserId: json['hrm_user_id'], name: json['name']);
  }
}

class FuelIssueSummaryModel {
  final int count;
  final double totalLiters;

  FuelIssueSummaryModel({required this.count, required this.totalLiters});

  factory FuelIssueSummaryModel.fromJson(Map<String, dynamic> json) {
    return FuelIssueSummaryModel(
      count: json['count'],
      totalLiters: _toDouble(json['total_liters']) ?? 0,
    );
  }
}

class FuelIssueModel {
  final int id;
  final DateTime transactedAt;
  final String shift;
  final double liters;
  final double? hourMeter;
  final String recipientType;
  final FuelRecipientModel recipient;
  final String? budgetStatus;
  final String? outOfBudgetNote;
  final String? notes;
  final String status;
  final String? voidReason;

  FuelIssueModel({
    required this.id,
    required this.transactedAt,
    required this.shift,
    required this.liters,
    this.hourMeter,
    required this.recipientType,
    required this.recipient,
    this.budgetStatus,
    this.outOfBudgetNote,
    this.notes,
    required this.status,
    this.voidReason,
  });

  bool get isVoid => status == 'void';
  bool get isOutOfBudget => budgetStatus == 'out_of_budget';

  factory FuelIssueModel.fromJson(Map<String, dynamic> json) {
    return FuelIssueModel(
      id: json['id'],
      transactedAt: DateTime.parse(json['transacted_at']),
      shift: json['shift'],
      liters: _toDouble(json['liters']) ?? 0,
      hourMeter: _toDouble(json['hour_meter']),
      recipientType: json['recipient_type'],
      recipient: FuelRecipientModel.fromJson(json['recipient'] ?? {}),
      budgetStatus: json['budget_status'],
      outOfBudgetNote: json['out_of_budget_note'],
      notes: json['notes'],
      status: json['status'],
      voidReason: json['void_reason'],
    );
  }
}

/// asset: id+code, subcont: id+code+company, others: note.
class FuelRecipientModel {
  final int? id;
  final String? code;
  final String? company;
  final String? note;

  FuelRecipientModel({this.id, this.code, this.company, this.note});

  String get label => code ?? company ?? note ?? '-';

  factory FuelRecipientModel.fromJson(Map<String, dynamic> json) {
    return FuelRecipientModel(
      id: json['id'],
      code: json['code'],
      company: json['company'],
      note: json['note'],
    );
  }
}

class LocationModel {
  final int id;
  final String code;
  final String name;
  LocationModel({required this.id, required this.code, required this.name});
  factory LocationModel.fromJson(Map<String, dynamic> json) =>
      LocationModel(id: json['id'], code: json['code'], name: json['name']);
}
