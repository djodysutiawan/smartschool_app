// lib/features/dashboard/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/dashboard_provider.dart';
import '../../../data/models/dashboard_model.dart';
import '../../../data/models/user_model.dart';

// ══════════════════════════════════════════════════════════════════════════
// COLOR PALETTE
// ══════════════════════════════════════════════════════════════════════════
class _C {
  static const bg = Color(0xFFF0F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const cardBdr = Color(0xFFD6E8FF);
  static const border = Color(0xFFD0E2F7);

  static const brand = Color(0xFF1A6FE8);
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
  static const indigo = Color(0xFF4F46E5);
  static const indigoLight = Color(0xFFEEF2FF);

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFFAABDD4);
}

// ══════════════════════════════════════════════════════════════════════════
// MAIN SCREEN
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
                color: _C.redLight,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Column(children: [
                Icon(Icons.logout_rounded, color: _C.red, size: 40),
                SizedBox(height: 10),
                Text('Keluar Akun',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _C.red)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                const Text(
                  'Apakah kamu yakin ingin keluar dari akun ini?',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 13.5, color: _C.text2, height: 1.5),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _C.text2,
                        side: const BorderSide(color: _C.border),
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
                        backgroundColor: _C.red,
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
                ]),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNotifikasi() => context.go(AppRoutes.notifikasi);

  int _getNotifCount(DashboardState state, String role) => switch (role) {
        'siswa' => state.siswaDashboard?.unreadNotifikasi ?? 0,
        'orang_tua' => state.orangTuaDashboard?.unreadNotifikasi ?? 0,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final state = ref.watch(dashboardProvider);

    if (user == null) return const SizedBox();

    return Scaffold(
      backgroundColor: _C.bg,
      body: RefreshIndicator(
        color: _C.brand,
        onRefresh: () => ref.read(dashboardProvider.notifier).fetch(),
        child: CustomScrollView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Hero Header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _HeroHeader(
                user: user,
                onLogout: _handleLogout,
                notifCount: _getNotifCount(state, user.role),
                onNotifikasi: _handleNotifikasi,
              ),
            ),
            // ── Menu Utama (Grid Icon) ────────────────────────────────────
            SliverToBoxAdapter(
              child: _MainMenuSection(role: user.role),
            ),
            // ── Dashboard Content ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                child: state.isLoading
                    ? const _LoadingShimmer()
                    : state.error != null
                        ? _ErrorCard(
                            message: state.error!,
                            onRetry: () =>
                                ref.read(dashboardProvider.notifier).fetch(),
                          )
                        : _RoleContent(role: user.role, state: state),
              ),
            ),
          ],
        ),
      ),
    );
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

  final UserModel user;
  final VoidCallback onLogout, onNotifikasi;
  final int notifCount;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi';
    if (h < 15) return 'Selamat Siang';
    if (h < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String _safeInitial(String? name) {
    final n = (name ?? '').trim();
    return n.isEmpty ? 'U' : n[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final fotoUrl = user.fotoUrl ?? '';
    final hasFoto = fotoUrl.isNotEmpty;
    final inisial = _safeInitial(user.displayName);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF082050), Color(0xFF0D2D7A), Color(0xFF0F4090)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotPatternPainter())),
          // Decorative circles
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  Colors.white.withOpacity(0.06),
                  Colors.transparent
                ]),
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
                gradient: RadialGradient(colors: [
                  const Color(0xFF10B77F).withOpacity(0.18),
                  Colors.transparent
                ]),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    // Avatar
                    Container(
                      width: 46,
                      height: 46,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.28)),
                      ),
                      child: hasFoto
                          ? Image.network(
                              fotoUrl,
                              fit: BoxFit.cover,
                              headers: const {'Cache-Control': 'no-cache'},
                              loadingBuilder: (_, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(
                                      strokeWidth: 1.5, color: Colors.white54),
                                );
                              },
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(inisial,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800)),
                              ),
                            )
                          : Center(
                              child: Text(inisial,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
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
                                fontWeight: FontWeight.w500),
                          ),
                          Text(
                            user.displayName.isNotEmpty
                                ? user.displayName
                                : user.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                                letterSpacing: -0.3),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    _HeaderIconBtn(
                        icon: Icons.notifications_outlined,
                        badge: notifCount > 0,
                        badgeCount: notifCount,
                        onTap: onNotifikasi),
                    const SizedBox(width: 8),
                    _HeaderIconBtn(icon: Icons.logout_rounded, onTap: onLogout),
                  ]),
                  const SizedBox(height: 16),
                  // Role badge + date row
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.22), width: 0.8),
                      ),
                      child: Text(
                        _roleLabel(user.role),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _formatDate(),
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 11.5),
                    ),
                  ]),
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
        'orang_tua' => 'Orang Tua',
        'guru' => 'Guru',
        'guru_piket' => 'Guru Piket',
        'admin' => 'Admin',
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

// ── Header Icon Button ─────────────────────────────────────────────────────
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
                      color: _C.green, borderRadius: BorderRadius.circular(99)),
                  child: badgeCount > 0
                      ? Center(
                          child: Text(
                            badgeCount > 9 ? '9+' : '$badgeCount',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 5,
                                fontWeight: FontWeight.w800),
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
// MAIN MENU SECTION (Grid icon)
// ══════════════════════════════════════════════════════════════════════════
class _MenuEntry {
  const _MenuEntry({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.route,
  });
  final String label;
  final IconData icon;
  final Color color, bg;
  final String route;
}

class _MainMenuSection extends StatelessWidget {
  const _MainMenuSection({required this.role});
  final String role;

  List<_MenuEntry> _menus() => switch (role) {
        'siswa' => [
            _MenuEntry(
                label: 'Jadwal',
                icon: Icons.calendar_month_outlined,
                color: _C.brand,
                bg: _C.brandLight,
                route: AppRoutes.siswaJadwal),
            _MenuEntry(
                label: 'Absensi',
                icon: Icons.fingerprint,
                color: _C.green,
                bg: _C.greenLight,
                route: AppRoutes.siswaAbsensi),
            _MenuEntry(
                label: 'Materi',
                icon: Icons.menu_book_outlined,
                color: _C.purple,
                bg: _C.purpleLight,
                route: AppRoutes.siswaMateri),
            _MenuEntry(
                label: 'Tugas',
                icon: Icons.assignment_outlined,
                color: _C.orange,
                bg: _C.orangeLight,
                route: AppRoutes.siswaTugas),
            _MenuEntry(
                label: 'Ujian',
                icon: Icons.quiz_outlined,
                color: _C.teal,
                bg: _C.tealLight,
                route: AppRoutes.siswaUjian),
            _MenuEntry(
                label: 'Nilai',
                icon: Icons.bar_chart_rounded,
                color: _C.indigo,
                bg: _C.indigoLight,
                route: AppRoutes.siswaNilai),
            _MenuEntry(
                label: 'Disiplin',
                icon: Icons.warning_amber_outlined,
                color: _C.red,
                bg: _C.redLight,
                route: AppRoutes.siswaPelanggaran),
            _MenuEntry(
                label: 'Pengumuman',
                icon: Icons.campaign_outlined,
                color: _C.pink,
                bg: _C.pinkLight,
                route: AppRoutes.pengumuman),
          ],
        _ /* orang_tua */ => [
            _MenuEntry(
                label: 'Kehadiran',
                icon: Icons.check_circle_outline,
                color: _C.green,
                bg: _C.greenLight,
                route: AppRoutes.ortuAbsensi),
            _MenuEntry(
                label: 'Nilai Anak',
                icon: Icons.bar_chart_rounded,
                color: _C.brand,
                bg: _C.brandLight,
                route: AppRoutes.ortuNilai),
            _MenuEntry(
                label: 'Tugas Anak',
                icon: Icons.assignment_outlined,
                color: _C.orange,
                bg: _C.orangeLight,
                route: AppRoutes.ortuTugas),
            _MenuEntry(
                label: 'Kedisiplinan',
                icon: Icons.warning_amber_outlined,
                color: _C.red,
                bg: _C.redLight,
                route: AppRoutes.ortuKedisiplinan),
            _MenuEntry(
                label: 'Pengumuman',
                icon: Icons.campaign_outlined,
                color: _C.teal,
                bg: _C.tealLight,
                route: AppRoutes.pengumuman),
            _MenuEntry(
                label: 'Notifikasi',
                icon: Icons.notifications_outlined,
                color: _C.purple,
                bg: _C.purpleLight,
                route: AppRoutes.notifikasi),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final menus = _menus();
    return Container(
      color: _C.surface,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: 'Menu Utama'),
          const SizedBox(height: 14),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            childAspectRatio: 0.88,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: menus.map((m) => _MenuTile(menu: m)).toList(),
          ),
        ],
      ),
    );
  }
}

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
                    offset: const Offset(0, 3)),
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
                color: _C.text2,
                height: 1.2),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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
  Widget build(BuildContext context) => switch (role) {
        'siswa' => _SiswaDashboard(data: state.siswaDashboard),
        'orang_tua' => _OrangTuaDashboard(data: state.orangTuaDashboard),
        _ => const SizedBox(),
      };
}

// ══════════════════════════════════════════════════════════════════════════
// SISWA DASHBOARD
// ══════════════════════════════════════════════════════════════════════════
class _SiswaDashboard extends StatelessWidget {
  const _SiswaDashboard({this.data});
  final SiswaDashboard? data;

  @override
  Widget build(BuildContext context) {
    if (data == null) return const _LoadingShimmer();

    return Column(children: [
      const SizedBox(height: 12),

      // ── 4 stat cards ──────────────────────────────────────────────────
      _StatsRow(items: [
        _StatDatum('Kehadiran', '${data!.persentaseHadir}%',
            Icons.check_circle_outline, _C.green, _C.greenLight),
        _StatDatum('Tugas Aktif', '${data!.tugasBelumDikumpulkan.length}',
            Icons.assignment_outlined, _C.orange, _C.orangeLight),
        _StatDatum(
            'Rata Nilai',
            data!.rataRataNilai > 0
                ? data!.rataRataNilai.toStringAsFixed(1)
                : '—',
            Icons.bar_chart,
            _C.purple,
            _C.purpleLight),
        _StatDatum('Pelanggaran', '${data!.totalPelanggaran}',
            Icons.warning_outlined, _C.red, _C.redLight),
      ]),
      const SizedBox(height: 12),

      // ── Absensi hari ini ──────────────────────────────────────────────
      _AbsensiHeroCard(absensi: data!.absensiHariIni),
      const SizedBox(height: 12),

      // ── Rekap bulan ini ───────────────────────────────────────────────
      _RekapCard(rekap: data!.rekapBulanIni),
      const SizedBox(height: 12),

      // ── Jadwal hari ini ───────────────────────────────────────────────
      if (data!.jadwalHariIni.isNotEmpty)
        _JadwalCard(jadwal: data!.jadwalHariIni)
      else
        _EmptyCard(
            icon: Icons.calendar_today_outlined,
            title: 'Jadwal Hari Ini',
            message: 'Tidak ada jadwal pelajaran hari ini'),
      const SizedBox(height: 12),

      // ── Tugas belum dikumpulkan ───────────────────────────────────────
      if (data!.tugasBelumDikumpulkan.isNotEmpty)
        _TugasCard(
          tugas: data!.tugasBelumDikumpulkan,
          onLihatSemua: () => context.go(AppRoutes.siswaTugas),
        )
      else
        _EmptyCard(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Tugas',
            message: 'Semua tugas sudah dikumpulkan! 🎉',
            color: _C.green,
            bg: _C.greenLight),

      // ── Quick link section ────────────────────────────────────────────
      const SizedBox(height: 12),
      _QuickLinkRow(role: 'siswa'),
    ]);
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

    return Column(children: [
      const SizedBox(height: 12),

      // ── Info anak ─────────────────────────────────────────────────────
      if (data!.namaAnak != null && data!.namaAnak!.isNotEmpty) ...[
        _ChildInfoCard(
            nama: data!.namaAnak!,
            kelas: data!.kelasAnak,
            jumlahAnak: data!.jumlahAnak),
        const SizedBox(height: 12),
      ],

      // ── 4 stat cards ──────────────────────────────────────────────────
      _StatsRow(items: [
        _StatDatum('Status Absen', data!.absensiHariIni?.statusLabel ?? 'Belum',
            Icons.check_circle_outline, _C.green, _C.greenLight),
        _StatDatum(
            'Rata Nilai',
            data!.rataRataNilai != null
                ? data!.rataRataNilai!.toStringAsFixed(1)
                : '—',
            Icons.bar_chart,
            _C.brand,
            _C.brandLight),
        _StatDatum('Pelanggaran', '${data!.totalPelanggaran}',
            Icons.warning_outlined, _C.red, _C.redLight),
        _StatDatum('Tugas Aktif', '${data!.tugasBelumDikumpulkan.length}',
            Icons.assignment_outlined, _C.orange, _C.orangeLight),
      ]),
      const SizedBox(height: 12),

      // ── Absensi hari ini ──────────────────────────────────────────────
      _AbsensiHeroCard(absensi: data!.absensiHariIni, isOrtu: true),
      const SizedBox(height: 12),

      // ── Rekap absensi bulan ini ───────────────────────────────────────
      if (data!.rekapAbsensiBulanIni.isNotEmpty) ...[
        _RekapOrtuCard(rekapList: data!.rekapAbsensiBulanIni),
        const SizedBox(height: 12),
      ],

      // ── Tugas belum dikumpulkan ───────────────────────────────────────
      if (data!.tugasBelumDikumpulkan.isNotEmpty)
        _TugasCard(
          tugas: data!.tugasBelumDikumpulkan,
          titleOverride: 'Tugas Anak Belum Dikumpulkan',
          onLihatSemua: () => context.go(AppRoutes.ortuTugas),
        )
      else
        _EmptyCard(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Tugas Anak',
            message: 'Semua tugas anak sudah dikumpulkan! 🎉',
            color: _C.green,
            bg: _C.greenLight),

      // ── Quick link section ────────────────────────────────────────────
      const SizedBox(height: 12),
      _QuickLinkRow(role: 'orang_tua'),
    ]);
  }
}

// ══════════════════════════════════════════════════════════════════════════
// QUICK LINK ROW — navigasi cepat di bawah dashboard
// ══════════════════════════════════════════════════════════════════════════
class _QuickLink {
  const _QuickLink(this.label, this.icon, this.color, this.bg, this.route);
  final String label;
  final IconData icon;
  final Color color, bg;
  final String route;
}

class _QuickLinkRow extends StatelessWidget {
  const _QuickLinkRow({required this.role});
  final String role;

  List<_QuickLink> _links() => switch (role) {
        'siswa' => [
            const _QuickLink('Pengumuman', Icons.campaign_outlined, _C.teal,
                _C.tealLight, AppRoutes.pengumuman),
            const _QuickLink('Notifikasi', Icons.notifications_outlined,
                _C.purple, _C.purpleLight, AppRoutes.notifikasi),
            const _QuickLink('Profil', Icons.person_outline, _C.brand,
                _C.brandLight, AppRoutes.profile),
          ],
        _ => [
            const _QuickLink('Pengumuman', Icons.campaign_outlined, _C.teal,
                _C.tealLight, AppRoutes.pengumuman),
            const _QuickLink('Notifikasi', Icons.notifications_outlined,
                _C.purple, _C.purpleLight, AppRoutes.notifikasi),
            const _QuickLink('Profil', Icons.person_outline, _C.brand,
                _C.brandLight, AppRoutes.profile),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final links = _links();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
              color: _C.brand.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: 'Akses Cepat'),
          const SizedBox(height: 14),
          Row(
            children: links.map((l) {
              return Expanded(
                child: GestureDetector(
                  onTap: () => context.go(l.route),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: l.bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: l.color.withOpacity(0.15), width: 0.8),
                        ),
                        child: Icon(l.icon, color: l.color, size: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(l.label,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _C.text2)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ══════════════════════════════════════════════════════════════════════════

// ── Section Title ──────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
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
      Text(title,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _C.text,
              letterSpacing: -0.2)),
    ]);
  }
}

// ── Child Info Card (OrangTua) ─────────────────────────────────────────────
class _ChildInfoCard extends StatelessWidget {
  const _ChildInfoCard({required this.nama, this.kelas, this.jumlahAnak = 1});
  final String nama;
  final String? kelas;
  final int jumlahAnak;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D2554), Color(0xFF1A6FE8)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.child_care, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('DATA ANAK',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2)),
              const SizedBox(height: 2),
              Text(nama,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800)),
              if (kelas != null && kelas!.isNotEmpty)
                Text(kelas!,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.65), fontSize: 12)),
            ],
          ),
        ),
        if (jumlahAnak > 1)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8)),
            child: Text('$jumlahAnak anak',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ),
      ]),
    );
  }
}

// ── Stats Row ──────────────────────────────────────────────────────────────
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
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.1),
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
        color: _C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _C.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
              color: _C.brand.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: item.bg, borderRadius: BorderRadius.circular(10)),
          child: Icon(item.icon, color: item.color, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(item.value,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: item.color,
                      height: 1)),
              const SizedBox(height: 2),
              Text(item.label,
                  style: const TextStyle(
                      fontSize: 10,
                      color: _C.text2,
                      fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Absensi Hero Card ──────────────────────────────────────────────────────
class _AbsensiHeroCard extends StatelessWidget {
  const _AbsensiHeroCard({this.absensi, this.isOrtu = false});
  final AbsensiHariIni? absensi;
  final bool isOrtu;

  @override
  Widget build(BuildContext context) {
    final statusStr = absensi?.status ?? '';
    final label = absensi?.statusLabel ?? 'Belum Absen';

    final color = _statusColor(statusStr);
    final bg = _statusBg(statusStr);
    final icon = _statusIcon(statusStr);

    return _CardShell(
      title: isOrtu ? 'Kehadiran Anak Hari Ini' : 'Kehadiran Hari Ini',
      icon: Icons.fingerprint,
      onTap: isOrtu
          ? () => context.go(AppRoutes.ortuAbsensi)
          : () => context.go(AppRoutes.siswaAbsensi),
      child: Row(children: [
        Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: color)),
              Text(
                absensi?.tanggal?.isNotEmpty == true
                    ? absensi!.tanggal!
                    : _formatTanggalHariIni(),
                style: const TextStyle(fontSize: 12, color: _C.text3),
              ),
              if (absensi?.jamMasuk != null &&
                  absensi!.jamMasuk!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text('Jam masuk: ${absensi!.jamMasuk}',
                    style: const TextStyle(
                        fontSize: 11,
                        color: _C.text2,
                        fontWeight: FontWeight.w500)),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: color.withOpacity(0.2))),
          child: Text('Detail',
              style: TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
        ),
      ]),
    );
  }

  Color _statusColor(String s) => switch (s) {
        'hadir' => _C.green,
        'telat' => _C.yellow,
        'izin' => _C.brand,
        'sakit' => _C.orange,
        'alfa' => _C.red,
        _ => _C.text2,
      };

  Color _statusBg(String s) => switch (s) {
        'hadir' => _C.greenLight,
        'telat' => _C.yellowLight,
        'izin' => _C.brandLight,
        'sakit' => _C.orangeLight,
        'alfa' => _C.redLight,
        _ => _C.bg,
      };

  IconData _statusIcon(String s) => switch (s) {
        'hadir' => Icons.check_circle_rounded,
        'telat' => Icons.schedule_rounded,
        'izin' => Icons.assignment_turned_in_outlined,
        'sakit' => Icons.local_hospital_outlined,
        'alfa' => Icons.cancel_outlined,
        _ => Icons.radio_button_unchecked,
      };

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

// ── Rekap Card (Siswa) ─────────────────────────────────────────────────────
class _RekapCard extends StatelessWidget {
  const _RekapCard({required this.rekap});
  final RekapAbsensi rekap;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Rekap Bulan Ini',
      icon: Icons.calendar_month_outlined,
      child: Row(children: [
        _RekapPill('Hadir', rekap.hadir, _C.green, _C.greenLight),
        _RekapPill('Izin', rekap.izin, _C.brand, _C.brandLight),
        _RekapPill('Sakit', rekap.sakit, _C.orange, _C.orangeLight),
        _RekapPill('Alfa', rekap.alfa, _C.red, _C.redLight),
      ]),
    );
  }
}

// ── Rekap Ortu Card ────────────────────────────────────────────────────────
class _RekapOrtuCard extends StatelessWidget {
  const _RekapOrtuCard({required this.rekapList});
  final List<RekapAbsensiOrtu> rekapList;

  @override
  Widget build(BuildContext context) {
    // Tampilkan rekap anak pertama (index 0)
    final r = rekapList.first;
    return _CardShell(
      title: 'Rekap Kehadiran Bulan Ini',
      icon: Icons.calendar_month_outlined,
      child: Row(children: [
        _RekapPill('Hadir', r.hadir, _C.green, _C.greenLight),
        _RekapPill('Izin', r.izin, _C.brand, _C.brandLight),
        _RekapPill('Sakit', r.sakit, _C.orange, _C.orangeLight),
        _RekapPill('Alfa', r.alfa, _C.red, _C.redLight),
      ]),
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
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Text('$value',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w600, color: _C.text2)),
        ]),
      ),
    );
  }
}

// ── Jadwal Card ────────────────────────────────────────────────────────────
class _JadwalCard extends StatelessWidget {
  const _JadwalCard({required this.jadwal});
  final List<JadwalItem> jadwal;

  String _safeTime(String? t) {
    if (t == null || t.isEmpty) return '—';
    return t.length >= 5 ? t.substring(0, 5) : t;
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan maksimal 5 jadwal agar tidak terlalu panjang
    final displayList = jadwal.length > 5 ? jadwal.sublist(0, 5) : jadwal;

    return _CardShell(
      title: 'Jadwal Hari Ini',
      icon: Icons.calendar_today_outlined,
      onTap: () => context.go(AppRoutes.siswaJadwal),
      child: Column(
        children: displayList.asMap().entries.map((e) {
          final j = e.value;
          final isLast = e.key == displayList.length - 1;
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
                border: isLast
                    ? null
                    : const Border(bottom: BorderSide(color: _C.border))),
            child: Row(children: [
              SizedBox(
                width: 42,
                child: Column(children: [
                  Text(_safeTime(j.jamMulai),
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _C.text2,
                          fontFamily: 'monospace')),
                  Container(
                      width: 1,
                      height: 10,
                      color: _C.border,
                      margin: const EdgeInsets.symmetric(vertical: 1)),
                  Text(_safeTime(j.jamSelesai),
                      style: const TextStyle(
                          fontSize: 10,
                          color: _C.text3,
                          fontFamily: 'monospace')),
                ]),
              ),
              const SizedBox(width: 8),
              Container(
                width: 3,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [_C.brand, _C.green],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(j.mataPelajaran ?? '—',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _C.text)),
                    Text(
                      [
                        if (j.kelas != null && j.kelas!.isNotEmpty) j.kelas!,
                        if (j.ruang != null && j.ruang!.isNotEmpty) j.ruang!,
                      ].join(' • '),
                      style: const TextStyle(fontSize: 11, color: _C.text2),
                    ),
                  ],
                ),
              ),
              if (j.guru != null && j.guru!.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: _C.brandLight,
                      borderRadius: BorderRadius.circular(99)),
                  child: Text(j.guru!,
                      style: const TextStyle(
                          fontSize: 9.5,
                          color: _C.brand,
                          fontWeight: FontWeight.w700)),
                ),
            ]),
          );
        }).toList(),
      ),
    );
  }
}

// ── Tugas Card ─────────────────────────────────────────────────────────────
class _TugasCard extends StatelessWidget {
  const _TugasCard({
    required this.tugas,
    this.titleOverride,
    this.onLihatSemua,
  });
  final List<TugasItem> tugas;
  final String? titleOverride;
  final VoidCallback? onLihatSemua;

  String? _safeBatasWaktu(String? batasWaktu) {
    if (batasWaktu == null || batasWaktu.isEmpty) return null;
    return batasWaktu.length > 10 ? batasWaktu.substring(0, 10) : batasWaktu;
  }

  /// Cek apakah sudah mendekati deadline (< 2 hari)
  bool _isDeadlineNear(String? batasWaktu) {
    if (batasWaktu == null || batasWaktu.isEmpty) return false;
    try {
      final dt = DateTime.parse(batasWaktu);
      final diff = dt.difference(DateTime.now()).inDays;
      return diff <= 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: titleOverride ?? 'Tugas Belum Dikumpulkan',
      icon: Icons.assignment_late_outlined,
      titleColor: _C.orange,
      onTap: onLihatSemua,
      child: Column(
        children: tugas.asMap().entries.map((e) {
          final t = e.value;
          final isLast = e.key == tugas.length - 1;
          final batas = _safeBatasWaktu(t.batasWaktu);
          final isNear = _isDeadlineNear(t.batasWaktu);

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
                border: isLast
                    ? null
                    : const Border(bottom: BorderSide(color: _C.border))),
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: _C.orangeLight,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.assignment_outlined,
                    color: _C.orange, size: 17),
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
                          color: _C.text),
                    ),
                    if (t.mataPelajaran != null && t.mataPelajaran!.isNotEmpty)
                      Text(t.mataPelajaran!,
                          style:
                              const TextStyle(fontSize: 11, color: _C.text2)),
                  ],
                ),
              ),
              if (batas != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: isNear ? _C.redLight : _C.orangeLight,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(batas,
                      style: TextStyle(
                          fontSize: 10,
                          color: isNear ? _C.red : _C.orange,
                          fontWeight: FontWeight.w700)),
                ),
            ]),
          );
        }).toList(),
      ),
    );
  }
}

// ── Empty Card ─────────────────────────────────────────────────────────────
class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.message,
    this.color = _C.text2,
    this.bg = _C.bg,
  });
  final IconData icon;
  final String title, message;
  final Color color, bg;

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
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: color)),
              const SizedBox(height: 2),
              Text(message,
                  style: const TextStyle(fontSize: 12, color: _C.text2)),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Card Shell ─────────────────────────────────────────────────────────────
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.title,
    required this.icon,
    required this.child,
    this.titleColor = _C.text,
    this.onTap,
  });
  final String title;
  final IconData icon;
  final Widget child;
  final Color titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
              color: _C.brand.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Row(children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                    color: _C.brandLight,
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: _C.brand, size: 14),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: titleColor)),
              const Spacer(),
              if (onTap != null)
                const Icon(Icons.chevron_right_rounded,
                    color: _C.text3, size: 18),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: _C.border),
          ),
          child,
        ],
      ),
    );
  }
}

// ── Loading Shimmer ────────────────────────────────────────────────────────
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
                color: _C.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _C.cardBdr, width: 0.8)),
            child: const Center(
                child:
                    CircularProgressIndicator(color: _C.brand, strokeWidth: 2)),
          ),
        ),
      ],
    );
  }
}

// ── Error Card ─────────────────────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: _C.redLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.red.withOpacity(0.2), width: 0.8)),
      child: Column(children: [
        const Icon(Icons.error_outline_rounded, color: _C.red, size: 36),
        const SizedBox(height: 10),
        Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _C.red, fontSize: 13)),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 15),
          label: const Text('Coba Lagi'),
          style: OutlinedButton.styleFrom(
              foregroundColor: _C.red,
              side: const BorderSide(color: _C.red),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10))),
        ),
      ]),
    );
  }
}

// ── Dot Pattern Painter ────────────────────────────────────────────────────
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
