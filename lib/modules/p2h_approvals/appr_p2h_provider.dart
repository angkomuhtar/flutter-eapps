import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/dio/dio_factory.dart';
import 'package:flutter_eapps/core/dio/dio_provider.dart';
import 'package:flutter_eapps/core/models/appr_p2h_model.dart';
import 'package:flutter_eapps/core/utils/app.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'appr_p2h_provider.g.dart';

@riverpod
class ListApprP2h extends _$ListApprP2h {
  late Dio _dio;

  int _page = 1;
  String _filter = "";
  bool _hasMore = true;
  final List<ApprP2hModel> _items = [];

  @override
  Future<List<ApprP2hModel>> build({String filter = ""}) async {
    _dio = ref.read(dioProvider(ApiType.p2h));
    _filter = filter;
    return _fetch(reset: true);
  }

  Future<List<ApprP2hModel>> _fetch({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
      _items.clear();
    }

    if (!_hasMore) return _items;
    try {
      final res = await _dio.get(
        '/approval-form-masters',
        queryParameters: {'page': _page},
      );

      final data = res.data['data'];

      final List list = data['data'];

      final newItems = list.map((e) {
        debugPrint('Fetched P2H approval item: $e.approvals');
        return ApprP2hModel.fromJson(e);
      }).toList();

      _items.addAll(newItems);

      final currentPage = data['current_page'];
      final lastPage = data['last_page'];

      _hasMore = currentPage < lastPage;

      if (_hasMore) _page++;
      return _items;
    } catch (e) {
      debugPrint('Error fetching P2H approvals: $e');
      String errorMessage = 'Terjadi kesalahan';
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        debugPrint('DioException: ${e.response}, Status code: $statusCode');
        errorMessage = getErrorMessage(statusCode ?? 0);
      }
      throw AppException(errorMessage);
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;

    state = await AsyncValue.guard(() async {
      return await _fetch();
    });
  }

  bool get hasMore => _hasMore;
  Future<void> refresh() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      return await _fetch(reset: true);
    });
  }
}

@riverpod
class VerifyP2h extends _$VerifyP2h {
  late final Dio _dio;

  @override
  FutureOr<void> build() {
    _dio = ref.read(dioProvider(ApiType.p2h));
  }

  Future<(bool, String?)> upload(Map<String, dynamic> data) async {
    try {
      final form_id = data['id'];
      await _dio.post('/approval-form-masters/${form_id}/verify', data: data);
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
