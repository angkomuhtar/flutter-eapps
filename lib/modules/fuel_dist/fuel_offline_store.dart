import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class FuelOfflineItem {
  final String uuid;
  final int sessionId;
  final Map<String, dynamic> payload;
  final String label;
  final DateTime createdAt;
  final String? error;

  const FuelOfflineItem({
    required this.uuid,
    required this.sessionId,
    required this.payload,
    required this.label,
    required this.createdAt,
    this.error,
  });

  double get liters => double.tryParse('${payload['liters']}') ?? 0;

  Map<String, dynamic> toJson() => {
    'uuid': uuid,
    'session_id': sessionId,
    'payload': payload,
    'label': label,
    'created_at': createdAt.toIso8601String(),
    'error': error,
  };

  factory FuelOfflineItem.fromJson(Map<String, dynamic> json) {
    return FuelOfflineItem(
      uuid: json['uuid'],
      sessionId: json['session_id'],
      payload: Map<String, dynamic>.from(json['payload']),
      label: json['label'] ?? '-',
      createdAt: DateTime.parse(json['created_at']),
      error: json['error'],
    );
  }

  FuelOfflineItem withError(String value) => FuelOfflineItem(
    uuid: uuid,
    sessionId: sessionId,
    payload: payload,
    label: label,
    createdAt: createdAt,
    error: value,
  );
}

class FuelOfflineStore {
  static const _pendingKey = 'fuel_dist_pending';
  static const _failedKey = 'fuel_dist_failed';

  FuelOfflineStore(this._prefs);

  final SharedPreferences _prefs;

  String newUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((e) => e.toRadixString(16).padLeft(2, '0')).join();
    final uuid =
        '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
    assert(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(uuid),
    );
    return uuid;
  }

  List<FuelOfflineItem> get pending => _readItems(_pendingKey);
  List<FuelOfflineItem> get failed => _readItems(_failedKey);

  Future<void> addPending(FuelOfflineItem item) async {
    await _writeItems(_pendingKey, [...pending, item]);
  }

  Future<void> setPending(List<FuelOfflineItem> items) =>
      _writeItems(_pendingKey, items);

  Future<void> addFailed(FuelOfflineItem item) async {
    await _writeItems(_failedKey, [...failed, item]);
  }

  Future<void> removeFailed(String uuid) => _writeItems(
    _failedKey,
    failed.where((item) => item.uuid != uuid).toList(),
  );

  Future<void> writeCache(String key, dynamic value) =>
      _prefs.setString('fuel_cache_$key', jsonEncode(value));

  dynamic readCache(String key) {
    final value = _prefs.getString('fuel_cache_$key');
    return value == null ? null : jsonDecode(value);
  }

  Future<void> removeCache(String key) => _prefs.remove('fuel_cache_$key');

  Future<void> removeCacheByPrefix(String prefix) async {
    for (final key in _prefs.getKeys().where(
      (k) => k.startsWith('fuel_cache_$prefix'),
    )) {
      await _prefs.remove(key);
    }
  }

  List<FuelOfflineItem> _readItems(String key) {
    final value = _prefs.getString(key);
    if (value == null) return [];
    return (jsonDecode(value) as List)
        .map((e) => FuelOfflineItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _writeItems(String key, List<FuelOfflineItem> items) =>
      _prefs.setString(key, jsonEncode(items.map((e) => e.toJson()).toList()));
}
