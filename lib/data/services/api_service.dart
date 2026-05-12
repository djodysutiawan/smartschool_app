// lib/data/services/api_service.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class ApiService {
  static ApiService? _instance;
  late final Dio _dio;

  ApiService._() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (kIsWeb) 'X-Requested-With': 'XMLHttpRequest',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        if (kIsWeb) {
          options.headers['X-Requested-With'] = 'XMLHttpRequest';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        // ignore: avoid_print
        print('❌ DioError [${error.type}]: ${error.message}');
        // ignore: avoid_print
        print('   URL: ${error.requestOptions.uri}');
        if (kIsWeb && error.type == DioExceptionType.connectionError) {
          // ignore: avoid_print
          print(
              '   ⚠️  Kemungkinan CORS error. Pastikan config/cors.php Laravel sudah benar.');
        }
        return handler.next(error);
      },
    ));
  }

  static ApiService get instance {
    _instance ??= ApiService._();
    return _instance!;
  }

  // ── Helper: retry otomatis jika timeout ──────────────────────────────
  Future<Response> _requestWithRetry(
    Future<Response> Function() request, {
    int maxRetry = 2,
  }) async {
    int attempt = 0;
    while (true) {
      try {
        return await request();
      } on DioException catch (e) {
        attempt++;
        final isTimeout = e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout;
        final isCors = kIsWeb && e.type == DioExceptionType.connectionError;
        if (isTimeout && !isCors && attempt <= maxRetry) {
          // ignore: avoid_print
          print('⚠️ Timeout, retry ke-$attempt...');
          await Future.delayed(Duration(seconds: attempt * 2));
          continue;
        }
        rethrow;
      }
    }
  }

  // ── Token ──────────────────────────────────────────────────────────────
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
  }

  // ── Auth ───────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _requestWithRetry(() => _dio.post(
          AppConstants.loginEndpoint,
          data: {
            'email': email,
            'password': password,
            'device_name': 'SmartSchool Flutter',
          },
        ));
    return res.data as Map<String, dynamic>;
  }

  Future<void> logout() async {
    try {
      await _dio.post(AppConstants.logoutEndpoint);
    } catch (_) {}
    await clearToken();
  }

  Future<Map<String, dynamic>> getMe() async {
    final res =
        await _requestWithRetry(() => _dio.get(AppConstants.meEndpoint));
    return res.data as Map<String, dynamic>;
  }

  // ── Profile ────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? email,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    final res = await _requestWithRetry(
        () => _dio.put(AppConstants.profileEndpoint, data: data));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await _requestWithRetry(() => _dio.put(
          AppConstants.passwordEndpoint,
          data: {
            'current_password': currentPassword,
            'password': password,
            'password_confirmation': passwordConfirmation,
          },
        ));
    return res.data as Map<String, dynamic>;
  }

  // ── Upload avatar ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> uploadAvatarBytes(
    List<int> bytes,
    String fileName,
  ) async {
    final formData = FormData.fromMap({
      'avatar': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final res = await _dio.post(
      AppConstants.avatarEndpoint,
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    return res.data as Map<String, dynamic>;
  }

  // ── Dashboard (per role) ───────────────────────────────────────────────
  Future<Map<String, dynamic>> getDashboard(String role) async {
    final path = switch (role) {
      'siswa' => '/siswa/dashboard',
      'guru' => '/guru/dashboard',
      'guru_piket' => '/piket/dashboard',
      'orang_tua' => '/ortu/dashboard',
      'admin' => '/admin/dashboard',
      _ => '/siswa/dashboard',
    };
    final res = await _requestWithRetry(() => _dio.get(path));
    return res.data as Map<String, dynamic>;
  }

  // ── Helper: prefix path berdasarkan role ──────────────────────────────
  String _rolePrefix(String role) => switch (role) {
        'guru' => '/guru',
        'guru_piket' => '/piket',
        'orang_tua' => '/ortu',
        'admin' => '/admin',
        _ => '/siswa',
      };

  // ── Generic GET ───────────────────────────────────────────────────────
  //
  // Dipakai oleh absensi_ortu_provider dan provider lain yang butuh
  // endpoint fleksibel tanpa perlu method spesifik.
  //
  // Contoh:
  //   _api.get('ortu/absensi/hari-ini', params: {'siswa_id': 3})
  //   _api.get('ortu/kehadiran-gerbang/rekap', params: {'bulan': 5, 'tahun': 2025})
  //
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? params,
  }) async {
    final res = await _requestWithRetry(() => _dio.get(
          '/$path',
          queryParameters: params,
        ));
    return res.data as Map<String, dynamic>;
  }

  // ── Generic POST ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final res = await _requestWithRetry(() => _dio.post('/$path', data: data));
    return res.data as Map<String, dynamic>;
  }

  // ── Jadwal ────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getJadwal(String role, {String? hari}) async {
    final prefix = _rolePrefix(role);
    final res = await _requestWithRetry(() => _dio.get(
          '$prefix/jadwal',
          queryParameters: hari != null ? {'hari': hari} : null,
        ));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getJadwalDetail(
      String role, int jadwalId) async {
    final prefix = _rolePrefix(role);
    final res =
        await _requestWithRetry(() => _dio.get('$prefix/jadwal/$jadwalId'));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getSiswaJadwal({String? hari}) =>
      getJadwal('siswa', hari: hari);
  Future<Map<String, dynamic>> getSiswaJadwalDetail(int id) =>
      getJadwalDetail('siswa', id);

  // ── Absensi ───────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getAbsensiStatusHariIni(String role) async {
    final prefix = _rolePrefix(role);
    final res = await _requestWithRetry(
        () => _dio.get('$prefix/absensi/status-hari-ini'));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getAbsensiRiwayat(
    String role, {
    String? status,
    String? tanggalDari,
    String? tanggalSampai,
    int? bulan,
    int? tahun,
    int page = 1,
    int perPage = 20,
  }) async {
    final prefix = _rolePrefix(role);
    final res = await _requestWithRetry(() => _dio.get(
          '$prefix/absensi/riwayat',
          queryParameters: {
            if (status != null) 'status': status,
            if (tanggalDari != null) 'tanggal_dari': tanggalDari,
            if (tanggalSampai != null) 'tanggal_sampai': tanggalSampai,
            if (bulan != null) 'bulan': bulan,
            if (tahun != null) 'tahun': tahun,
            'page': page,
            'per_page': perPage,
          },
        ));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getSiswaAbsensiStatusHariIni() =>
      getAbsensiStatusHariIni('siswa');

  Future<Map<String, dynamic>> getSiswaAbsensiRiwayat({
    String? status,
    String? tanggalDari,
    String? tanggalSampai,
    int? bulan,
    int? tahun,
    int page = 1,
    int perPage = 20,
  }) =>
      getAbsensiRiwayat(
        'siswa',
        status: status,
        tanggalDari: tanggalDari,
        tanggalSampai: tanggalSampai,
        bulan: bulan,
        tahun: tahun,
        page: page,
        perPage: perPage,
      );

  // ── Notifikasi ────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getNotifikasi(
    String role, {
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    final prefix = _rolePrefix(role);
    final res = await _requestWithRetry(() => _dio.get(
          '$prefix/notifikasi',
          queryParameters: {
            if (status != null) 'status': status,
            'page': page,
            'per_page': perPage,
          },
        ));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getNotifikasiDetail(String role, int id) async {
    final prefix = _rolePrefix(role);
    final res =
        await _requestWithRetry(() => _dio.get('$prefix/notifikasi/$id'));
    return res.data as Map<String, dynamic>;
  }

  Future<void> markNotifikasiRead(String role, int id) async {
    final prefix = _rolePrefix(role);
    await _dio.patch('$prefix/notifikasi/$id/read');
  }

  Future<void> markAllNotifikasiRead(String role) async {
    final prefix = _rolePrefix(role);
    await _dio.patch('$prefix/notifikasi/read-all');
  }

  Future<void> deleteNotifikasi(String role, int id) async {
    final prefix = _rolePrefix(role);
    await _dio.delete('$prefix/notifikasi/$id');
  }

  Future<Map<String, dynamic>> getSiswaNotifikasi({
    String? status,
    int page = 1,
    int perPage = 20,
  }) =>
      getNotifikasi('siswa', status: status, page: page, perPage: perPage);

  Future<Map<String, dynamic>> getSiswaNotifikasiDetail(int id) =>
      getNotifikasiDetail('siswa', id);

  // ── Pengumuman ────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getPengumuman(
    String role, {
    String? cari,
    int page = 1,
    int perPage = 15,
  }) async {
    final prefix = _rolePrefix(role);
    final res = await _requestWithRetry(() => _dio.get(
          '$prefix/pengumuman',
          queryParameters: {
            if (cari != null && cari.isNotEmpty) 'cari': cari,
            'page': page,
            'per_page': perPage,
          },
        ));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getPengumumanDetail(String role, int id) async {
    final prefix = _rolePrefix(role);
    final res =
        await _requestWithRetry(() => _dio.get('$prefix/pengumuman/$id'));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getSiswaPengumuman({
    String? cari,
    int page = 1,
    int perPage = 15,
  }) =>
      getPengumuman('siswa', cari: cari, page: page, perPage: perPage);

  Future<Map<String, dynamic>> getSiswaPengumumanDetail(int id) =>
      getPengumumanDetail('siswa', id);

  // ── Guru: Absensi kelas ────────────────────────────────────────────────
  Future<Map<String, dynamic>> getGuruAbsensiKelas({
    int? jadwalId,
    String? tanggal,
  }) async {
    final res = await _requestWithRetry(() => _dio.get(
          '/guru/absensi/kelas',
          queryParameters: {
            if (jadwalId != null) 'jadwal_id': jadwalId,
            if (tanggal != null) 'tanggal': tanggal,
          },
        ));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> submitGuruAbsensi(
      Map<String, dynamic> data) async {
    final res =
        await _requestWithRetry(() => _dio.post('/guru/absensi', data: data));
    return res.data as Map<String, dynamic>;
  }

  // ── Ortu: Data anak ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> getOrtuDataAnak() async {
    final res = await _requestWithRetry(() => _dio.get('/ortu/anak'));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getOrtuAbsensiAnak({int? anakId}) async {
    final res = await _requestWithRetry(() => _dio.get(
          '/ortu/absensi',
          queryParameters: {
            if (anakId != null) 'anak_id': anakId,
          },
        ));
    return res.data as Map<String, dynamic>;
  }
}
