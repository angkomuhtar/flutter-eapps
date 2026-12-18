import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/dio/dio_factory.dart';
import 'package:flutter_eapps/core/dio/dio_provider.dart';
import 'package:flutter_eapps/core/models/asset_model.dart';
import 'package:flutter_eapps/core/models/fuel_dist_model.dart';
import 'package:flutter_eapps/core/models/hazard_model.dart';
import 'package:flutter_eapps/core/utils/app.dart';
import 'package:flutter_eapps/core/storages/shared_prefs_provider.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_offline_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fuel_dist_provider.g.dart';

final fuelOfflineStoreProvider = Provider<FuelOfflineStore>((ref) {
  return FuelOfflineStore(ref.read(sharedPrefsProvider));
});

final pendingFuelIssuesProvider = StateProvider<List<FuelOfflineItem>>((ref) {
  return ref.read(fuelOfflineStoreProvider).pending;
});

final failedFuelIssuesProvider = StateProvider<List<FuelOfflineItem>>((ref) {
  return ref.read(fuelOfflineStoreProvider).failed;
});

bool _isNetworkError(DioException error) => switch (error.type) {
  DioExceptionType.connectionError ||
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout => true,
  _ => false,
};

@riverpod
class GetCurrentFuelSession extends _$GetCurrentFuelSession {
  late Dio _dio;

  @override
  Future<FuelSessionModel?> build() async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch();
  }

  Future<FuelSessionModel?> _fetch() async {
    final store = ref.read(fuelOfflineStoreProvider);
    try {
      final res = await _dio.get('fuel/sessions/current');
      final data = res.data['data'];
      if (data == null) {
        await store.removeCache('current_session');
        return null;
      }
      await store.writeCache('current_session', data);
      return FuelSessionModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching current fuel session: $e');

      if (e is DioException && _isNetworkError(e)) {
        final cached = store.readCache('current_session');
        if (cached != null) return FuelSessionModel.fromJson(cached);
      }

      String errorMessage = 'Terjadi kesalahan';
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        errorMessage = getErrorMessage(statusCode ?? 0);
      }
      throw AppException(errorMessage);
    }
  }
}

@riverpod
class GetFuelDriverList extends _$GetFuelDriverList {
  late Dio _dio;

  @override
  Future<List<PICModel>> build({required String searchName}) async {
    _dio = ref.read(dioProvider(ApiType.empapps));
    return _fetch(name: searchName);
  }

  Future<List<PICModel>> _fetch({required String name}) async {
    try {
      final res = await _dio.get(
        '/pic',
        queryParameters: {'name': name, 'position': 'Fuel'},
      );
      final List data = res.data['data'];
      final items = data.map((e) => PICModel.fromJson(e)).toList();
      print('Fetched PIC list: ${items.length} items');
      return items;
    } catch (e) {
      debugPrint('Error fetching PIC details: $e');
      throw Exception('Failed to load PIC details: $e');
    }
  }
}

@riverpod
class GetFuelTruck extends _$GetFuelTruck {
  late Dio _dio;

  @override
  Future<List<FuelTruckModel>> build() async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch();
  }

  Future<List<FuelTruckModel>> _fetch() async {
    try {
      final res = await _dio.get('/fuel/trucks');
      final List data = res.data['data'];
      final items = data.map((e) {
        debugPrint('data :  $e');
        return FuelTruckModel.fromJson(e);
      }).toList();
      return items;
    } catch (e) {
      debugPrint('Error Fetch Truck: $e');
      throw Exception('Failed to load PIC details: $e');
    }
  }
}

@riverpod
class CreateSession extends _$CreateSession {
  late final Dio _dio;

  @override
  FutureOr<void> build() {
    _dio = ref.read(dioProvider(ApiType.plant));
  }

  Future<(bool, String?)> store(Map<String, dynamic> data) async {
    try {
      final image = data['photo'] as File;
      final fileName = image.path.split('/').last;
      final formData = FormData.fromMap({
        ...data,
        'photo': await MultipartFile.fromFile(image.path, filename: fileName),
      });
      await _dio.post('/fuel/sessions', data: formData);
      return (true, null);
    } catch (e) {
      String errorMessage = 'Terjadi kesalahan';
      debugPrint('$e');
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        debugPrint('DioException: ${e.response}, Status code: $statusCode');
        errorMessage = getErrorMessage(statusCode ?? 0);
      }
      return (false, errorMessage);
    }
  }
}

@riverpod
class CloseFuelSession extends _$CloseFuelSession {
  late final Dio _dio;

  @override
  FutureOr<void> build() {
    _dio = ref.read(dioProvider(ApiType.plant));
  }

  Future<(bool, String?)> submit(Map<String, dynamic> data) async {
    try {
      final image = data['photo'] as File;
      final fileName = image.path.split('/').last;
      final formData = FormData.fromMap({
        ...data,
        'photo': await MultipartFile.fromFile(image.path, filename: fileName),
      });
      final path = '/fuel/sessions/${data['id']}/close';
      debugPrint('URL: ${_dio.options.baseUrl}$path');
      await _dio.patch(path, data: formData);
      ref.invalidate(getCurrentFuelSessionProvider);
      return (true, null);
    } catch (e) {
      if (e is DioException) {
        return (false, getErrorMessage(e.response?.statusCode ?? 0));
      }
      return (false, 'Terjadi kesalahan');
    }
  }
}

@riverpod
class FuelIssue extends _$FuelIssue {
  late final Dio _dio;
  bool _syncing = false;

  @override
  FutureOr<void> build() {
    _dio = ref.read(dioProvider(ApiType.plant));
  }

  Future<(bool, String?, bool)> submit(
    Map<String, dynamic> data, {
    required String label,
  }) async {
    final store = ref.read(fuelOfflineStoreProvider);
    final payload = {...data, 'client_uuid': store.newUuid()};
    final item = FuelOfflineItem(
      uuid: payload['client_uuid'],
      sessionId: payload['id'],
      payload: payload,
      label: label,
      createdAt: DateTime.now(),
    );

    try {
      debugPrint('$payload');
      await _dio.post('/fuel/sessions/${item.sessionId}/issue', data: payload);
      return (true, null, false);
    } catch (e) {
      debugPrint('${e}');
      if (e is DioException && e.response?.statusCode == 409) {
        return (true, null, false);
      }
      if (e is DioException && _isNetworkError(e)) {
        await store.addPending(item);
        ref.read(pendingFuelIssuesProvider.notifier).state = store.pending;
        return (true, null, true);
      }

      String errorMessage = 'Terjadi kesalahan';
      if (e is DioException) {
        errorMessage = getErrorMessage(e.response?.statusCode ?? 0);
      }
      return (false, errorMessage, false);
    }
  }

  Future<int> syncPending() async {
    if (_syncing) return 0;
    _syncing = true;

    final store = ref.read(fuelOfflineStoreProvider);
    var synced = 0;

    try {
      for (final item in store.pending) {
        try {
          await _dio.post(
            '/fuel/sessions/${item.sessionId}/issue',
            data: item.payload,
          );
          synced++;
          await _removePending(item.uuid);
        } on DioException catch (e) {
          final status = e.response?.statusCode;
          if (status == 409) {
            synced++;
            await _removePending(item.uuid);
            continue;
          }
          if (_isNetworkError(e) ||
              status == null ||
              status == 401 ||
              status >= 500) {
            break;
          }
          await _removePending(item.uuid);
          await store.addFailed(item.withError(getErrorMessage(status)));
          ref.read(failedFuelIssuesProvider.notifier).state = store.failed;
        }
      }
    } finally {
      _syncing = false;
    }

    if (synced > 0) ref.invalidate(getCurrentFuelSessionProvider);
    return synced;
  }

  Future<void> removeFailed(String uuid) async {
    final store = ref.read(fuelOfflineStoreProvider);
    await store.removeFailed(uuid);
    ref.read(failedFuelIssuesProvider.notifier).state = store.failed;
  }

  Future<void> _removePending(String uuid) async {
    final store = ref.read(fuelOfflineStoreProvider);
    await store.setPending(
      store.pending.where((item) => item.uuid != uuid).toList(),
    );
    ref.read(pendingFuelIssuesProvider.notifier).state = store.pending;
  }
}

@riverpod
class GetUnitListBudget extends _$GetUnitListBudget {
  late Dio _dio;

  @override
  Future<List<AssetModel>> build({required String session_id}) async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch(id: session_id);
  }

  Future<List<AssetModel>> _fetch({required String id}) async {
    final store = ref.read(fuelOfflineStoreProvider);
    final key = 'units_$id';
    try {
      final res = await _dio.get('/fuel/budget/$id/units');
      final List data = res.data['data'];
      await store.writeCache(key, data);
      return data.map((e) => AssetModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error get Unit: $e');
      if (e is DioException && _isNetworkError(e)) {
        final cached = store.readCache(key);
        if (cached != null) {
          return (cached as List)
              .map((e) => AssetModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
      throw Exception('Failed to load PIC details: $e');
    }
  }
}

@riverpod
class GetCurrentBudget extends _$GetCurrentBudget {
  late Dio _dio;

  @override
  Future<FuelBudgetModel?> build() async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch();
  }

  Future<FuelBudgetModel?> _fetch() async {
    final store = ref.read(fuelOfflineStoreProvider);
    try {
      final res = await _dio.get('/fuel/budget/current');
      final data = res.data['data'];
      if (data == null) {
        await store.removeCache('current_budget');
        return null;
      }
      await store.writeCache('current_budget', data);
      return FuelBudgetModel.fromJson(data);
    } catch (e) {
      debugPrint('Error Current Budget: $e');
      if (e is DioException && _isNetworkError(e)) {
        final cached = store.readCache('current_budget');
        if (cached != null) {
          return FuelBudgetModel.fromJson(Map<String, dynamic>.from(cached));
        }
      }
      throw Exception('Failed to load PIC details: $e');
    }
  }
}

@riverpod
class SetFuelDist extends _$SetFuelDist {
  late final Dio _dio;

  @override
  FutureOr<void> build() {
    _dio = ref.read(dioProvider(ApiType.plant));
  }

  Future<(bool, String?)> submit(Map<String, dynamic> data) async {
    try {
      final unit_id = data['unit_id'];
      await _dio.post('/my-form-masters/${unit_id}/store', data: data);
      // ref.read(getP2hInspectionProvider.notifier).refresh();
      return (true, null);
    } catch (e) {
      String errorMessage = 'Terjadi kesalahan';
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        debugPrint('DioException: ${e.response}, Status code: $statusCode');
        errorMessage = getErrorMessage(statusCode ?? 0);
      }
      return (false, errorMessage);
    }
  }
}

@riverpod
class GetSubCont extends _$GetSubCont {
  late Dio _dio;

  @override
  Future<List<SubContModel>> build() async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch();
  }

  Future<List<SubContModel>> _fetch() async {
    final store = ref.read(fuelOfflineStoreProvider);
    try {
      final res = await _dio.get('/fuel/subcont-companies');
      final List data = res.data['data'];
      await store.writeCache('subcont_companies', data);
      return data.map((e) => SubContModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error Fetch Subcont: $e');
      if (e is DioException && _isNetworkError(e)) {
        final cached = store.readCache('subcont_companies');
        if (cached != null) {
          return (cached as List)
              .map((e) => SubContModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
      throw Exception('Failed to load list: $e');
    }
  }
}

@riverpod
class GetSubContUnit extends _$GetSubContUnit {
  late Dio _dio;

  @override
  Future<List<SubContUnitModel>> build() async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch();
  }

  Future<List<SubContUnitModel>> _fetch() async {
    final store = ref.read(fuelOfflineStoreProvider);
    const key = 'subcont_units';
    try {
      final res = await _dio.get('/fuel/subcont-units');
      final List data = res.data['data'];
      await store.writeCache(key, data);
      await store.removeCacheByPrefix('subcont_units_');
      return data.map((e) => SubContUnitModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error Fetch Subcont: $e');
      if (e is DioException && _isNetworkError(e)) {
        final cached = store.readCache(key);
        if (cached != null) {
          return (cached as List)
              .map(
                (e) => SubContUnitModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList();
        }
      }
      throw Exception('Failed to load list: $e');
    }
  }
}

@riverpod
class HistoryFuelSession extends _$HistoryFuelSession {
  late Dio _dio;

  int _page = 1;
  String _filter = "";
  bool _hasMore = true;
  final List<FuelSessionModel> _items = [];

  @override
  Future<List<FuelSessionModel>> build() async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch(reset: true);
  }

  Future<List<FuelSessionModel>> _fetch({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
      _items.clear();
    }

    if (!_hasMore) return _items;
    try {
      final res = await _dio.get(
        '/fuel/sessions',
        queryParameters: {'page': _page, 'status': _filter, 'per_page': 10},
      );

      final List data = res.data['data'];
      final meta = res.data['meta'];

      final newItems = (data).map((e) {
        return FuelSessionModel.fromJson(e);
      }).toList();

      _items.addAll(newItems);

      final currentPage = meta['current_page'];
      final lastPage = meta['last_page'];

      _hasMore = currentPage < lastPage;

      if (_hasMore) _page++;

      return _items;
    } catch (e) {
      debugPrint('Error get list session: $e');
      return [];
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;

    state = await AsyncValue.guard(() async {
      return await _fetch();
    });
  }

  bool get hasMore => _hasMore;
  String get filter => _filter;

  Future<void> refresh() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      return await _fetch(reset: true);
    });
  }

  Future<void> setFilter(String filter) async {
    _filter = filter;
    await refresh();
  }
}

@riverpod
class GetDetailFuelSession extends _$GetDetailFuelSession {
  late Dio _dio;

  @override
  Future<FuelSessionModel> build({required String id}) async {
    _dio = ref.read(dioProvider(ApiType.plant));
    return _fetch(id: id);
  }

  Future<FuelSessionModel> _fetch({required String id}) async {
    try {
      debugPrint('test');
      final res = await _dio.get('fuel/sessions/$id');
      final data = res.data['data'];
      debugPrint('${data}');
      return FuelSessionModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching current: $e');
      String errorMessage = 'Terjadi kesalahan';
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        errorMessage = getErrorMessage(statusCode ?? 0);
      }
      throw AppException(errorMessage);
    }
  }
}
