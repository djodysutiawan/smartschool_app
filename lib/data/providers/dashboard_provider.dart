// lib/data/providers/dashboard_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/dashboard_model.dart';
import 'auth_provider.dart';

// ── Generic dashboard state ────────────────────────────────────────────────
class DashboardState {
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? rawData;

  final SiswaDashboard? siswaDashboard;
  final AdminDashboard? adminDashboard;
  final GuruDashboard? guruDashboard;
  final PiketDashboard? piketDashboard; // FIX: tambah PiketDashboard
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
      String err = 'Gagal memuat dashboard.';
      if (msg.contains('403')) err = 'Akses ditolak untuk role ini.';
      if (msg.contains('401')) err = 'Sesi habis, silakan login ulang.';
      state = state.copyWith(isLoading: false, error: err);
    }
  }

  void _parse(Map<String, dynamic> res) {
    try {
      switch (_role) {
        case 'siswa':
          // Laravel: { success, data: { ... } }
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            siswaDashboard: SiswaDashboard.fromJson(res),
          );
          break;
        case 'admin':
          // Laravel: { success, data: { ... } }
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            adminDashboard: AdminDashboard.fromJson(res),
          );
          break;
        case 'guru':
          // Laravel: { success, data: { jadwal_hari_ini, statistik, ... } }
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            guruDashboard: GuruDashboard.fromJson(res),
          );
          break;
        case 'guru_piket':
          // FIX: Laravel piket tidak pakai wrapper { success, data }
          // response langsung flat: { guru_aktif, stats, unread_count, ... }
          state = state.copyWith(
            isLoading: false,
            rawData: res,
            piketDashboard: PiketDashboard.fromJson(res),
          );
          break;
        case 'orang_tua':
          // FIX: Laravel ortu tidak pakai wrapper { success, data }
          // response langsung flat: { orang_tua, anak, absensi_hari_ini, ... }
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
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memproses data dashboard.',
      );
    }
  }
}

// ── Provider factory ───────────────────────────────────────────────────────
final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final role = ref.watch(currentUserProvider)?.role ?? 'siswa';
  return DashboardNotifier(role);
});
