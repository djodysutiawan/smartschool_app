// lib/data/providers/pengumuman_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../models/pengumuman_model.dart';
import 'auth_provider.dart';

const _sentinel = Object();

class PengumumanState {
  final bool isLoading;
  final String? error;
  final PengumumanResponse? data;
  final String searchQuery;

  const PengumumanState({
    this.isLoading = false,
    this.error,
    this.data,
    this.searchQuery = '',
  });

  PengumumanState copyWith({
    bool? isLoading,
    Object? error = _sentinel,
    Object? data = _sentinel,
    String? searchQuery,
  }) =>
      PengumumanState(
        isLoading: isLoading ?? this.isLoading,
        error: error == _sentinel ? this.error : error as String?,
        data: data == _sentinel ? this.data : data as PengumumanResponse?,
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

class PengumumanNotifier extends StateNotifier<PengumumanState> {
  PengumumanNotifier(this._role) : super(const PengumumanState()) {
    fetch();
  }

  final String _role;

  Future<void> fetch({int page = 1}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await ApiService.instance.getPengumuman(
        _role,
        cari: state.searchQuery.isEmpty ? null : state.searchQuery,
        page: page,
      );
      state = state.copyWith(
        isLoading: false,
        data: PengumumanResponse.fromJson(res),
      );
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data?['message'] as String?;

      // ignore: avoid_print
      print('[PengumumanProvider] DioError role=$_role '
          'status=$statusCode msg=$message url=${e.requestOptions.path}');

      final errorMsg = statusCode == 404
          ? 'Fitur pengumuman belum tersedia untuk akun ini.'
          : statusCode == 403
              ? 'Tidak memiliki akses ke pengumuman.'
              : message ?? 'Gagal memuat pengumuman.';

      state = state.copyWith(isLoading: false, error: errorMsg);
    } catch (e, st) {
      // ignore: avoid_print
      print('[PengumumanProvider] Error role=$_role error=$e\n$st');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat pengumuman.',
      );
    }
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
    fetch();
  }

  void clearSearch() {
    state = state.copyWith(searchQuery: '');
    fetch();
  }
}

final pengumumanProvider =
    StateNotifierProvider.autoDispose<PengumumanNotifier, PengumumanState>(
  (ref) {
    final role = ref.watch(currentUserProvider)?.role ?? 'siswa';
    // ignore: avoid_print
    print('[PengumumanProvider] init role=$role');
    return PengumumanNotifier(role);
  },
);
