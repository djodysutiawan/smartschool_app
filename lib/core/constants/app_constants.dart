// lib/core/constants/app_constants.dart

import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'SmartSchool';
  static const String appVersion = '1.0.0';
  static const String schoolName = 'SMK Bustanul Ulum';

  // Laravel php artisan serve → localhost:8000
  static const String _localBase = 'http://localhost:8000';
  static const String _lanBase = 'http://10.222.161.71';

  static String get baseUrl {
    if (kIsWeb) return '$_localBase/api';
    return '$_lanBase/api';
  }

  static String get storageBase {
    if (kIsWeb) return _localBase;
    return _lanBase;
  }

  /// Normalisasi URL gambar dari server.
  /// APP_URL=http://localhost:8000 → asset() sudah generate URL yang benar untuk web.
  /// Hanya perlu ganti jika URL masih pakai domain lama atau 127.0.0.1.
  static String fixImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url
        .replaceAll('http://smartschool.test', storageBase)
        .replaceAll('http://127.0.0.1:8000', storageBase)
        .replaceAll('http://127.0.0.1', storageBase);
  }

  // ── Storage Keys ──────────────────────────────────────────────────────────
  static const String tokenKey = 'ss_auth_token';
  static const String userKey = 'ss_auth_user';
  static const String roleKey = 'ss_auth_role';

  // ── Roles ─────────────────────────────────────────────────────────────────
  static const String roleAdmin = 'admin';
  static const String roleGuru = 'guru';
  static const String roleGuruPiket = 'guru_piket';
  static const String roleSiswa = 'siswa';
  static const String roleOrangTua = 'orang_tua';

  // ── Auth Endpoints ────────────────────────────────────────────────────────
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
  static const String logoutAllEndpoint = '/auth/logout-all';
  static const String meEndpoint = '/auth/me';
  static const String profileEndpoint = '/auth/profile';
  static const String passwordEndpoint = '/auth/password';
  static const String avatarEndpoint = '/auth/avatar';

  // ── Siswa Endpoints ───────────────────────────────────────────────────────
  static const String siswaDashboard = '/siswa/dashboard';
  static const String siswaAbsensiStatus = '/siswa/absensi/status-hari-ini';
  static const String siswaAbsensiScan = '/siswa/absensi/scan';
  static const String siswaAbsensiRiwayat = '/siswa/absensi/riwayat';
  static const String siswaJadwal = '/siswa/jadwal';
  static const String siswaMateri = '/siswa/materi';
  static const String siswaNilai = '/siswa/nilai';
  static const String siswaRapor = '/siswa/nilai/rapor';
  static const String siswaTugas = '/siswa/tugas';
  static const String siswaUjian = '/siswa/ujian';
  static const String siswaUjianRiwayat = '/siswa/ujian/riwayat';
  static const String siswaNotifikasi = '/siswa/notifikasi';
  static const String siswaPelanggaran = '/siswa/pelanggaran';
  static const String siswaPengumuman = '/siswa/pengumuman';

  // ── Guru Endpoints ────────────────────────────────────────────────────────
  static const String guruDashboard = '/guru/dashboard';

  // ── Piket Endpoints ───────────────────────────────────────────────────────
  static const String piketDashboard = '/piket/dashboard';

  // ── Orang Tua Endpoints ───────────────────────────────────────────────────
  static const String ortuDashboard = '/ortu/dashboard';
  static const String ortuAnak = '/ortu/anak';
  static const String ortuAbsensiHariIni = '/ortu/absensi/hari-ini';
  static const String ortuAbsensiRiwayat = '/ortu/absensi/riwayat';
  static const String ortuAbsensiRekap = '/ortu/absensi/rekap';
  static const String ortuNilai = '/ortu/akademik/nilai';
  static const String ortuRapor = '/ortu/akademik/rapor';
  static const String ortuTugas = '/ortu/akademik/tugas';
  static const String ortuKedisiplinan = '/ortu/kedisiplinan/riwayat';
  static const String ortuNotifikasi = '/ortu/notifikasi';
  static const String ortuPengumuman = '/ortu/pengumuman';

  // ── Admin Endpoints ───────────────────────────────────────────────────────
  static const String adminDashboard = '/admin/dashboard';

  static const String pingEndpoint = '/ping';
}
