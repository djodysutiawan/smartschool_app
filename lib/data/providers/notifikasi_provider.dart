// lib/data/providers/notifikasi_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../models/notifikasi_model.dart';
import 'auth_provider.dart';

const _sentinel = Object();

class NotifikasiState {
  final bool isLoading;
  final String? error;
  final NotifikasiResponse? data;
  final String? filterStatus; // null | 'belum_dibaca' | 'dibaca'

  const NotifikasiState({
    this.isLoading = false,
    this.error,
    this.data,
    this.filterStatus,
  });

  NotifikasiState copyWith({
    bool? isLoading,
    Object? error = _sentinel,
    Object? data = _sentinel,
    Object? filterStatus = _sentinel,
  }) =>
      NotifikasiState(
        isLoading: isLoading ?? this.isLoading,
        error: error == _sentinel ? this.error : error as String?,
        data: data == _sentinel ? this.data : data as NotifikasiResponse?,
        filterStatus: filterStatus == _sentinel
            ? this.filterStatus
            : filterStatus as String?,
      );
}

class NotifikasiNotifier extends StateNotifier<NotifikasiState> {
  NotifikasiNotifier(this._role) : super(const NotifikasiState()) {
    fetch();
  }

  final String _role;

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await ApiService.instance.getNotifikasi(
        _role,
        status: state.filterStatus,
      );
      state = state.copyWith(
        isLoading: false,
        data: NotifikasiResponse.fromJson(res),
      );
    } on DioException catch (e) {
      // Tangkap error HTTP secara spesifik
      final statusCode = e.response?.statusCode;
      final message = e.response?.data?['message'] as String?;

      // ignore: avoid_print
      print('[NotifikasiProvider] DioError role=$_role '
          'status=$statusCode msg=$message url=${e.requestOptions.path}');

      final errorMsg = statusCode == 404
          ? 'Fitur notifikasi belum tersedia untuk akun ini.'
          : statusCode == 401
              ? 'Sesi habis, silakan login ulang.'
              : message ?? 'Gagal memuat notifikasi.';

      state = state.copyWith(isLoading: false, error: errorMsg);
    } catch (e, st) {
      // Tangkap error parse JSON atau lainnya
      // ignore: avoid_print
      print('[NotifikasiProvider] Error role=$_role error=$e\n$st');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat notifikasi.',
      );
    }
  }

  void setFilter(String? status) {
    state = state.copyWith(filterStatus: status);
    fetch();
  }

  Future<void> markRead(int id) async {
    try {
      await ApiService.instance.markNotifikasiRead(_role, id);
      if (state.data == null) return;
      final updated = state.data!.notifikasi.map((n) {
        return n.id == id ? n.copyWith(sudahDibaca: true) : n;
      }).toList();
      final unread = updated.where((n) => !n.sudahDibaca).length;
      state = state.copyWith(
        data: NotifikasiResponse(
          notifikasi: updated,
          unread: unread,
          jenisList: state.data!.jenisList,
          currentPage: state.data!.currentPage,
          lastPage: state.data!.lastPage,
        ),
      );
    } catch (e) {
      // ignore: avoid_print
      print('[NotifikasiProvider] markRead error=$e');
    }
  }

  Future<void> markAllRead() async {
    try {
      await ApiService.instance.markAllNotifikasiRead(_role);
      if (state.data == null) return;
      final updated = state.data!.notifikasi
          .map((n) => n.copyWith(sudahDibaca: true))
          .toList();
      state = state.copyWith(
        data: NotifikasiResponse(
          notifikasi: updated,
          unread: 0,
          jenisList: state.data!.jenisList,
          currentPage: state.data!.currentPage,
          lastPage: state.data!.lastPage,
        ),
      );
    } catch (e) {
      // ignore: avoid_print
      print('[NotifikasiProvider] markAllRead error=$e');
    }
  }

  Future<void> delete(int id) async {
    try {
      await ApiService.instance.deleteNotifikasi(_role, id);
      if (state.data == null) return;
      final updated = state.data!.notifikasi.where((n) => n.id != id).toList();
      final unread = updated.where((n) => !n.sudahDibaca).length;
      state = state.copyWith(
        data: NotifikasiResponse(
          notifikasi: updated,
          unread: unread,
          jenisList: state.data!.jenisList,
          currentPage: state.data!.currentPage,
          lastPage: state.data!.lastPage,
        ),
      );
    } catch (e) {
      // ignore: avoid_print
      print('[NotifikasiProvider] delete error=$e');
    }
  }
}

final notifikasiProvider =
    StateNotifierProvider.autoDispose<NotifikasiNotifier, NotifikasiState>(
  (ref) {
    final role = ref.watch(currentUserProvider)?.role ?? 'siswa';
    // ignore: avoid_print
    print('[NotifikasiProvider] init role=$role');
    return NotifikasiNotifier(role);
  },
);
