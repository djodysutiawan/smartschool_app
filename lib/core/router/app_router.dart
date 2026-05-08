// lib/core/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/auth_provider.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/coming_soon/coming_soon_screen.dart';
import '../../features/jadwal/screens/jadwal_screen.dart';
import '../../features/absensi/screens/absensi_screen.dart';
import '../../features/pengumuman/screens/pengumuman_screen.dart';
import '../../features/notifikasi/screens/notifikasi_screen.dart';
import '../../shared/navigation/main_shell.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';

  static const notifikasi = '/notifikasi';
  static const pengumuman = '/pengumuman';

  // Siswa
  static const siswaJadwal = '/jadwal';
  static const siswaTugas = '/tugas';
  static const siswaNilai = '/nilai';
  static const siswaAbsensi = '/absensi';
  static const siswaMateri = '/materi';
  static const siswaUjian = '/ujian';
  static const siswaPelanggaran = '/kedisiplinan';

  // Guru
  static const guruJadwal = '/jadwal';
  static const guruTugas = '/tugas';
  static const guruMateri = '/materi';
  static const guruAbsensi = '/absensi';
  static const guruJurnal = '/jurnal';
  static const guruNilai = '/nilai';
  static const guruUjian = '/ujian';
  static const guruIzin = '/izin-keluar';
  static const guruKetersediaan = '/ketersediaan';

  // Piket
  static const piketLog = '/piket-log';
  static const piketPelanggaran = '/piket-pelanggaran';
  static const piketIzin = '/piket-izin';
  static const piketLaporan = '/piket-laporan';
  static const piketAbsensiGuru = '/piket-absensi-guru';
  static const piketScanQr = '/piket-scan-qr';

  // Admin
  static const adminUsers = '/admin-users';
  static const adminGuru = '/admin-guru';
  static const adminSiswa = '/admin-siswa';
  static const adminOrangTua = '/admin-orang-tua';
  static const adminKelas = '/admin-kelas';
  static const adminMapel = '/admin-mapel';
  static const adminJadwal = '/admin-jadwal';
  static const adminAbsensi = '/admin-absensi';
  static const adminPelanggaran = '/admin-pelanggaran';
  static const adminLaporan = '/admin-laporan';
  static const adminTugas = '/admin-tugas';
  static const adminNilai = '/admin-nilai';
  static const adminIzin = '/admin-izin';
  static const adminPiket = '/admin-piket';

  // Ortu
  static const ortuAbsensi = '/ortu-absensi';
  static const ortuNilai = '/ortu-nilai';
  static const ortuTugas = '/ortu-tugas';
  static const ortuKedisiplinan = '/ortu-kedisiplinan';

  static String homeForRole(String? role) => dashboard;
}

// ── Route publik (tidak butuh auth) ───────────────────────────────────────
const _publicRoutes = {AppRoutes.splash, AppRoutes.login};

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  final comingSoonRoutes = [
    AppRoutes.siswaTugas,
    AppRoutes.siswaNilai,
    AppRoutes.siswaMateri,
    AppRoutes.siswaUjian,
    AppRoutes.siswaPelanggaran,
    AppRoutes.guruJurnal,
    AppRoutes.guruNilai,
    AppRoutes.guruUjian,
    AppRoutes.guruIzin,
    AppRoutes.guruKetersediaan,
    AppRoutes.piketLog,
    AppRoutes.piketPelanggaran,
    AppRoutes.piketIzin,
    AppRoutes.piketLaporan,
    AppRoutes.piketAbsensiGuru,
    AppRoutes.piketScanQr,
    AppRoutes.adminUsers,
    AppRoutes.adminGuru,
    AppRoutes.adminSiswa,
    AppRoutes.adminOrangTua,
    AppRoutes.adminKelas,
    AppRoutes.adminMapel,
    AppRoutes.adminJadwal,
    AppRoutes.adminAbsensi,
    AppRoutes.adminPelanggaran,
    AppRoutes.adminLaporan,
    AppRoutes.adminTugas,
    AppRoutes.adminNilai,
    AppRoutes.adminIzin,
    AppRoutes.adminPiket,
    AppRoutes.ortuAbsensi,
    AppRoutes.ortuNilai,
    AppRoutes.ortuTugas,
    AppRoutes.ortuKedisiplinan,
  ];

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.matchedLocation;
      final isPublic = _publicRoutes.contains(loc);

      // 1. Tunggu init selesai — tampilkan splash
      if (auth.isLoading) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuth = auth.isAuthenticated;

      // 2. Belum login → paksa ke login (semua kondisi !isAuth selain public)
      if (!isAuth) {
        // FIX: sebelumnya hanya cek !isPublic, sekarang return login
        // untuk SEMUA kondisi tidak terauth termasuk setelah logout
        return isPublic ? null : AppRoutes.login;
      }

      // 3. Sudah login & masih di splash/login → arahkan ke home
      if (isAuth && isPublic) {
        return AppRoutes.homeForRole(auth.user?.role);
      }

      // 4. Semua kondisi lain → tidak perlu redirect
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, __) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.editProfile,
            builder: (_, __) => const EditProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.notifikasi,
            builder: (_, __) => const NotifikasiScreen(),
          ),
          GoRoute(
            path: AppRoutes.pengumuman,
            builder: (_, __) => const PengumumanScreen(),
          ),
          GoRoute(
            path: AppRoutes.siswaJadwal,
            builder: (_, __) => const JadwalScreen(),
          ),
          GoRoute(
            path: AppRoutes.siswaAbsensi,
            builder: (_, __) => const AbsensiScreen(),
          ),
          for (final route in comingSoonRoutes)
            GoRoute(
              path: route,
              builder: (_, state) =>
                  ComingSoonScreen(routePath: state.matchedLocation),
            ),
        ],
      ),
    ],
  );
});

// ── Notifier: trigger GoRouter refresh saat auth berubah ──────────────────
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (prev, next) {
      // FIX: trigger redirect setiap kali isAuthenticated berubah
      // termasuk saat logout (isAuthenticated: true → false)
      if (prev?.isLoading != next.isLoading ||
          prev?.isAuthenticated != next.isAuthenticated) {
        notifyListeners();
      }
    });
  }
  final Ref _ref;
}
