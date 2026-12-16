class AssetModel {
  final int id;
  final String codeSystem;
  final String codeUnit;
  final double? currentHourMeter;
  final DateTime? hmUpdatedAt;
  final AssetOptionModel assetType;
  final AssetLocationModel location;
  final AssetOptionModel? brand;
  final AssetOptionModel? model;
  final bool? is_budget;

  const AssetModel({
    required this.id,
    required this.codeSystem,
    required this.codeUnit,
    this.currentHourMeter,
    this.hmUpdatedAt,
    required this.assetType,
    required this.location,
    this.brand,
    this.model,
    this.is_budget,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'],
      codeSystem: json['code_system'],
      codeUnit: json['code_unit'],
      currentHourMeter: json['current_hour_meter'] != null
          ? double.tryParse(json['current_hour_meter'])
          : 0,
      hmUpdatedAt: json['hm_updated_at'] == null
          ? null
          : DateTime.parse(json['hm_updated_at']),
      assetType: AssetOptionModel.fromJson(json['asset_type']),
      location: AssetLocationModel.fromJson(json['location']),
      brand: json['brand'] != null
          ? AssetOptionModel.fromJson(json['brand'])
          : null,
      model: json['model'] != null
          ? AssetOptionModel.fromJson(json['model'])
          : null,
      is_budget: json['is_budget'],
    );
  }
}

class AssetOptionModel {
  final int id;
  final String name;

  const AssetOptionModel({required this.id, required this.name});

  factory AssetOptionModel.fromJson(Map<String, dynamic> json) {
    return AssetOptionModel(id: json['id'], name: json['name']);
  }
}

class AssetLocationModel {
  final int id;
  final String name;
  final String code;

  const AssetLocationModel({
    required this.id,
    required this.name,
    required this.code,
  });

  factory AssetLocationModel.fromJson(Map<String, dynamic> json) {
    return AssetLocationModel(
      id: json['id'],
      name: json['name'],
      code: json['code'],
    );
  }
}

class FuelBudgetModel {
  final int id;
  final String period;
  final int location_id;
  final String status;
  final String notes;

  const FuelBudgetModel({
    required this.id,
    required this.period,
    required this.location_id,
    required this.status,
    required this.notes,
  });

  factory FuelBudgetModel.fromJson(Map<String, dynamic> json) {
    return FuelBudgetModel(
      id: json['id'],
      period: json['period'],
      location_id: json['location_id'],
      status: json['status'],
      notes: json['notes'],
    );
  }
}

class SubContModel {
  final int id;
  final String code;
  final String name;

  const SubContModel({
    required this.id,
    required this.code,
    required this.name,
  });

  factory SubContModel.fromJson(Map<String, dynamic> json) {
    return SubContModel(id: json['id'], code: json['code'], name: json['name']);
  }
}

class SubContUnitModel {
  final int id;
  final String hull_number;
  final String model;
  final int companyId;

  const SubContUnitModel({
    required this.id,
    required this.hull_number,
    required this.model,
    required this.companyId,
  });

  factory SubContUnitModel.fromJson(Map<String, dynamic> json) {
    return SubContUnitModel(
      id: json['id'],
      hull_number: json['hull_number'],
      model: json['model'],
      companyId: json['company']['id'],
    );
  }
}
