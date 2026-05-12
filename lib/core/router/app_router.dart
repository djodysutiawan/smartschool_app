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
import '../../features/kehadiran/screens/ortu_absensi_screen.dart';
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

  // Ortu
  static const ortuAbsensi = '/ortu-absensi';
  static const ortuNilai = '/ortu-nilai';
  static const ortuTugas = '/ortu-tugas';
  static const ortuKedisiplinan = '/ortu-kedisiplinan';

  static String homeForRole(String? role) => dashboard;

  static bool isAllowedRole(String? role) =>
      role == 'siswa' || role == 'orang_tua';
}

const _publicRoutes = {AppRoutes.splash, AppRoutes.login};

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  final comingSoonRoutes = [
    AppRoutes.siswaTugas,
    AppRoutes.siswaNilai,
    AppRoutes.siswaMateri,
    AppRoutes.siswaUjian,
    AppRoutes.siswaPelanggaran,
    // AppRoutes.ortuAbsensi — sudah punya screen sendiri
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

      if (auth.isLoading) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuth = auth.isAuthenticated;
      final hasAccess = AppRoutes.isAllowedRole(auth.user?.role);

      if (!isAuth || !hasAccess) {
        return isPublic ? null : AppRoutes.login;
      }

      if (isAuth && hasAccess && isPublic) {
        return AppRoutes.homeForRole(auth.user?.role);
      }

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
          // ── Ortu: Kehadiran ─────────────────────────────────────────────
          GoRoute(
            path: AppRoutes.ortuAbsensi,
            builder: (_, __) => const OrtuAbsensiScreen(),
          ),
          // ── Coming Soon ─────────────────────────────────────────────────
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

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (prev, next) {
      if (prev?.isLoading != next.isLoading ||
          prev?.isAuthenticated != next.isAuthenticated) {
        notifyListeners();
      }
    });
  }
  final Ref _ref;
}
