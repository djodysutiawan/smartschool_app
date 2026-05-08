// lib/features/dashboard/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/dashboard_provider.dart';
import '../../../data/models/dashboard_model.dart';

// ── Design tokens ──────────────────────────────────────────────────────────
class _DC {
  static const bg = Color(0xFFF0F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const cardBdr = Color(0xFFD6E8FF);
  static const border = Color(0xFFD0E2F7);

  static const brand = Color(0xFF1A6FE8);
  static const brandDim = Color(0xFF1259C4);
  static const brandLight = Color(0xFFE8F1FD);

  static const green = Color(0xFF10B77F);
  static const greenLight = Color(0xFFE6F9F3);

  static const orange = Color(0xFFF59E0B);
  static const orangeLight = Color(0xFFFFF7E6);
  static const red = Color(0xFFD93636);
  static const redLight = Color(0xFFFFF0F0);
  static const purple = Color(0xFF8B5CF6);
  static const purpleLight = Color(0xFFF3F0FF);
  static const yellow = Color(0xFFEAB308);
  static const yellowLight = Color(0xFFFEFCE8);
  static const teal = Color(0xFF0D9488);
  static const tealLight = Color(0xFFE6F7F6);
  static const pink = Color(0xFFEC4899);
  static const pinkLight = Color(0xFFFCE7F3);

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFFAABDD4);
  static const text4 = Color(0xFFAABDD4);
}

// ══════════════════════════════════════════════════════════════════════════
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listenManual<AuthState>(authProvider, (prev, next) {
        if (!next.isAuthenticated && !next.isLoading && mounted) {
          context.go(AppRoutes.login);
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _handleLogout() {
    final rootContext = context;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: const BoxDecoration(
                color: _DC.redLight,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Column(
                children: [
                  Icon(Icons.logout_rounded, color: _DC.red, size: 40),
                  SizedBox(height: 10),
                  Text('Keluar Akun',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _DC.red)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Apakah kamu yakin ingin keluar dari akun ini?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 13.5, color: _DC.text2, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _DC.text2,
                            side: const BorderSide(color: _DC.border),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Batal',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            Navigator.pop(dialogContext);
                            await ref.read(authProvider.notifier).logout();
                            if (rootContext.mounted) {
                              rootContext.go(AppRoutes.login);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _DC.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Keluar',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIX: Tombol notifikasi sekarang bisa diklik dan navigate ke halaman notifikasi
  void _handleNotifikasi() {
    context.go(AppRoutes.notifikasi);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final state = ref.watch(dashboardProvider);

    if (user == null) return const SizedBox();

    final isLimitedRole = ['admin', 'guru', 'guru_piket'].contains(user.role);

    return Scaffold(
      backgroundColor: _DC.bg,
      body: RefreshIndicator(
        color: _DC.brand,
        onRefresh: () => ref.read(dashboardProvider.notifier).fetch(),
        child: CustomScrollView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _HeroHeader(
                user: user,
                onLogout: _handleLogout,
                // FIX: notifikasi badge count dari state
                notifCount: _getNotifCount(state, user.role),
                onNotifikasi: _handleNotifikasi,
              ),
            ),
            SliverToBoxAdapter(child: _SearchBar()),
            // ── Menu Utama ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _MainMenuSection(role: user.role),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            // ── Konten dashboard ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                child: isLimitedRole
                    ? _ComingSoonDashboard(role: user.role)
                    : state.isLoading
                        ? const _LoadingShimmer()
                        : state.error != null
                            ? _ErrorCard(
                                message: state.error!,
                                onRetry: () => ref
                                    .read(dashboardProvider.notifier)
                                    .fetch(),
                              )
                            : _RoleContent(role: user.role, state: state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIX: Ambil jumlah notifikasi belum dibaca dari state sesuai role
  int _getNotifCount(DashboardState state, String role) {
    return switch (role) {
      'siswa' => state.siswaDashboard?.unreadNotifikasi ?? 0,
      'orang_tua' => state.orangTuaDashboard?.unreadNotifikasi ?? 0,
      _ => 0,
    };
  }
}

// ══════════════════════════════════════════════════════════════════════════
// HERO HEADER
// ══════════════════════════════════════════════════════════════════════════
class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.user,
    required this.onLogout,
    required this.onNotifikasi,
    this.notifCount = 0,
  });

  final dynamic user; // UserModel
  final VoidCallback onLogout;
  final VoidCallback onNotifikasi;
  final int notifCount;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi';
    if (h < 15) return 'Selamat Siang';
    if (h < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  // FIX: Ambil initial dengan aman — hindari RangeError jika displayName kosong
  String _safeInitial(String? name) {
    final n = (name ?? '').trim();
    if (n.isEmpty) return 'U';
    return n[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF082050),
            Color(0xFF0D2D7A),
            Color(0xFF0F4090),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotPatternPainter())),
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.white.withOpacity(0.06), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF10B77F).withOpacity(0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // FIX: Avatar dengan null-safe initial
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.28)),
                        ),
                        child: Center(
                          child: Text(
                            _safeInitial(user.displayName),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              // FIX: null-safe displayName
                              (user.displayName ?? '').isNotEmpty
                                  ? user.displayName
                                  : (user.name ?? ''),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                                letterSpacing: -0.3,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // FIX: Tombol notifikasi sekarang navigate ke halaman notifikasi
                      _HeaderIconBtn(
                        icon: Icons.notifications_outlined,
                        badge: notifCount > 0,
                        badgeCount: notifCount,
                        onTap: onNotifikasi,
                      ),
                      const SizedBox(width: 8),
                      _HeaderIconBtn(
                        icon: Icons.logout_rounded,
                        onTap: onLogout,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.22),
                              width: 0.8),
                        ),
                        child: Text(
                          _roleLabel(user.role ?? ''),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _roleLabel(String role) => switch (role) {
        'siswa' => 'Siswa',
        'guru' => 'Guru',
        'guru_piket' => 'Guru Piket',
        'admin' => 'Admin',
        'orang_tua' => 'Orang Tua',
        _ => role,
      };

  String _formatDate() {
    final now = DateTime.now();
    const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return '${days[now.weekday % 7]}, ${now.day} ${months[now.month]} ${now.year}';
  }
}

class _HeaderIconBtn extends StatelessWidget {
  const _HeaderIconBtn({
    required this.icon,
    required this.onTap,
    this.badge = false,
    this.badgeCount = 0,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool badge;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.18), width: 0.8),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 19),
            if (badge)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: badgeCount > 9 ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B77F),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: badgeCount > 0
                      ? Center(
                          child: Text(
                            badgeCount > 9 ? '9+' : '$badgeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// SEARCH BAR
// ══════════════════════════════════════════════════════════════════════════
class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: _DC.surface,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: GestureDetector(
        // FIX: Search bar bisa diklik (bisa tambahkan navigate ke search screen)
        onTap: () {
          // TODO: context.go(AppRoutes.search);
        },
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F9FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _DC.border, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: _DC.brand.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(Icons.search_rounded, color: _DC.text3, size: 17),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Cari informasi...',
                    style: TextStyle(color: _DC.text3, fontSize: 14)),
              ),
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _DC.brandLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    const Icon(Icons.tune_rounded, color: _DC.brand, size: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// MAIN MENU SECTION
// ══════════════════════════════════════════════════════════════════════════
class _MenuEntry {
  const _MenuEntry({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.route,
    this.badge,
  });
  final String label;
  final IconData icon;
  final Color color, bg;
  final String route;
  final String? badge;
}

class _MainMenuSection extends StatelessWidget {
  const _MainMenuSection({required this.role});
  final String role;

  List<_MenuEntry> _menus(BuildContext context) => switch (role) {
        'siswa' => [
            _MenuEntry(
                label: 'Jadwal',
                icon: Icons.calendar_month_outlined,
                color: _DC.brand,
                bg: _DC.brandLight,
                route: AppRoutes.siswaJadwal),
            _MenuEntry(
                label: 'Absensi',
                icon: Icons.fingerprint,
                color: _DC.green,
                bg: _DC.greenLight,
                route: AppRoutes.siswaAbsensi),
            _MenuEntry(
                label: 'Materi',
                icon: Icons.menu_book_outlined,
                color: _DC.purple,
                bg: _DC.purpleLight,
                route: AppRoutes.siswaMateri),
            _MenuEntry(
                label: 'Tugas',
                icon: Icons.assignment_outlined,
                color: _DC.orange,
                bg: _DC.orangeLight,
                route: AppRoutes.siswaTugas),
            _MenuEntry(
                label: 'Ujian',
                icon: Icons.quiz_outlined,
                color: _DC.teal,
                bg: _DC.tealLight,
                route: AppRoutes.siswaUjian),
            _MenuEntry(
                label: 'Nilai',
                icon: Icons.bar_chart_rounded,
                color: _DC.green,
                bg: _DC.greenLight,
                route: AppRoutes.siswaNilai),
            _MenuEntry(
                label: 'Disiplin',
                icon: Icons.warning_amber_outlined,
                color: _DC.red,
                bg: _DC.redLight,
                route: AppRoutes.siswaPelanggaran),
            _MenuEntry(
                label: 'Notifikasi',
                icon: Icons.notifications_outlined,
                color: _DC.pink,
                bg: _DC.pinkLight,
                route: AppRoutes.notifikasi),
            _MenuEntry(
                label: 'Pengumuman',
                icon: Icons.campaign_outlined,
                color: _DC.orange,
                bg: _DC.orangeLight,
                route: AppRoutes.pengumuman),
            _MenuEntry(
                label: 'Profil',
                icon: Icons.person_outline,
                color: _DC.text2,
                bg: _DC.bg,
                route: AppRoutes.profile),
          ],
        'guru' => [
            _MenuEntry(
                label: 'Jadwal',
                icon: Icons.calendar_month_outlined,
                color: _DC.brand,
                bg: _DC.brandLight,
                route: AppRoutes.guruJadwal),
            _MenuEntry(
                label: 'Absensi Kelas',
                icon: Icons.fact_check_outlined,
                color: _DC.green,
                bg: _DC.greenLight,
                route: AppRoutes.guruAbsensi),
            _MenuEntry(
                label: 'Materi',
                icon: Icons.menu_book_outlined,
                color: _DC.purple,
                bg: _DC.purpleLight,
                route: AppRoutes.siswaMateri),
            _MenuEntry(
                label: 'Buat Tugas',
                icon: Icons.assignment_outlined,
                color: _DC.orange,
                bg: _DC.orangeLight,
                route: AppRoutes.guruTugas),
            _MenuEntry(
                label: 'Nilai',
                icon: Icons.grade_outlined,
                color: _DC.teal,
                bg: _DC.tealLight,
                route: AppRoutes.guruNilai),
            _MenuEntry(
                label: 'Ujian',
                icon: Icons.quiz_outlined,
                color: _DC.brand,
                bg: _DC.brandLight,
                route: AppRoutes.guruUjian),
            _MenuEntry(
                label: 'Jurnal',
                icon: Icons.book_outlined,
                color: _DC.pink,
                bg: _DC.pinkLight,
                route: AppRoutes.guruJurnal),
            _MenuEntry(
                label: 'Notifikasi',
                icon: Icons.notifications_outlined,
                color: _DC.orange,
                bg: _DC.orangeLight,
                route: AppRoutes.notifikasi),
            _MenuEntry(
                label: 'Pengumuman',
                icon: Icons.campaign_outlined,
                color: _DC.purple,
                bg: _DC.purpleLight,
                route: AppRoutes.pengumuman),
            _MenuEntry(
                label: 'Profil',
                icon: Icons.person_outline,
                color: _DC.text2,
                bg: _DC.bg,
                route: AppRoutes.profile),
          ],
        'guru_piket' => [
            _MenuEntry(
                label: 'Check-In Piket',
                icon: Icons.shield_outlined,
                color: _DC.brand,
                bg: _DC.brandLight,
                route: AppRoutes.piketLog),
            _MenuEntry(
                label: 'Pelanggaran',
                icon: Icons.warning_outlined,
                color: _DC.red,
                bg: _DC.redLight,
                route: AppRoutes.piketPelanggaran),
            _MenuEntry(
                label: 'Izin Keluar',
                icon: Icons.exit_to_app_outlined,
                color: _DC.orange,
                bg: _DC.orangeLight,
                route: AppRoutes.piketIzin),
            _MenuEntry(
                label: 'Laporan Harian',
                icon: Icons.description_outlined,
                color: _DC.green,
                bg: _DC.greenLight,
                route: AppRoutes.piketLaporan),
            _MenuEntry(
                label: 'Notifikasi',
                icon: Icons.notifications_outlined,
                color: _DC.purple,
                bg: _DC.purpleLight,
                route: AppRoutes.notifikasi),
            _MenuEntry(
                label: 'Profil',
                icon: Icons.person_outline,
                color: _DC.text2,
                bg: _DC.bg,
                route: AppRoutes.profile),
          ],
        'admin' => [
            _MenuEntry(
                label: 'Data Guru',
                icon: Icons.school_outlined,
                color: _DC.brand,
                bg: _DC.brandLight,
                route: AppRoutes.adminGuru),
            _MenuEntry(
                label: 'Data Siswa',
                icon: Icons.groups_outlined,
                color: _DC.green,
                bg: _DC.greenLight,
                route: AppRoutes.adminSiswa),
            _MenuEntry(
                label: 'Data Kelas',
                icon: Icons.class_outlined,
                color: _DC.purple,
                bg: _DC.purpleLight,
                route: AppRoutes.adminKelas),
            _MenuEntry(
                label: 'Jadwal',
                icon: Icons.calendar_month_outlined,
                color: _DC.teal,
                bg: _DC.tealLight,
                route: AppRoutes.adminJadwal),
            _MenuEntry(
                label: 'Laporan',
                icon: Icons.analytics_outlined,
                color: _DC.orange,
                bg: _DC.orangeLight,
                route: AppRoutes.adminLaporan),
            _MenuEntry(
                label: 'Notifikasi',
                icon: Icons.notifications_outlined,
                color: _DC.pink,
                bg: _DC.pinkLight,
                route: AppRoutes.notifikasi),
            _MenuEntry(
                label: 'Profil',
                icon: Icons.person_outline,
                color: _DC.text2,
                bg: _DC.bg,
                route: AppRoutes.profile),
          ],
        _ /* orang_tua */ => [
            _MenuEntry(
                label: 'Kehadiran',
                icon: Icons.check_circle_outline,
                color: _DC.green,
                bg: _DC.greenLight,
                route: AppRoutes.ortuAbsensi),
            _MenuEntry(
                label: 'Nilai Anak',
                icon: Icons.bar_chart_rounded,
                color: _DC.brand,
                bg: _DC.brandLight,
                route: AppRoutes.ortuNilai),
            _MenuEntry(
                label: 'Tugas Anak',
                icon: Icons.assignment_outlined,
                color: _DC.orange,
                bg: _DC.orangeLight,
                route: AppRoutes.ortuTugas),
            _MenuEntry(
                label: 'Kedisiplinan',
                icon: Icons.warning_amber_outlined,
                color: _DC.red,
                bg: _DC.redLight,
                route: AppRoutes.ortuKedisiplinan),
            _MenuEntry(
                label: 'Notifikasi',
                icon: Icons.notifications_outlined,
                color: _DC.purple,
                bg: _DC.purpleLight,
                route: AppRoutes.notifikasi),
            _MenuEntry(
                label: 'Pengumuman',
                icon: Icons.campaign_outlined,
                color: _DC.teal,
                bg: _DC.tealLight,
                route: AppRoutes.pengumuman),
            _MenuEntry(
                label: 'Profil',
                icon: Icons.person_outline,
                color: _DC.text2,
                bg: _DC.bg,
                route: AppRoutes.profile),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final menus = _menus(context);

    // FIX: Pastikan primary tidak lebih dari yang tersedia untuk mencegah RangeError
    final totalMenus = menus.length;
    final primaryCount = totalMenus >= 8 ? 8 : totalMenus;
    final primary = menus.take(primaryCount).toList();
    final secondary = menus.skip(primaryCount).toList();

    return Container(
      color: _DC.surface,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header seksi ───────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Menu Utama',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _DC.text,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // FIX: GridView dengan children yang sudah dibatasi — tidak akan RangeError
          // Karena primary.length selalu <= 8
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            childAspectRatio: 0.88,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: primary.map((m) => _MenuTile(menu: m)).toList(),
          ),

          // ── Seksi lainnya (jika ada) ───────────────────────────────────
          if (secondary.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _DC.text3,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Lainnya',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _DC.text2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: secondary.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) => _MenuChip(menu: secondary[i]),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Menu tile (grid utama) ─────────────────────────────────────────────────
class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.menu});
  final _MenuEntry menu;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(menu.route),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: menu.bg,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: menu.color.withOpacity(0.13), width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: menu.color.withOpacity(0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(menu.icon, color: menu.color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            menu.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: _DC.text2,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Menu chip (lainnya — horizontal scroll) ────────────────────────────────
class _MenuChip extends StatelessWidget {
  const _MenuChip({required this.menu});
  final _MenuEntry menu;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(menu.route),
      child: Container(
        width: 90,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: menu.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: menu.color.withOpacity(0.15), width: 0.8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(menu.icon, color: menu.color, size: 22),
            const SizedBox(height: 5),
            Text(
              menu.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: menu.color,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// ROLE CONTENT ROUTER
// ══════════════════════════════════════════════════════════════════════════
class _RoleContent extends StatelessWidget {
  const _RoleContent({required this.role, required this.state});
  final String role;
  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    return switch (role) {
      'siswa' => _SiswaDashboard(data: state.siswaDashboard),
      'orang_tua' => _OrangTuaDashboard(data: state.orangTuaDashboard),
      _ => _ComingSoonDashboard(role: role),
    };
  }
}

// ══════════════════════════════════════════════════════════════════════════
// COMING SOON
// ══════════════════════════════════════════════════════════════════════════
class _ComingSoonDashboard extends StatelessWidget {
  const _ComingSoonDashboard({required this.role});
  final String role;

  @override
  Widget build(BuildContext context) {
    final roleLabel = switch (role) {
      'admin' => 'Admin',
      'guru' => 'Guru',
      'guru_piket' => 'Guru Piket',
      _ => role,
    };

    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          decoration: BoxDecoration(
            color: _DC.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _DC.cardBdr, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: _DC.brand.withOpacity(0.06),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: _DC.brand.withOpacity(0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.rocket_launch_outlined,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(height: 24),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: _DC.brandLight,
                  borderRadius: BorderRadius.circular(99),
                  border:
                      Border.all(color: _DC.brand.withOpacity(0.2), width: 0.8),
                ),
                child: const Text(
                  'COMING SOON',
                  style: TextStyle(
                    color: _DC.brand,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dashboard $roleLabel',
                style: const TextStyle(
                  color: _DC.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Fitur dashboard khusus untuk role ini\nsedang dalam tahap pengembangan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _DC.text2, fontSize: 13.5, height: 1.6),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  _ProgressDot(color: _DC.green, label: 'Desain'),
                  _ProgressLine(),
                  _ProgressDot(color: _DC.brand, label: 'Dev'),
                  _ProgressLine(active: false),
                  _ProgressDot(color: _DC.text3, label: 'Rilis', active: false),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: const [
            _InfoChip(
                icon: Icons.update_rounded,
                label: 'Update berkala',
                color: _DC.brand,
                bg: _DC.brandLight),
            SizedBox(width: 10),
            _InfoChip(
                icon: Icons.verified_outlined,
                label: 'Segera tersedia',
                color: _DC.green,
                bg: _DC.greenLight),
          ],
        ),
      ],
    );
  }
}

class _ProgressDot extends StatelessWidget {
  const _ProgressDot(
      {required this.color, required this.label, this.active = true});
  final Color color;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: active ? color : _DC.bg,
            shape: BoxShape.circle,
            border: Border.all(
                color: active ? color : _DC.border, width: active ? 0 : 1),
          ),
          child: Icon(Icons.check_rounded,
              color: active ? Colors.white : _DC.text3, size: 16),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: active ? color : _DC.text3)),
      ],
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({this.active = true});
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: 40,
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: active ? _DC.green : _DC.border,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(
      {required this.icon,
      required this.label,
      required this.color,
      required this.bg});
  final IconData icon;
  final String label;
  final Color color, bg;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// SISWA DASHBOARD
// ══════════════════════════════════════════════════════════════════════════
class _SiswaDashboard extends StatelessWidget {
  const _SiswaDashboard({this.data});
  final SiswaDashboard? data;

  @override
  Widget build(BuildContext context) {
    // FIX: Jika data null, tampilkan loading shimmer
    if (data == null) return const _LoadingShimmer();

    return Column(
      children: [
        const SizedBox(height: 12),
        // FIX: Stats row siswa — selalu tampil meskipun data 0
        _StatsRow(items: [
          _StatDatum(
            'Kehadiran',
            '${data!.persentaseHadir}%',
            Icons.check_circle_outline,
            _DC.green,
            _DC.greenLight,
          ),
          _StatDatum(
            'Tugas Aktif',
            '${data!.tugasBelumDikumpulkan.length}',
            Icons.assignment_outlined,
            _DC.brand,
            _DC.brandLight,
          ),
          _StatDatum(
            'Rata Nilai',
            data!.rataRataNilai > 0
                ? data!.rataRataNilai.toStringAsFixed(1)
                : '—',
            Icons.bar_chart,
            _DC.purple,
            _DC.purpleLight,
          ),
          _StatDatum(
            'Pelanggaran',
            '${data!.totalPelanggaran}',
            Icons.warning_outlined,
            _DC.red,
            _DC.redLight,
          ),
        ]),
        const SizedBox(height: 12),
        // FIX: Absensi card — tampilkan sesuai data dari server
        _AbsensiHeroCard(absensi: data!.absensiHariIni),
        const SizedBox(height: 12),
        _RekapCard(rekap: data!.rekapBulanIni),
        if (data!.jadwalHariIni.isNotEmpty) ...[
          const SizedBox(height: 12),
          _JadwalCard(jadwal: data!.jadwalHariIni),
        ] else ...[
          const SizedBox(height: 12),
          _EmptyCard(
            icon: Icons.calendar_today_outlined,
            title: 'Jadwal Hari Ini',
            message: 'Tidak ada jadwal pelajaran hari ini',
          ),
        ],
        if (data!.tugasBelumDikumpulkan.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TugasCard(tugas: data!.tugasBelumDikumpulkan),
        ] else ...[
          const SizedBox(height: 12),
          _EmptyCard(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Tugas',
            message: 'Semua tugas sudah dikumpulkan! 🎉',
            color: _DC.green,
            bg: _DC.greenLight,
          ),
        ],
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// ORANG TUA DASHBOARD
// ══════════════════════════════════════════════════════════════════════════
class _OrangTuaDashboard extends StatelessWidget {
  const _OrangTuaDashboard({this.data});
  final OrangTuaDashboard? data;

  @override
  Widget build(BuildContext context) {
    if (data == null) return const _LoadingShimmer();

    return Column(
      children: [
        const SizedBox(height: 12),
        // FIX: Info anak — tampil jika ada nama anak
        if (data!.namaAnak != null && data!.namaAnak!.isNotEmpty)
          _ChildInfoCard(nama: data!.namaAnak!, kelas: data!.kelasAnak),
        if (data!.namaAnak != null && data!.namaAnak!.isNotEmpty)
          const SizedBox(height: 12),
        _StatsRow(items: [
          _StatDatum(
            'Status Absensi',
            data!.absensiHariIni?.statusLabel ?? 'Belum',
            Icons.check_circle_outline,
            _DC.green,
            _DC.greenLight,
          ),
          _StatDatum(
            'Rata Nilai',
            data!.rataRataNilai != null
                ? data!.rataRataNilai!.toStringAsFixed(1)
                : '—',
            Icons.bar_chart,
            _DC.brand,
            _DC.brandLight,
          ),
          _StatDatum(
            'Pelanggaran',
            '${data!.totalPelanggaran}',
            Icons.warning_outlined,
            _DC.red,
            _DC.redLight,
          ),
          _StatDatum(
            'Tugas Aktif',
            '${data!.tugasBelumDikumpulkan.length}',
            Icons.assignment_outlined,
            _DC.orange,
            _DC.orangeLight,
          ),
        ]),
        if (data!.tugasBelumDikumpulkan.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TugasCard(tugas: data!.tugasBelumDikumpulkan),
        ] else ...[
          const SizedBox(height: 12),
          _EmptyCard(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Tugas Anak',
            message: 'Semua tugas anak sudah dikumpulkan! 🎉',
            color: _DC.green,
            bg: _DC.greenLight,
          ),
        ],
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ══════════════════════════════════════════════════════════════════════════

class _ChildInfoCard extends StatelessWidget {
  const _ChildInfoCard({required this.nama, this.kelas});
  final String nama;
  final String? kelas;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D2554), Color(0xFF1A6FE8)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.child_care, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DATA ANAK',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (kelas != null && kelas!.isNotEmpty)
                  Text(
                    kelas!,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.65), fontSize: 12),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 14),
          ),
        ],
      ),
    );
  }
}

class _StatDatum {
  final String label, value;
  final IconData icon;
  final Color color, bg;
  const _StatDatum(this.label, this.value, this.icon, this.color, this.bg);
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.items});
  final List<_StatDatum> items;

  @override
  Widget build(BuildContext context) {
    // FIX: Gunakan Wrap atau grid dengan itemCount yang aman
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.0,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _StatCard(item: items[i]),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});
  final _StatDatum item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _DC.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _DC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _DC.brand.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, color: item.color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.value,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: item.color,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  style: const TextStyle(
                      fontSize: 10,
                      color: _DC.text2,
                      fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AbsensiHeroCard extends StatelessWidget {
  const _AbsensiHeroCard({this.absensi});
  final AbsensiHariIni? absensi;

  @override
  Widget build(BuildContext context) {
    // FIX: Ambil status dengan null-safe — default 'belum' jika null
    final statusStr = absensi?.status ?? '';
    final label = absensi?.statusLabel ?? 'Belum Absen';

    final color = switch (statusStr) {
      'hadir' => _DC.green,
      'telat' => _DC.yellow,
      'izin' => _DC.brand,
      'sakit' => _DC.orange,
      'alfa' => _DC.red,
      _ => _DC.text2,
    };
    final bg = switch (statusStr) {
      'hadir' => _DC.greenLight,
      'telat' => _DC.yellowLight,
      'izin' => _DC.brandLight,
      'sakit' => _DC.orangeLight,
      'alfa' => _DC.redLight,
      _ => _DC.bg,
    };
    final icon = switch (statusStr) {
      'hadir' => Icons.check_circle_rounded,
      'telat' => Icons.schedule_rounded,
      'izin' => Icons.assignment_turned_in_outlined,
      'sakit' => Icons.local_hospital_outlined,
      'alfa' => Icons.cancel_outlined,
      _ => Icons.radio_button_unchecked,
    };

    return _CardShell(
      title: 'Kehadiran Hari Ini',
      icon: Icons.fingerprint,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: color)),
                // FIX: null-safe tanggal
                if (absensi?.tanggal != null && absensi!.tanggal!.isNotEmpty)
                  Text(
                    absensi!.tanggal!,
                    style: const TextStyle(fontSize: 12, color: _DC.text3),
                  )
                else
                  Text(
                    _formatTanggalHariIni(),
                    style: const TextStyle(fontSize: 12, color: _DC.text3),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Text('Detail',
                style: TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
          ),
        ],
      ),
    );
  }

  String _formatTanggalHariIni() {
    final now = DateTime.now();
    const months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return '${now.day} ${months[now.month]} ${now.year}';
  }
}

class _RekapCard extends StatelessWidget {
  const _RekapCard({required this.rekap});
  final RekapAbsensi rekap;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Rekap Bulan Ini',
      icon: Icons.calendar_month_outlined,
      child: Row(
        children: [
          _RekapPill('Hadir', rekap.hadir, _DC.green, _DC.greenLight),
          _RekapPill('Izin', rekap.izin, _DC.brand, _DC.brandLight),
          _RekapPill('Sakit', rekap.sakit, _DC.orange, _DC.orangeLight),
          _RekapPill('Alfa', rekap.alfa, _DC.red, _DC.redLight),
        ],
      ),
    );
  }
}

class _RekapPill extends StatelessWidget {
  const _RekapPill(this.label, this.value, this.color, this.bg);
  final String label;
  final int value;
  final Color color, bg;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text('$value',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _DC.text2)),
          ],
        ),
      ),
    );
  }
}

class _JadwalCard extends StatelessWidget {
  const _JadwalCard({required this.jadwal});
  final List<JadwalItem> jadwal;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Jadwal Hari Ini',
      icon: Icons.calendar_today_outlined,
      child: Column(
        children: jadwal.asMap().entries.map((e) {
          final j = e.value;
          final isLast = e.key == jadwal.length - 1;
          // FIX: Null-safe substring untuk jam
          final jamMulai = _safeTime(j.jamMulai);
          final jamSelesai = _safeTime(j.jamSelesai);

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : const Border(bottom: BorderSide(color: _DC.border)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 42,
                  child: Column(
                    children: [
                      Text(jamMulai,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _DC.text2,
                              fontFamily: 'monospace')),
                      Container(
                          width: 1,
                          height: 10,
                          color: _DC.border,
                          margin: const EdgeInsets.symmetric(vertical: 1)),
                      Text(jamSelesai,
                          style: const TextStyle(
                              fontSize: 10,
                              color: _DC.text3,
                              fontFamily: 'monospace')),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 3,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        j.mataPelajaran ?? '—',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _DC.text),
                      ),
                      Text(
                        '${j.kelas ?? ''} • ${j.ruang ?? ''}',
                        style: const TextStyle(fontSize: 11, color: _DC.text2),
                      ),
                    ],
                  ),
                ),
                if (j.guru != null && j.guru!.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _DC.brandLight,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      j.guru!,
                      style: const TextStyle(
                          fontSize: 9.5,
                          color: _DC.brand,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // FIX: Safe substring untuk waktu — hindari RangeError jika string pendek
  String _safeTime(String? time) {
    if (time == null || time.isEmpty) return '—';
    return time.length >= 5 ? time.substring(0, 5) : time;
  }
}

class _TugasCard extends StatelessWidget {
  const _TugasCard({required this.tugas});
  final List<TugasItem> tugas;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Tugas Belum Dikumpulkan',
      icon: Icons.assignment_late_outlined,
      titleColor: _DC.orange,
      child: Column(
        children: tugas.asMap().entries.map((e) {
          final t = e.value;
          final isLast = e.key == tugas.length - 1;
          // FIX: Null-safe batasWaktu substring
          final batasWaktu = _safeBatasWaktu(t.batasWaktu);

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : const Border(bottom: BorderSide(color: _DC.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _DC.orangeLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.assignment_outlined,
                      color: _DC.orange, size: 17),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.judul.isNotEmpty ? t.judul : 'Tugas',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _DC.text),
                      ),
                      if (t.mataPelajaran != null &&
                          t.mataPelajaran!.isNotEmpty)
                        Text(t.mataPelajaran!,
                            style: const TextStyle(
                                fontSize: 11, color: _DC.text2)),
                    ],
                  ),
                ),
                if (batasWaktu != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _DC.redLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      batasWaktu,
                      style: const TextStyle(
                          fontSize: 10,
                          color: _DC.red,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // FIX: Null-safe batas waktu
  String? _safeBatasWaktu(String? batasWaktu) {
    if (batasWaktu == null || batasWaktu.isEmpty) return null;
    return batasWaktu.length > 10 ? batasWaktu.substring(0, 10) : batasWaktu;
  }
}

// FIX: Widget baru untuk state kosong/empty
class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.message,
    this.color = _DC.text2,
    this.bg = _DC.bg,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.15), width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color)),
                const SizedBox(height: 2),
                Text(message,
                    style: const TextStyle(fontSize: 12, color: _DC.text2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Card Shell ──────────────────────────────────────────────────────────────
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.title,
    required this.icon,
    required this.child,
    this.titleColor = _DC.text,
  });
  final String title;
  final IconData icon;
  final Widget child;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _DC.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _DC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _DC.brand.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _DC.brandLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: _DC.brand, size: 14),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: titleColor)),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded,
                  color: _DC.text3, size: 18),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: _DC.border),
          ),
          child,
        ],
      ),
    );
  }
}

// ── Loading Shimmer ──────────────────────────────────────────────────────────
class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        ...List.generate(
          3,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: i == 0 ? 90 : 130,
            decoration: BoxDecoration(
              color: _DC.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _DC.cardBdr, width: 0.8),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: _DC.brand,
                strokeWidth: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Error Card ──────────────────────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _DC.redLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _DC.red.withOpacity(0.2), width: 0.8),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, color: _DC.red, size: 36),
          const SizedBox(height: 10),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _DC.red, fontSize: 13)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 15),
            label: const Text('Coba Lagi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _DC.red,
              side: const BorderSide(color: _DC.red),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Dot pattern painter ──────────────────────────────────────────────────────
class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;
    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
