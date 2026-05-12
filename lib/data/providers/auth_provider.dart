// lib/data/providers/auth_provider.dart

import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../../core/router/app_router.dart';
import 'package:dio/dio.dart';

// ── State ──────────────────────────────────────────────────────────────────
class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final UserModel? user;
  final String? error;
  final String? pendingRedirect;

  const AuthState({
    this.isLoading = true,
    this.isAuthenticated = false,
    this.user,
    this.error,
    this.pendingRedirect,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    UserModel? user,
    String? error,
    String? pendingRedirect,
    bool clearError = false,
    bool clearUser = false,
    bool clearRedirect = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: clearUser ? null : (user ?? this.user),
      error: clearError ? null : (error ?? this.error),
      pendingRedirect:
          clearRedirect ? null : (pendingRedirect ?? this.pendingRedirect),
    );
  }
}

// ── Providers ──────────────────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider).user;
});

// ── Notifier ───────────────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _init();
  }

  final _api = ApiService.instance;

  // ── Init ──────────────────────────────────────────────────────────────
  Future<void> _init() async {
    final token = await _api.getToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false, isAuthenticated: false);
      return;
    }

    try {
      final res = await _api.getMe();
      final user =
          UserModel.fromJson(res['data']['user'] as Map<String, dynamic>);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: user,
        clearError: true,
      );
    } catch (_) {
      await _api.clearToken();
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        clearUser: true,
        clearError: true,
      );
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.login(email, password);
      final data = res['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

      await _api.saveToken(token);

      final redirectPath = AppRoutes.homeForRole(user.role);

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: user,
        pendingRedirect: redirectPath,
        clearError: true,
      );
      return true;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        error: msg,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Terjadi kesalahan. Coba lagi.',
      );
      return false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _api.logout();
    state = const AuthState(isLoading: false, isAuthenticated: false);
  }

  // ── Update Profile ────────────────────────────────────────────────────
  Future<bool> updateProfile({String? name, String? email}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.updateProfile(name: name, email: email);
      final data = res['data'] as Map<String, dynamic>;
      final updatedUser =
          UserModel.fromJson(data['user'] as Map<String, dynamic>);

      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
        clearError: true,
      );
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _extractError(e),
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memperbarui profil.',
      );
      return false;
    }
  }

  // ── Update Password ───────────────────────────────────────────────────
  Future<bool> updatePassword({
    required String current,
    required String newPass,
    required String confirm,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _api.updatePassword(
        currentPassword: current,
        password: newPass,
        passwordConfirmation: confirm,
      );
      state = state.copyWith(isLoading: false, clearError: true);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _extractError(e),
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal mengubah password.',
      );
      return false;
    }
  }

  // ── Upload Avatar ─────────────────────────────────────────────────────
  Future<bool> uploadAvatar(Uint8List bytes, String fileName) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.uploadAvatarBytes(bytes, fileName);
      final data = res['data'] as Map<String, dynamic>;

      final updatedUser =
          UserModel.fromJson(data['user'] as Map<String, dynamic>);

      // Ambil avatar_url dari response (Laravel kirim full URL via asset())
      final rawAvatarUrl =
          data['avatar_url'] as String? ?? updatedUser.avatarUrl;

      UserModel finalUser;

      if (rawAvatarUrl != null && rawAvatarUrl.isNotEmpty) {
        // FIX: tambahkan ?v=timestamp untuk cache-busting.
        // Ini mengubah URL sehingga:
        // 1. ValueKey(fotoUrl) di _ProfileImage dan _AvatarNetworkImage
        //    mendeteksi perubahan dan recreate widget → download ulang gambar.
        // 2. HttpClient tidak meng-cache berdasarkan URL (karena URL berbeda).
        final cacheBustedUrl =
            '$rawAvatarUrl?v=${DateTime.now().millisecondsSinceEpoch}';

        // FIX: update avatarUrl DAN siswa/guru fotoUrl sekaligus.
        // UserModel.fotoUrl getter mengutamakan avatarUrl, jadi ini sudah
        // cukup — tapi kita juga update fotoUrl di sub-model agar konsisten
        // jika ada kode lain yang langsung akses user.siswa?.fotoUrl.
        finalUser = _applyAvatarUrl(updatedUser, cacheBustedUrl);
      } else {
        finalUser = updatedUser;
      }

      state = state.copyWith(
        isLoading: false,
        user: finalUser,
        clearError: true,
      );
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _extractError(e),
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal mengunggah foto.',
      );
      return false;
    }
  }

  // FIX: helper — terapkan URL baru ke avatarUrl dan sub-model fotoUrl sekaligus
  // agar UserModel.fotoUrl getter selalu mengembalikan URL terbaru dari manapun
  // diakses (lewat avatarUrl maupun lewat siswa/guru fallback).
  UserModel _applyAvatarUrl(UserModel user, String url) {
    SiswaModel? updatedSiswa = user.siswa;
    GuruModel? updatedGuru = user.guru;

    // Update fotoUrl di sub-model agar fallback path di fotoUrl getter
    // juga sudah fresh (walaupun avatarUrl sudah lebih prioritas).
    switch (user.role) {
      case 'siswa':
        if (updatedSiswa != null) {
          updatedSiswa = SiswaModel(
            id: updatedSiswa.id,
            namaLengkap: updatedSiswa.namaLengkap,
            nis: updatedSiswa.nis,
            fotoUrl: url, // ← update ke URL baru
            kelas: updatedSiswa.kelas,
            kelasId: updatedSiswa.kelasId,
            tempatLahir: updatedSiswa.tempatLahir,
            tanggalLahir: updatedSiswa.tanggalLahir,
            alamat: updatedSiswa.alamat,
            noTelp: updatedSiswa.noTelp,
            jenisKelamin: updatedSiswa.jenisKelamin,
          );
        }
        break;
      case 'guru':
      case 'guru_piket':
        if (updatedGuru != null) {
          updatedGuru = GuruModel(
            id: updatedGuru.id,
            namaLengkap: updatedGuru.namaLengkap,
            nip: updatedGuru.nip,
            fotoUrl: url, // ← update ke URL baru
            mapel: updatedGuru.mapel,
            noTelp: updatedGuru.noTelp,
            alamat: updatedGuru.alamat,
            jenisKelamin: updatedGuru.jenisKelamin,
          );
        }
        break;
    }

    return user.copyWith(
      avatarUrl: url,
      siswa: updatedSiswa,
      guru: updatedGuru,
    );
  }

  // ── Refresh user dari server ──────────────────────────────────────────
  Future<void> refreshUser() async {
    try {
      final res = await _api.getMe();
      final user =
          UserModel.fromJson(res['data']['user'] as Map<String, dynamic>);
      state = state.copyWith(user: user, clearError: true);
    } catch (_) {
      // Silent fail — user tetap login
    }
  }

  // ── Helper ────────────────────────────────────────────────────────────
  String _extractError(DioException e) {
    try {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final errors = data['errors'];
        if (errors is Map<String, dynamic> && errors.isNotEmpty) {
          final firstField = errors.values.first;
          if (firstField is List && firstField.isNotEmpty) {
            return firstField.first as String;
          }
        }
        if (data['message'] != null) return data['message'] as String;
      }
    } catch (_) {}
    return e.message ?? 'Terjadi kesalahan jaringan.';
  }
}
