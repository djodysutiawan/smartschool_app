// lib/data/providers/dashboard_provider.dart
//
// PERUBAHAN vs versi lama:
//   • OrangTuaDashboard — Laravel TETAP kirim { success, data: {...} }
//     jadi fromJson menerima wrapper. Model sudah disesuaikan.
//   • Error message lebih spesifik (timeout, server error, dll.)
//   • fetch() tidak re-create provider jika role tidak berubah

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/dashboard_model.dart';
import 'auth_provider.dart';

// ── State ──────────────────────────────────────────────────────────────────
class DashboardState {
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? rawData;

  final SiswaDashboard? siswaDashboard;
  final AdminDashboard? adminDashboard;
  final GuruDashboard? guruDashboard;
  final PiketDashboard? piketDashboard;
  final OrangTuaDashboard? orangTuaDashboard;

  const DashboardState({
    this.isLoading = false,
    this.error,
    this.rawData,
    this.siswaDashboard,
    this.adminDashboard,
    this.guruDashboard,
    this.piketDashboard,
    this.orangTuaDashboard,
  });

  DashboardState copyWith({
    bool? isLoading,
    String? error,
    Map<String, dynamic>? rawData,
    SiswaDashboard? siswaDashboard,
    AdminDashboard? adminDashboard,
    GuruDashboard? guruDashboard,
    PiketDashboard? piketDashboard,
    OrangTuaDashboard? orangTuaDashboard,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      rawData: rawData ?? this.rawData,
      siswaDashboard: siswaDashboard ?? this.siswaDashboard,
      adminDashboard: adminDashboard ?? this.adminDashboard,
      guruDashboard: guruDashboard ?? this.guruDashboard,
      piketDashboard: piketDashboard ?? this.piketDashboard,
      orangTuaDashboard: orangTuaDashboard ?? this.orangTuaDashboard,
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────
class DashboardNotifier extends StateNotifier<DashboardState> {
  final ApiService _api = ApiService.instance;
  final String _role;

  DashboardNotifier(this._role) : super(const DashboardState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.getDashboard(_role);
      _parse(res);
    } on Exception catch (e) {
      final msg = e.toString();
      String err;
      if (msg.contains('403')) {
        err = 'Akses ditolak. Role tidak sesuai.';
      } else if (msg.contains('401')) {
        err = 'Sesi habis, silakan login ulang.';
      } else if (msg.contains('Timeout') || msg.contains('timeout')) {
        err = 'Koneksi timeout. Periksa jaringan Anda.';
      } else if (msg.contains('SocketException') ||
          msg.contains('Connection refused')) {
        err = 'Tidak dapat terhubung ke server.';
      } else {
        err = 'Gagal memuat dashboard. Coba lagi.';
      }
      state = state.copyWith(isLoading: false, error: err);
    }
  }

  void _parse(Map<String, dynamic> res) {
    try {
      switch (_role) {
        case 'siswa':
          // Laravel: { success: true, data: {...} }
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            siswaDashboard: SiswaDashboard.fromJson(res),
          );
          break;

        case 'admin':
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            adminDashboard: AdminDashboard.fromJson(res),
          );
          break;

        case 'guru':
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            guruDashboard: GuruDashboard.fromJson(res),
          );
          break;

        case 'guru_piket':
          // Laravel piket: flat JSON tanpa wrapper
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            piketDashboard: PiketDashboard.fromJson(res),
          );
          break;

        case 'orang_tua':
          // Laravel ortu: { success: true, data: {...} } — ADA wrapper
          // OrangTuaDashboard.fromJson sudah handle { data: {...} }
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            orangTuaDashboard: OrangTuaDashboard.fromJson(res),
          );
          break;

        default:
          state = state.copyWith(isLoading: false, rawData: res);
      }
    } catch (e) {
      // ignore: avoid_print
      print('❌ Dashboard parse error [$_role]: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memproses data dashboard.',
      );
    }
  }
}

// ── Provider ───────────────────────────────────────────────────────────────
final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final role = ref.watch(currentUserProvider)?.role ?? 'siswa';
  return DashboardNotifier(role);
});
