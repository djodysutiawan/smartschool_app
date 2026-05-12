// lib/data/providers/absensi_ortu_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/absensi_ortu_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// STATE
// ─────────────────────────────────────────────────────────────────────────────
class AbsensiOrtuState {
  // ── Tab Mapel ──
  final bool mapelLoading;
  final String? mapelError;
  final AbsensiMapelHariIni? hariIni;
  final AbsensiMapelRiwayat? riwayatMapel;
  final AbsensiMapelRekap? rekapMapel;

  // ── Tab Gerbang ──
  final bool gerbangLoading;
  final String? gerbangError;
  final GerbangHariIni? gerbangHariIni;
  final GerbangRiwayat? riwayatGerbang;
  final GerbangRekap? rekapGerbang;

  // ── Filter aktif ──
  final int? selectedSiswaId;
  final int bulan;
  final int tahun;
  final String? filterStatus; // null = semua

  const AbsensiOrtuState({
    this.mapelLoading = false,
    this.mapelError,
    this.hariIni,
    this.riwayatMapel,
    this.rekapMapel,
    this.gerbangLoading = false,
    this.gerbangError,
    this.gerbangHariIni,
    this.riwayatGerbang,
    this.rekapGerbang,
    this.selectedSiswaId,
    int? bulan,
    int? tahun,
    this.filterStatus,
  })  : bulan = bulan ?? 0,
        tahun = tahun ?? 0;

  AbsensiOrtuState copyWith({
    bool? mapelLoading,
    String? mapelError,
    AbsensiMapelHariIni? hariIni,
    AbsensiMapelRiwayat? riwayatMapel,
    AbsensiMapelRekap? rekapMapel,
    bool? gerbangLoading,
    String? gerbangError,
    GerbangHariIni? gerbangHariIni,
    GerbangRiwayat? riwayatGerbang,
    GerbangRekap? rekapGerbang,
    int? selectedSiswaId,
    int? bulan,
    int? tahun,
    String? filterStatus,
    bool clearMapelError = false,
    bool clearGerbangError = false,
    bool clearSiswaId = false,
    bool clearFilterStatus = false,
  }) {
    return AbsensiOrtuState(
      mapelLoading: mapelLoading ?? this.mapelLoading,
      mapelError: clearMapelError ? null : (mapelError ?? this.mapelError),
      hariIni: hariIni ?? this.hariIni,
      riwayatMapel: riwayatMapel ?? this.riwayatMapel,
      rekapMapel: rekapMapel ?? this.rekapMapel,
      gerbangLoading: gerbangLoading ?? this.gerbangLoading,
      gerbangError:
          clearGerbangError ? null : (gerbangError ?? this.gerbangError),
      gerbangHariIni: gerbangHariIni ?? this.gerbangHariIni,
      riwayatGerbang: riwayatGerbang ?? this.riwayatGerbang,
      rekapGerbang: rekapGerbang ?? this.rekapGerbang,
      selectedSiswaId:
          clearSiswaId ? null : (selectedSiswaId ?? this.selectedSiswaId),
      bulan: bulan ?? this.bulan,
      tahun: tahun ?? this.tahun,
      filterStatus:
          clearFilterStatus ? null : (filterStatus ?? this.filterStatus),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFIER
// ─────────────────────────────────────────────────────────────────────────────
class AbsensiOrtuNotifier extends StateNotifier<AbsensiOrtuState> {
  final ApiService _api = ApiService.instance;

  AbsensiOrtuNotifier()
      : super(AbsensiOrtuState(
          bulan: DateTime.now().month,
          tahun: DateTime.now().year,
        )) {
    fetchAll();
  }

  // ── Fetch semua data sekaligus ─────────────────────────────────────────────
  Future<void> fetchAll() async {
    await Future.wait([
      _fetchMapelHariIni(),
      _fetchMapelRiwayat(),
      _fetchMapelRekap(),
      _fetchGerbangHariIni(),
      _fetchGerbangRiwayat(),
      _fetchGerbangRekap(),
    ]);
  }

  // ── Refresh hanya tab yang sedang aktif ───────────────────────────────────
  Future<void> refreshMapel() async {
    await Future.wait([
      _fetchMapelHariIni(),
      _fetchMapelRiwayat(),
      _fetchMapelRekap(),
    ]);
  }

  Future<void> refreshGerbang() async {
    await Future.wait([
      _fetchGerbangHariIni(),
      _fetchGerbangRiwayat(),
      _fetchGerbangRekap(),
    ]);
  }

  // ── Ganti anak aktif ──────────────────────────────────────────────────────
  Future<void> changeAnak(int siswaId) async {
    state = state.copyWith(selectedSiswaId: siswaId);
    await fetchAll();
  }

  // ── Ganti bulan/tahun rekap ───────────────────────────────────────────────
  Future<void> changePeriode(int bulan, int tahun) async {
    state = state.copyWith(bulan: bulan, tahun: tahun);
    await Future.wait([_fetchMapelRekap(), _fetchGerbangRekap()]);
  }

  // ── Filter status riwayat mapel ───────────────────────────────────────────
  Future<void> changeFilterStatus(String? status) async {
    state =
        state.copyWith(filterStatus: status, clearFilterStatus: status == null);
    await _fetchMapelRiwayat();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PRIVATE FETCH METHODS
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _fetchMapelHariIni() async {
    state = state.copyWith(mapelLoading: true, clearMapelError: true);
    try {
      final params = <String, dynamic>{};
      if (state.selectedSiswaId != null) {
        params['siswa_id'] = state.selectedSiswaId;
      }
      final res = await _api.get('ortu/absensi/hari-ini', params: params);
      state = state.copyWith(
        mapelLoading: false,
        hariIni: AbsensiMapelHariIni.fromJson(res),
      );
    } catch (e) {
      state = state.copyWith(
        mapelLoading: false,
        mapelError: _parseError(e),
      );
    }
  }

  Future<void> _fetchMapelRiwayat({int page = 1}) async {
    try {
      final params = <String, dynamic>{'page': page};
      if (state.selectedSiswaId != null)
        params['siswa_id'] = state.selectedSiswaId;
      if (state.filterStatus != null) params['status'] = state.filterStatus;
      final res = await _api.get('ortu/absensi/riwayat', params: params);
      state = state.copyWith(riwayatMapel: AbsensiMapelRiwayat.fromJson(res));
    } catch (_) {}
  }

  Future<void> _fetchMapelRekap() async {
    try {
      final params = <String, dynamic>{
        'bulan': state.bulan,
        'tahun': state.tahun,
      };
      if (state.selectedSiswaId != null)
        params['siswa_id'] = state.selectedSiswaId;
      final res = await _api.get('ortu/absensi/rekap', params: params);
      state = state.copyWith(rekapMapel: AbsensiMapelRekap.fromJson(res));
    } catch (_) {}
  }

  Future<void> _fetchGerbangHariIni() async {
    state = state.copyWith(gerbangLoading: true, clearGerbangError: true);
    try {
      final params = <String, dynamic>{};
      if (state.selectedSiswaId != null)
        params['siswa_id'] = state.selectedSiswaId;
      final res = await _api.get('ortu/kehadiran-gerbang/status-hari-ini',
          params: params);
      state = state.copyWith(
        gerbangLoading: false,
        gerbangHariIni: GerbangHariIni.fromJson(res),
      );
    } catch (e) {
      state = state.copyWith(
        gerbangLoading: false,
        gerbangError: _parseError(e),
      );
    }
  }

  Future<void> _fetchGerbangRiwayat({int page = 1}) async {
    try {
      final params = <String, dynamic>{'page': page};
      if (state.selectedSiswaId != null)
        params['siswa_id'] = state.selectedSiswaId;
      final res =
          await _api.get('ortu/kehadiran-gerbang/riwayat', params: params);
      state = state.copyWith(riwayatGerbang: GerbangRiwayat.fromJson(res));
    } catch (_) {}
  }

  Future<void> _fetchGerbangRekap() async {
    try {
      final params = <String, dynamic>{
        'bulan': state.bulan,
        'tahun': state.tahun,
      };
      if (state.selectedSiswaId != null)
        params['siswa_id'] = state.selectedSiswaId;
      final res =
          await _api.get('ortu/kehadiran-gerbang/rekap', params: params);
      state = state.copyWith(rekapGerbang: GerbangRekap.fromJson(res));
    } catch (_) {}
  }

  String _parseError(Object e) {
    final msg = e.toString();
    if (msg.contains('401')) return 'Sesi habis, silakan login ulang.';
    if (msg.contains('403')) return 'Akses ditolak.';
    if (msg.contains('timeout') || msg.contains('Timeout'))
      return 'Koneksi timeout.';
    return 'Gagal memuat data. Coba lagi.';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────────────────────────────────────
final absensiOrtuProvider =
    StateNotifierProvider<AbsensiOrtuNotifier, AbsensiOrtuState>(
  (_) => AbsensiOrtuNotifier(),
);
