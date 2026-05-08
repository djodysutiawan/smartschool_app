// lib/features/jadwal/screens/jadwal_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/jadwal_provider.dart';
import '../../../data/models/jadwal_model.dart';

// ── Design tokens — selaras dengan dashboard_screen.dart ──────────────────
class _JC {
  static const bg = Color(0xFFF0F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const cardBdr = Color(0xFFD6E8FF);
  static const border = Color(0xFFD0E2F7);

  static const brand = Color(0xFF1A6FE8);
  static const brandLight = Color(0xFFE8F1FD);
  static const brandDim = Color(0xFF1259C4);

  static const green = Color(0xFF10B77F);
  static const greenLight = Color(0xFFE6F9F3);

  static const orange = Color(0xFFF59E0B);
  static const orangeLight = Color(0xFFFFF7E6);
  static const red = Color(0xFFD93636);
  static const redLight = Color(0xFFFFF0F0);
  static const yellow = Color(0xFFEAB308);
  static const yellowLight = Color(0xFFFEFCE8);

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFFAABDD4);
  static const text4 = Color(0xFFCFDDEE);
}

// ══════════════════════════════════════════════════════════════════════════
class JadwalScreen extends ConsumerWidget {
  const JadwalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(jadwalProvider);

    return Scaffold(
      backgroundColor: _JC.bg,
      body: RefreshIndicator(
        color: _JC.brand,
        onRefresh: () => ref.read(jadwalProvider.notifier).fetch(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Hero header (sama dengan dashboard) ──────────────────────
            SliverToBoxAdapter(child: _JadwalHeroHeader()),

            // ── Tab hari ─────────────────────────────────────────────────
            if (state.data != null)
              SliverToBoxAdapter(
                child: _HariTabSection(
                  hariList: state.data!.hariList,
                  hariIni: state.data!.hariIni,
                  selectedHari: state.selectedHari,
                  onSelect: (h) =>
                      ref.read(jadwalProvider.notifier).selectHari(h),
                ),
              ),

            // ── Info hari ini ─────────────────────────────────────────────
            if (state.data != null && state.selectedHari == state.data!.hariIni)
              SliverToBoxAdapter(
                child: _HariIniBanner(jamSekarang: state.data!.jamSekarang),
              ),

            // ── Konten ───────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                child: state.isLoading
                    ? const _LoadingView()
                    : state.error != null
                        ? _ErrorView(
                            message: state.error!,
                            onRetry: () =>
                                ref.read(jadwalProvider.notifier).fetch(),
                          )
                        : state.data != null
                            ? _JadwalList(
                                jadwal: state.jadwalForSelectedHari,
                                jamSekarang: state.data!.jamSekarang,
                                isHariIni:
                                    state.selectedHari == state.data!.hariIni,
                              )
                            : const SizedBox(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// HERO HEADER — sama struktur dengan dashboard hero
// ══════════════════════════════════════════════════════════════════════════
class _JadwalHeroHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
    const days = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu'
    ];
    final hariIni = days[now.weekday % 7];
    final tanggal = '${now.day} ${months[now.month]} ${now.year}';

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
          // Dot pattern — identik dengan dashboard
          Positioned.fill(child: CustomPaint(painter: _DotPatternPainter())),
          // Glow kanan atas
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
          // Glow kiri bawah — green accent seperti dashboard
          Positioned(
            bottom: -30,
            left: -20,
            child: Container(
              width: 140,
              height: 140,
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
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top row: icon + judul + badge ─────────────────────
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.28)),
                        ),
                        child: const Icon(Icons.calendar_month_outlined,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jadwal Pelajaran',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            Text(
                              'Lihat jadwal per hari',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // ── Info hari & tanggal ────────────────────────────────
                  Row(
                    children: [
                      // Hari ini pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF1A6FE8),
                              Color(0xFF10B77F),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              hariIni,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        tanggal,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 12,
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
}

// ══════════════════════════════════════════════════════════════════════════
// HARI TAB SECTION
// ══════════════════════════════════════════════════════════════════════════
class _HariTabSection extends StatelessWidget {
  const _HariTabSection({
    required this.hariList,
    required this.hariIni,
    required this.selectedHari,
    required this.onSelect,
  });

  final List<String> hariList;
  final String hariIni;
  final String selectedHari;
  final ValueChanged<String> onSelect;

  String _label(String hari) => switch (hari) {
        'senin' => 'Senin',
        'selasa' => 'Selasa',
        'rabu' => 'Rabu',
        'kamis' => 'Kamis',
        'jumat' => "Jum'at",
        'sabtu' => 'Sabtu',
        _ => hari,
      };

  String _short(String hari) => switch (hari) {
        'senin' => 'Sen',
        'selasa' => 'Sel',
        'rabu' => 'Rab',
        'kamis' => 'Kam',
        'jumat' => "Jum",
        'sabtu' => 'Sab',
        _ => hari.substring(0, 3),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _JC.surface,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Label seksi ──────────────────────────────────────────────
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
                'Pilih Hari',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _JC.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // ── Tab pills ────────────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: hariList.map((hari) {
                final isSelected = hari == selectedHari;
                final isToday = hari == hariIni;
                return GestureDetector(
                  onTap: () => onSelect(hari),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFF1A6FE8), Color(0xFF1259C4)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected
                          ? null
                          : isToday
                              ? _JC.brandLight
                              : _JC.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? _JC.brand
                            : isToday
                                ? _JC.brand.withOpacity(0.35)
                                : _JC.border,
                        width: isToday && !isSelected ? 1.5 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: _JC.brand.withOpacity(0.28),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _short(hari),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? _JC.brand
                                    : _JC.text2,
                            fontSize: 13,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        if (isToday) ...[
                          const SizedBox(height: 4),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : _JC.brand,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// HARI INI BANNER
// ══════════════════════════════════════════════════════════════════════════
class _HariIniBanner extends StatelessWidget {
  const _HariIniBanner({required this.jamSekarang});
  final String jamSekarang;

  @override
  Widget build(BuildContext context) {
    final jam =
        jamSekarang.length >= 5 ? jamSekarang.substring(0, 5) : jamSekarang;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _JC.brandLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _JC.brand.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _JC.brand.withOpacity(0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.access_time_rounded,
                color: _JC.brand, size: 16),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hari Ini',
                style: TextStyle(
                  color: _JC.brand,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                'Sekarang pukul $jam',
                style: const TextStyle(
                  color: _JC.brand,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
              ),
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Text(
              'LIVE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// JADWAL LIST
// ══════════════════════════════════════════════════════════════════════════
class _JadwalList extends StatelessWidget {
  const _JadwalList({
    required this.jadwal,
    required this.jamSekarang,
    required this.isHariIni,
  });

  final List<JadwalItem> jadwal;
  final String jamSekarang;
  final bool isHariIni;

  @override
  Widget build(BuildContext context) {
    if (jadwal.isEmpty) return const _EmptyJadwal();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        // ── Label seksi ─────────────────────────────────────────────────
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
            Text(
              '${jadwal.length} Mata Pelajaran',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _JC.text,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _JC.brandLight,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '${jadwal.length} sesi',
                style: const TextStyle(
                  color: _JC.brand,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...jadwal.asMap().entries.map((e) {
          final item = e.value;
          final isOngoing = isHariIni && item.isOngoing(jamSekarang);
          final isFinished = isHariIni && item.isFinished(jamSekarang);
          return _JadwalCard(
            item: item,
            isOngoing: isOngoing,
            isFinished: isFinished,
            isHariIni: isHariIni,
            index: e.key,
          );
        }),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// JADWAL CARD — redesain selaras dashboard
// ══════════════════════════════════════════════════════════════════════════
class _JadwalCard extends StatelessWidget {
  const _JadwalCard({
    required this.item,
    required this.isOngoing,
    required this.isFinished,
    required this.isHariIni,
    required this.index,
  });

  final JadwalItem item;
  final bool isOngoing;
  final bool isFinished;
  final bool isHariIni;
  final int index;

  // Warna accent rotasi per kartu (selaras token dashboard)
  Color _accentColor() {
    if (isOngoing) return _JC.green;
    if (isFinished) return _JC.text4;
    final colors = [
      _JC.brand,
      const Color(0xFF8B5CF6),
      const Color(0xFF0D9488),
      _JC.orange,
      _JC.brand,
      const Color(0xFFEC4899),
    ];
    return colors[index % colors.length];
  }

  Color _accentBg() {
    if (isOngoing) return _JC.greenLight;
    if (isFinished) return const Color(0xFFF5F8FC);
    final colors = [
      _JC.brandLight,
      const Color(0xFFF3F0FF),
      const Color(0xFFE6F7F6),
      _JC.orangeLight,
      _JC.brandLight,
      const Color(0xFFFCE7F3),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();
    final accentBg = _accentBg();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _JC.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOngoing
              ? _JC.green.withOpacity(0.35)
              : isFinished
                  ? _JC.border
                  : _JC.cardBdr,
          width: isOngoing ? 1.5 : 0.8,
        ),
        boxShadow: isOngoing
            ? [
                BoxShadow(
                  color: _JC.green.withOpacity(0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: _JC.brand.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // ── Kolom waktu ───────────────────────────────────────────
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Text(
                    item.jamMulaiShort,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isFinished ? _JC.text4 : _JC.text2,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 12,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: _JC.border,
                  ),
                  Text(
                    item.jamSelesaiShort,
                    style: TextStyle(
                      fontSize: 11,
                      color: isFinished ? _JC.text4 : _JC.text3,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            // ── Accent bar vertikal — gradient selaras dashboard ──────
            Container(
              width: 3,
              height: 52,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                gradient: isOngoing
                    ? const LinearGradient(
                        colors: [Color(0xFF10B77F), Color(0xFF0D9488)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : isFinished
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                color: isFinished ? _JC.text4 : null,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            // ── Konten utama ──────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.mataPelajaran?.nama ?? 'Mata Pelajaran',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isFinished ? _JC.text3 : _JC.text,
                            height: 1.2,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Status badge
                      if (isOngoing)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF10B77F), Color(0xFF0D9488)],
                            ),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.circle, color: Colors.white, size: 5),
                              SizedBox(width: 4),
                              Text(
                                'Berlangsung',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (isFinished && isHariIni)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F5FB),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: _JC.border),
                          ),
                          child: const Text(
                            'Selesai',
                            style: TextStyle(
                              color: _JC.text3,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // ── Info guru & ruang ───────────────────────────────
                  Row(
                    children: [
                      if (item.guru != null) ...[
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: accentBg,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Icon(Icons.person_outline,
                              size: 11, color: accent),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            item.guru!.nama,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isFinished ? _JC.text4 : _JC.text2,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      if (item.ruang != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: accentBg,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Icon(Icons.room_outlined,
                              size: 11, color: accent),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.ruang!.nama,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isFinished ? _JC.text4 : _JC.text2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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
}

// ══════════════════════════════════════════════════════════════════════════
// EMPTY STATE
// ══════════════════════════════════════════════════════════════════════════
class _EmptyJadwal extends StatelessWidget {
  const _EmptyJadwal();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: _JC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _JC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _JC.brand.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _JC.brand.withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.event_available_outlined,
                color: Colors.white, size: 32),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _JC.brandLight,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: _JC.brand.withOpacity(0.2), width: 0.8),
            ),
            child: const Text(
              'HARI LIBUR',
              style: TextStyle(
                color: _JC.brand,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Tidak Ada Jadwal',
            style: TextStyle(
              color: _JC.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tidak ada pelajaran untuk hari ini.\nNikmati waktu istirahat kamu!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _JC.text2,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// LOADING VIEW — shimmer card seperti dashboard
// ══════════════════════════════════════════════════════════════════════════
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        ...List.generate(
          4,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 82,
            decoration: BoxDecoration(
              color: _JC.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _JC.cardBdr, width: 0.8),
            ),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _JC.brand.withOpacity(0.4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// ERROR VIEW
// ══════════════════════════════════════════════════════════════════════════
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _JC.redLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _JC.red.withOpacity(0.2), width: 0.8),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, color: _JC.red, size: 36),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _JC.red, fontSize: 13),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 15),
            label: const Text('Coba Lagi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _JC.red,
              side: const BorderSide(color: _JC.red),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Dot pattern painter — identik dengan dashboard ─────────────────────────
class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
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
