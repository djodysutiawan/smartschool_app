// lib/data/providers/jadwal_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/jadwal_model.dart';

class JadwalState {
  final bool isLoading;
  final String? error;
  final JadwalResponse? data;
  final String selectedHari;

  const JadwalState({
    this.isLoading = false,
    this.error,
    this.data,
    this.selectedHari = '',
  });

  JadwalState copyWith({
    bool? isLoading,
    String? error,
    JadwalResponse? data,
    String? selectedHari,
  }) =>
      JadwalState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        data: data ?? this.data,
        selectedHari: selectedHari ?? this.selectedHari,
      );

  List<JadwalItem> get jadwalForSelectedHari {
    if (data == null || selectedHari.isEmpty) return [];
    return data!.jadwalPerHari[selectedHari] ?? [];
  }
}

class JadwalNotifier extends StateNotifier<JadwalState> {
  JadwalNotifier() : super(const JadwalState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await ApiService.instance.getSiswaJadwal();
      final response = JadwalResponse.fromJson(res);
      state = state.copyWith(
        isLoading: false,
        data: response,
        selectedHari: response.hariIni.isNotEmpty
            ? response.hariIni
            : (response.hariList.isNotEmpty ? response.hariList.first : ''),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat jadwal. Coba lagi.',
      );
    }
  }

  void selectHari(String hari) {
    state = state.copyWith(selectedHari: hari);
  }
}

final jadwalProvider =
    StateNotifierProvider.autoDispose<JadwalNotifier, JadwalState>(
        (_) => JadwalNotifier());
