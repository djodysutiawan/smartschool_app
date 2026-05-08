// lib/features/absensi/screens/absensi_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/providers/absensi_provider.dart';
import '../../../data/models/absensi_model.dart';

// ── Design tokens (selaras _DC dashboard) ─────────────────────────────────
class _AC {
  static const bg = Color(0xFFF0F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const cardBdr = Color(0xFFD6E8FF);
  static const border = Color(0xFFD0E2F7);

  static const brand = Color(0xFF1A6FE8);
  static const brandDim = Color(0xFF1259C4);
  static const brandLight = Color(0xFFE8F1FD);

  static const green = Color(0xFF10B77F);
  static const greenLight = Color(0xFFE6F9F3);
  static const red = Color(0xFFD93636);
  static const redLight = Color(0xFFFFF0F0);
  static const orange = Color(0xFFF59E0B);
  static const orangeLight = Color(0xFFFFF7E6);
  static const yellow = Color(0xFFEAB308);
  static const yellowLight = Color(0xFFFEFCE8);
  static const purple = Color(0xFF8B5CF6);
  static const purpleLight = Color(0xFFF3F0FF);

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFFAABDD4);
  static const text4 = Color(0xFFAABDD4);
}

// ══════════════════════════════════════════════════════════════════════════
class AbsensiScreen extends ConsumerWidget {
  const AbsensiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(absensiProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _AC.bg,
        body: RefreshIndicator(
          color: _AC.brand,
          onRefresh: () => ref.read(absensiProvider.notifier).fetchAll(),
          child: NestedScrollView(
            headerSliverBuilder: (_, __) => [
              // ── Hero Header ────────────────────────────────────
              SliverToBoxAdapter(
                child: _AbsensiHeroHeader(),
              ),
              // ── Sticky Tab Bar ─────────────────────────────────
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(),
              ),
            ],
            body: TabBarView(
              children: [
                _StatusHariIniTab(state: state),
                _RiwayatTab(state: state),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// HERO HEADER — selaras dashboard
// ══════════════════════════════════════════════════════════════════════════
class _AbsensiHeroHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
    final dateStr =
        '${days[now.weekday % 7]}, ${now.day} ${months[now.month]} ${now.year}';

    return Container(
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
            top: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF10B77F).withOpacity(0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.28), width: 0.8),
                    ),
                    child: const Icon(Icons.fact_check_outlined,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Absensi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pantau kehadiranmu',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.22), width: 0.8),
                    ),
                    child: Text(
                      dateStr,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// STICKY TAB BAR DELEGATE
// ══════════════════════════════════════════════════════════════════════════
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 56;
  @override
  double get maxExtent => 56;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: _AC.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: _AC.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _AC.border, width: 0.8),
        ),
        child: TabBar(
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A6FE8), Color(0xFF1259C4)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(9),
            boxShadow: [
              BoxShadow(
                color: _AC.brand.withOpacity(0.28),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          labelColor: Colors.white,
          unselectedLabelColor: _AC.text3,
          labelStyle:
              const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          unselectedLabelStyle:
              const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.today_outlined, size: 14),
                  SizedBox(width: 5),
                  Text('Status Hari Ini'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded, size: 14),
                  SizedBox(width: 5),
                  Text('Riwayat'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_TabBarDelegate old) => false;
}

// ══════════════════════════════════════════════════════════════════════════
// TAB: STATUS HARI INI
// ══════════════════════════════════════════════════════════════════════════
class _StatusHariIniTab extends ConsumerWidget {
  const _StatusHariIniTab({required this.state});
  final AbsensiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoadingStatus) {
      return const _LoadingView();
    }
    if (state.errorStatus != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: _ErrorRetry(
          message: state.errorStatus!,
          onRetry: () => ref.read(absensiProvider.notifier).fetchStatus(),
        ),
      );
    }
    final data = state.statusHariIni;
    if (data == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        children: [
          _StatusHeroCard(data: data),
          if (data.absensiHariIni != null) ...[
            const SizedBox(height: 12),
            _DetailCard(item: data.absensiHariIni!),
          ],
          if (!data.sudahAbsen) ...[
            const SizedBox(height: 12),
            _BelumAbsenInfoCard(),
          ],
        ],
      ),
    );
  }
}

// ── Status hero card ───────────────────────────────────────────────────────
class _StatusHeroCard extends StatelessWidget {
  const _StatusHeroCard({required this.data});
  final AbsensiHariIni data;

  @override
  Widget build(BuildContext context) {
    final status = data.absensiHariIni?.status ?? '';
    final sudah = data.sudahAbsen;

    final (bgColor, iconColor, icon, label, desc) = switch (status) {
      'hadir' => (
          _AC.greenLight,
          _AC.green,
          Icons.check_circle_outline,
          'Hadir',
          'Kehadiranmu sudah tercatat hari ini'
        ),
      'telat' => (
          _AC.yellowLight,
          _AC.yellow,
          Icons.watch_later_outlined,
          'Telat',
          'Kamu tercatat telat hari ini'
        ),
      'izin' => (
          _AC.brandLight,
          _AC.brand,
          Icons.description_outlined,
          'Izin',
          'Kamu sedang izin hari ini'
        ),
      'sakit' => (
          _AC.purpleLight,
          _AC.purple,
          Icons.local_hospital_outlined,
          'Sakit',
          'Kamu sedang sakit hari ini'
        ),
      'alfa' => (
          _AC.redLight,
          _AC.red,
          Icons.cancel_outlined,
          'Alfa',
          'Kamu tidak hadir tanpa keterangan'
        ),
      _ => (
          sudah ? _AC.bg : _AC.surface,
          sudah ? _AC.text3 : _AC.text3,
          sudah ? Icons.help_outline : Icons.pending_outlined,
          sudah ? 'Tercatat' : 'Belum Absen',
          sudah
              ? 'Status kehadiranmu sudah tercatat'
              : 'Kamu belum melakukan absensi hari ini',
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: iconColor.withOpacity(0.2), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: iconColor.withOpacity(0.10),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: iconColor.withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: iconColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            desc,
            style: const TextStyle(fontSize: 13, color: _AC.text2, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Detail card ────────────────────────────────────────────────────────────
class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.item});
  final AbsensiItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AC.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _AC.brand.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header selaras _CardShell
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _AC.brandLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.receipt_long_outlined,
                    color: _AC.brand, size: 14),
              ),
              const SizedBox(width: 10),
              const Text(
                'Detail Absensi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _AC.text,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: _AC.border),
          ),
          _DetailRow(label: 'Tanggal', value: _formatTanggal(item.tanggal)),
          _DetailRow(
            label: 'Jam Masuk',
            value: item.jamMasuk != null ? item.jamMasuk!.substring(0, 5) : '-',
          ),
          _DetailRow(label: 'Metode', value: _labelMetode(item.metode)),
          if (item.kelas != null)
            _DetailRow(label: 'Kelas', value: item.kelas!.nama),
          if (item.mataPelajaran != null)
            _DetailRow(
                label: 'Mata Pelajaran', value: item.mataPelajaran!.nama),
          if (item.catatan != null && item.catatan!.isNotEmpty)
            _DetailRow(label: 'Catatan', value: item.catatan!, isLast: true),
        ],
      ),
    );
  }

  String _labelMetode(String? m) => switch (m) {
        'qr' => 'Scan QR Code',
        'manual' => 'Manual (Guru)',
        _ => m ?? '-',
      };

  String _formatTanggal(String raw) {
    try {
      final dt = DateTime.parse(raw);
      const bulan = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${dt.day} ${bulan[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(
      {required this.label, required this.value, this.isLast = false});
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: _AC.border, width: 0.8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: _AC.text3),
            ),
          ),
          const Text(': ', style: TextStyle(fontSize: 12, color: _AC.text3)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: _AC.text2),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Belum absen info card ──────────────────────────────────────────────────
class _BelumAbsenInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _AC.brandLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AC.brand.withOpacity(0.2), width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _AC.brand.withOpacity(0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.info_outline, color: _AC.brand, size: 16),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Absensi dilakukan melalui scan QR Code yang disediakan oleh guru piket.',
              style: TextStyle(fontSize: 12, color: _AC.brand, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// TAB: RIWAYAT
// ══════════════════════════════════════════════════════════════════════════
class _RiwayatTab extends ConsumerWidget {
  const _RiwayatTab({required this.state});
  final AbsensiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rekap card
          if (state.riwayat != null) ...[
            _RekapCard(rekap: state.riwayat!.rekap),
            const SizedBox(height: 12),
          ],

          // Filter status
          _FilterStatusBar(state: state),
          const SizedBox(height: 8),

          // Filter bulan & tahun
          _FilterBulanTahun(state: state),
          const SizedBox(height: 16),

          // List
          if (state.isLoadingRiwayat)
            const _LoadingView()
          else if (state.errorRiwayat != null)
            _ErrorRetry(
              message: state.errorRiwayat!,
              onRetry: () => ref.read(absensiProvider.notifier).fetchRiwayat(),
            )
          else if (state.riwayat == null || state.riwayat!.absensi.isEmpty)
            const _EmptyRiwayat()
          else ...[
            Row(
              children: [
                Container(
                  width: 4,
                  height: 14,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${state.riwayat!.total} data ditemukan',
                  style: const TextStyle(
                    fontSize: 12,
                    color: _AC.text2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...state.riwayat!.absensi.map((item) => _AbsensiTile(item: item)),
          ],
        ],
      ),
    );
  }
}

// ── Rekap card ─────────────────────────────────────────────────────────────
class _RekapCard extends StatelessWidget {
  const _RekapCard({required this.rekap});
  final AbsensiRekap rekap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AC.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _AC.brand.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header selaras _CardShell
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _AC.brandLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.bar_chart_rounded,
                    color: _AC.brand, size: 14),
              ),
              const SizedBox(width: 10),
              const Text(
                'Rekap Kehadiran',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _AC.text,
                ),
              ),
              const Spacer(),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${rekap.persenHadir}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _AC.green,
                      ),
                    ),
                    const TextSpan(
                      text: ' hadir',
                      style: TextStyle(fontSize: 11, color: _AC.text3),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress bar
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: _AC.bg,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              FractionallySizedBox(
                widthFactor: rekap.total > 0
                    ? (rekap.hadir / rekap.total).clamp(0.0, 1.0)
                    : 0,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B77F), Color(0xFF0D9488)],
                    ),
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      BoxShadow(
                        color: _AC.green.withOpacity(0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Stats pills
          Row(
            children: [
              _RekapPill('Hadir', rekap.hadir, _AC.green, _AC.greenLight),
              const SizedBox(width: 8),
              _RekapPill('Izin', rekap.izin, _AC.brand, _AC.brandLight),
              const SizedBox(width: 8),
              _RekapPill('Sakit', rekap.sakit, _AC.purple, _AC.purpleLight),
              const SizedBox(width: 8),
              _RekapPill('Alfa', rekap.alfa, _AC.red, _AC.redLight),
            ],
          ),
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
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.15), width: 0.8),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w600, color: _AC.text2),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter status bar ──────────────────────────────────────────────────────
class _FilterStatusBar extends ConsumerWidget {
  const _FilterStatusBar({required this.state});
  final AbsensiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusList = state.riwayat?.statusList ??
        ['hadir', 'telat', 'izin', 'sakit', 'alfa'];
    final hasFilter = state.filterStatus != null ||
        state.filterBulan != null ||
        state.filterTahun != null;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (hasFilter)
            GestureDetector(
              onTap: () => ref.read(absensiProvider.notifier).resetFilter(),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: _AC.redLight,
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: _AC.red.withOpacity(0.3), width: 0.8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.close_rounded, size: 12, color: _AC.red),
                    SizedBox(width: 4),
                    Text('Reset',
                        style: TextStyle(
                            fontSize: 11,
                            color: _AC.red,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ...statusList.map((s) {
            final isSelected = state.filterStatus == s;
            final (color, bg) = _statusStyle(s);
            return GestureDetector(
              onTap: () => ref
                  .read(absensiProvider.notifier)
                  .setFilter(status: isSelected ? null : s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? color : _AC.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? color : _AC.border,
                    width: 0.8,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      _statusIcon(s),
                      size: 11,
                      color: isSelected ? Colors.white : _AC.text3,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _capitalize(s),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : _AC.text2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  (Color, Color) _statusStyle(String s) => switch (s) {
        'hadir' => (_AC.green, _AC.greenLight),
        'telat' => (_AC.yellow, _AC.yellowLight),
        'izin' => (_AC.brand, _AC.brandLight),
        'sakit' => (_AC.purple, _AC.purpleLight),
        'alfa' => (_AC.red, _AC.redLight),
        _ => (_AC.text3, _AC.bg),
      };

  IconData _statusIcon(String s) => switch (s) {
        'hadir' => Icons.check_circle_outline,
        'telat' => Icons.watch_later_outlined,
        'izin' => Icons.description_outlined,
        'sakit' => Icons.local_hospital_outlined,
        'alfa' => Icons.cancel_outlined,
        _ => Icons.help_outline,
      };

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ── Filter bulan & tahun ───────────────────────────────────────────────────
class _FilterBulanTahun extends ConsumerWidget {
  const _FilterBulanTahun({required this.state});
  final AbsensiState state;

  static const _bulanList = [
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
    'Desember',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tahunList = state.riwayat?.tahunList ?? [];
    return Row(
      children: [
        Expanded(
          child: _StyledDropdown<int>(
            hint: 'Pilih Bulan',
            icon: Icons.calendar_month_outlined,
            value: state.filterBulan,
            items: List.generate(
              12,
              (i) => DropdownMenuItem(
                  value: i + 1, child: Text(_bulanList[i + 1])),
            ),
            onChanged: (v) =>
                ref.read(absensiProvider.notifier).setFilter(bulan: v),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StyledDropdown<int>(
            hint: 'Pilih Tahun',
            icon: Icons.today_outlined,
            value: state.filterTahun,
            items: tahunList
                .map((t) => DropdownMenuItem(value: t, child: Text('$t')))
                .toList(),
            onChanged: (v) =>
                ref.read(absensiProvider.notifier).setFilter(tahun: v),
          ),
        ),
      ],
    );
  }
}

class _StyledDropdown<T> extends StatelessWidget {
  const _StyledDropdown({
    required this.hint,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final String hint;
  final IconData icon;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final isActive = value != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isActive ? _AC.brandLight : _AC.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive ? _AC.brand.withOpacity(0.4) : _AC.border,
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: isActive ? _AC.brand : _AC.text3),
          const SizedBox(width: 6),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                hint: Text(
                  hint,
                  style: const TextStyle(fontSize: 12, color: _AC.text3),
                ),
                isExpanded: true,
                style: const TextStyle(fontSize: 12, color: _AC.text2),
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 16, color: _AC.text3),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Absensi tile ───────────────────────────────────────────────────────────
class _AbsensiTile extends StatelessWidget {
  const _AbsensiTile({required this.item});
  final AbsensiItem item;

  @override
  Widget build(BuildContext context) {
    final (color, bg) = _statusStyle(item.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _AC.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _AC.brand.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left accent bar
          Container(
            width: 3,
            height: 46,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 12),
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: color.withOpacity(0.15), width: 0.8),
            ),
            child: Icon(_statusIcon(item.status), color: color, size: 19),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatTanggal(item.tanggal),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _AC.text,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    if (item.jamMasuk != null) ...[
                      const Icon(Icons.access_time_rounded,
                          size: 10, color: _AC.text3),
                      const SizedBox(width: 3),
                      Text(
                        item.jamMasuk!.substring(0, 5),
                        style: const TextStyle(fontSize: 11, color: _AC.text3),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (item.metode != null) ...[
                      const Icon(Icons.qr_code_rounded,
                          size: 10, color: _AC.text3),
                      const SizedBox(width: 3),
                      Text(
                        _labelMetode(item.metode),
                        style: const TextStyle(fontSize: 11, color: _AC.text3),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: color.withOpacity(0.2), width: 0.8),
            ),
            child: Text(
              _capitalize(item.status),
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _statusStyle(String s) => switch (s) {
        'hadir' => (_AC.green, _AC.greenLight),
        'telat' => (_AC.yellow, _AC.yellowLight),
        'izin' => (_AC.brand, _AC.brandLight),
        'sakit' => (_AC.purple, _AC.purpleLight),
        'alfa' => (_AC.red, _AC.redLight),
        _ => (_AC.text3, _AC.bg),
      };

  IconData _statusIcon(String s) => switch (s) {
        'hadir' => Icons.check_circle_outline,
        'telat' => Icons.watch_later_outlined,
        'izin' => Icons.description_outlined,
        'sakit' => Icons.local_hospital_outlined,
        'alfa' => Icons.cancel_outlined,
        _ => Icons.help_outline,
      };

  String _labelMetode(String? m) => switch (m) {
        'qr' => 'QR Code',
        'manual' => 'Manual',
        _ => m ?? '-',
      };

  String _formatTanggal(String raw) {
    try {
      final dt = DateTime.parse(raw);
      const hari = ['', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      const bulan = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${hari[dt.weekday]}, ${dt.day} ${bulan[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ══════════════════════════════════════════════════════════════════════════
// LOADING / EMPTY / ERROR
// ══════════════════════════════════════════════════════════════════════════
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
        (_) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          height: 76,
          decoration: BoxDecoration(
            color: _AC.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _AC.cardBdr, width: 0.8),
          ),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _AC.brand.withOpacity(0.4),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyRiwayat extends StatelessWidget {
  const _EmptyRiwayat();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
      decoration: BoxDecoration(
        color: _AC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _AC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _AC.brand.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: _AC.brand.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.event_busy_outlined,
                color: Colors.white, size: 28),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak Ada Riwayat',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _AC.text,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tidak ada data absensi yang sesuai\ndengan filter yang dipilih.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: _AC.text2, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _AC.redLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AC.red.withOpacity(0.2), width: 0.8),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, color: _AC.red, size: 36),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _AC.red, fontSize: 13),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: _AC.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _AC.red.withOpacity(0.4), width: 0.8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, size: 15, color: _AC.red),
                  SizedBox(width: 6),
                  Text(
                    'Coba Lagi',
                    style:
                        TextStyle(color: _AC.red, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Dot pattern painter (sama dengan dashboard) ────────────────────────────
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
