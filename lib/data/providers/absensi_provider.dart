// lib/data/providers/absensi_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/absensi_model.dart';

const _sentinel = Object();

class AbsensiState {
  final bool isLoadingStatus;
  final bool isLoadingRiwayat;
  final String? errorStatus;
  final String? errorRiwayat;
  final AbsensiHariIni? statusHariIni;
  final AbsensiRiwayatResponse? riwayat;

  // Filter
  final String? filterStatus;
  final int? filterBulan;
  final int? filterTahun;

  const AbsensiState({
    this.isLoadingStatus = false,
    this.isLoadingRiwayat = false,
    this.errorStatus,
    this.errorRiwayat,
    this.statusHariIni,
    this.riwayat,
    this.filterStatus,
    this.filterBulan,
    this.filterTahun,
  });

  AbsensiState copyWith({
    bool? isLoadingStatus,
    bool? isLoadingRiwayat,
    Object? errorStatus = _sentinel,
    Object? errorRiwayat = _sentinel,
    Object? statusHariIni = _sentinel,
    Object? riwayat = _sentinel,
    Object? filterStatus = _sentinel,
    Object? filterBulan = _sentinel,
    Object? filterTahun = _sentinel,
  }) =>
      AbsensiState(
        isLoadingStatus: isLoadingStatus ?? this.isLoadingStatus,
        isLoadingRiwayat: isLoadingRiwayat ?? this.isLoadingRiwayat,
        errorStatus: errorStatus == _sentinel
            ? this.errorStatus
            : errorStatus as String?,
        errorRiwayat: errorRiwayat == _sentinel
            ? this.errorRiwayat
            : errorRiwayat as String?,
        statusHariIni: statusHariIni == _sentinel
            ? this.statusHariIni
            : statusHariIni as AbsensiHariIni?,
        riwayat: riwayat == _sentinel
            ? this.riwayat
            : riwayat as AbsensiRiwayatResponse?,
        filterStatus: filterStatus == _sentinel
            ? this.filterStatus
            : filterStatus as String?,
        filterBulan:
            filterBulan == _sentinel ? this.filterBulan : filterBulan as int?,
        filterTahun:
            filterTahun == _sentinel ? this.filterTahun : filterTahun as int?,
      );
}

class AbsensiNotifier extends StateNotifier<AbsensiState> {
  AbsensiNotifier() : super(const AbsensiState()) {
    fetchAll();
  }

  Future<void> fetchAll() async {
    await Future.wait([fetchStatus(), fetchRiwayat()]);
  }

  Future<void> fetchStatus() async {
    state = state.copyWith(isLoadingStatus: true, errorStatus: null);
    try {
      final res = await ApiService.instance.getSiswaAbsensiStatusHariIni();
      state = state.copyWith(
        isLoadingStatus: false,
        statusHariIni:
            AbsensiHariIni.fromJson(res['data'] as Map<String, dynamic>),
      );
    } catch (_) {
      state = state.copyWith(
        isLoadingStatus: false,
        errorStatus: 'Gagal memuat status absensi.',
      );
    }
  }

  Future<void> fetchRiwayat({int page = 1}) async {
    state = state.copyWith(isLoadingRiwayat: true, errorRiwayat: null);
    try {
      final res = await ApiService.instance.getSiswaAbsensiRiwayat(
        status: state.filterStatus,
        bulan: state.filterBulan,
        tahun: state.filterTahun,
        page: page,
      );
      state = state.copyWith(
        isLoadingRiwayat: false,
        riwayat: AbsensiRiwayatResponse.fromJson(res),
      );
    } catch (_) {
      state = state.copyWith(
        isLoadingRiwayat: false,
        errorRiwayat: 'Gagal memuat riwayat absensi.',
      );
    }
  }

  void setFilter({
    Object? status = _sentinel,
    Object? bulan = _sentinel,
    Object? tahun = _sentinel,
  }) {
    state = state.copyWith(
      filterStatus: status,
      filterBulan: bulan,
      filterTahun: tahun,
    );
    fetchRiwayat();
  }

  void resetFilter() {
    state = state.copyWith(
      filterStatus: null,
      filterBulan: null,
      filterTahun: null,
    );
    fetchRiwayat();
  }
}

final absensiProvider =
    StateNotifierProvider.autoDispose<AbsensiNotifier, AbsensiState>(
        (_) => AbsensiNotifier());
