// lib/features/kehadiran/screens/ortu_absensi_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/providers/absensi_ortu_provider.dart';
import '../../../data/models/absensi_ortu_model.dart';

// ── Palette (sama dengan dashboard) ──────────────────────────────────────────
class _C {
  static const bg         = Color(0xFFF0F7FF);
  static const surface    = Color(0xFFFFFFFF);
  static const cardBdr    = Color(0xFFD6E8FF);
  static const border     = Color(0xFFD0E2F7);
  static const brand      = Color(0xFF1A6FE8);
  static const brandLight = Color(0xFFE8F1FD);
  static const green      = Color(0xFF10B77F);
  static const greenLight = Color(0xFFE6F9F3);
  static const orange     = Color(0xFFF59E0B);
  static const orangeLight= Color(0xFFFFF7E6);
  static const red        = Color(0xFFD93636);
  static const redLight   = Color(0xFFFFF0F0);
  static const purple     = Color(0xFF8B5CF6);
  static const purpleLight= Color(0xFFF3F0FF);
  static const yellow     = Color(0xFFEAB308);
  static const yellowLight= Color(0xFFFEFCE8);
  static const teal       = Color(0xFF0D9488);
  static const tealLight  = Color(0xFFE6F7F6);
  static const text       = Color(0xFF0D1B38);
  static const text2      = Color(0xFF4B6485);
  static const text3      = Color(0xFFAABDD4);
}

// ── Nama bulan Indonesia ──────────────────────────────────────────────────────
const _kBulan = [
  '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

// ─────────────────────────────────────────────────────────────────────────────
// MAIN SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class OrtuAbsensiScreen extends ConsumerStatefulWidget {
  const OrtuAbsensiScreen({super.key});

  @override
  ConsumerState<OrtuAbsensiScreen> createState() => _OrtuAbsensiScreenState();
}

class _OrtuAbsensiScreenState extends ConsumerState<OrtuAbsensiScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_tab.index == 0) {
      await ref.read(absensiOrtuProvider.notifier).refreshMapel();
    } else {
      await ref.read(absensiOrtuProvider.notifier).refreshGerbang();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(absensiOrtuProvider);

    return Scaffold(
      backgroundColor: _C.bg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            expandedHeight: 130,
            backgroundColor: const Color(0xFF082050),
            foregroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _AppBarBackground(state: state),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: _TabBar(controller: _tab),
            ),
          ),
        ],
        body: RefreshIndicator(
          color: _C.brand,
          onRefresh: _refresh,
          child: TabBarView(
            controller: _tab,
            children: [
              _MapelTab(state: state),
              _GerbangTab(state: state),
            ],
          ),
        ),
      ),
    );
  }
}

// ── AppBar background ─────────────────────────────────────────────────────────
class _AppBarBackground extends StatelessWidget {
  const _AppBarBackground({required this.state});
  final AbsensiOrtuState state;

  @override
  Widget build(BuildContext context) {
    final anak = state.hariIni?.anak ?? state.gerbangHariIni?.anak;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF082050), Color(0xFF0D2D7A), Color(0xFF0F4090)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kehadiran Anak',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4)),
          if (anak != null) ...[
            const SizedBox(height: 4),
            Text(
              '${anak.namaLengkap}${anak.kelas != null ? '  •  ${anak.kelas}' : ''}',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Custom TabBar ─────────────────────────────────────────────────────────────
class _TabBar extends StatelessWidget {
  const _TabBar({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF082050),
      child: TabBar(
        controller: controller,
        indicatorColor: _C.green,
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white54,
        labelStyle: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w500),
        tabs: const [
          Tab(text: 'Absensi Mapel'),
          Tab(text: 'Kehadiran Gerbang'),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TAB 1 — ABSENSI MAPEL
// ─────────────────────────────────────────────────────────────────────────────
class _MapelTab extends ConsumerWidget {
  const _MapelTab({required this.state});
  final AbsensiOrtuState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.mapelLoading && state.hariIni == null) {
      return const _LoadingBody();
    }
    if (state.mapelError != null && state.hariIni == null) {
      return _ErrorBody(
        message: state.mapelError!,
        onRetry: () => ref.read(absensiOrtuProvider.notifier).refreshMapel(),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // ── Selector anak (jika lebih dari 1) ────────────────────────────
        if ((state.hariIni?.anakList.length ?? 0) > 1) ...[
          _AnakSelector(
            anakList: state.hariIni!.anakList,
            selectedId: state.selectedSiswaId ?? state.hariIni!.anak.id,
            onSelect: (id) =>
                ref.read(absensiOrtuProvider.notifier).changeAnak(id),
          ),
          const SizedBox(height: 12),
        ],

        // ── Status hari ini ───────────────────────────────────────────────
        _MapelHariIniCard(data: state.hariIni),
        const SizedBox(height: 12),

        // ── Rekap bulan ───────────────────────────────────────────────────
        _MapelRekapCard(
          rekap: state.rekapMapel,
          bulan: state.bulan,
          tahun: state.tahun,
          onPeriodeChange: (b, t) =>
              ref.read(absensiOrtuProvider.notifier).changePeriode(b, t),
        ),
        const SizedBox(height: 12),

        // ── Filter status + riwayat ───────────────────────────────────────
        _MapelRiwayatCard(
          data: state.riwayatMapel,
          filterStatus: state.filterStatus,
          onFilterChange: (s) =>
              ref.read(absensiOrtuProvider.notifier).changeFilterStatus(s),
        ),
      ],
    );
  }
}

// ── Status Mapel Hari Ini ─────────────────────────────────────────────────────
class _MapelHariIniCard extends StatelessWidget {
  const _MapelHariIniCard({this.data});
  final AbsensiMapelHariIni? data;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Absensi Pelajaran Hari Ini',
      icon: Icons.fingerprint,
      child: data == null || data!.absensiHariIni.isEmpty
          ? _emptyRow('Belum ada catatan absensi hari ini')
          : Column(
              children: data!.absensiHariIni.asMap().entries.map((e) {
                final item   = e.value;
                final isLast = e.key == data!.absensiHariIni.length - 1;
                return _AbsensiRow(item: item, isLast: isLast);
              }).toList(),
            ),
    );
  }

  Widget _emptyRow(String msg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          const Icon(Icons.info_outline, color: _C.text3, size: 18),
          const SizedBox(width: 8),
          Text(msg, style: const TextStyle(color: _C.text2, fontSize: 13)),
        ]),
      );
}

class _AbsensiRow extends StatelessWidget {
  const _AbsensiRow({required this.item, required this.isLast});
  final AbsensiMapelItem item;
  final bool isLast;

  Color _color(String s) => switch (s) {
        'hadir' => _C.green,
        'telat' => _C.yellow,
        'izin'  => _C.brand,
        'sakit' => _C.orange,
        'alfa'  => _C.red,
        _       => _C.text3,
      };

  Color _bg(String s) => switch (s) {
        'hadir' => _C.greenLight,
        'telat' => _C.yellowLight,
        'izin'  => _C.brandLight,
        'sakit' => _C.orangeLight,
        'alfa'  => _C.redLight,
        _       => _C.bg,
      };

  @override
  Widget build(BuildContext context) {
    final c = _color(item.status);
    final bg = _bg(item.status);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: _C.border))),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
          child: Center(
            child: Text(item.statusLabel[0],
                style: TextStyle(
                    color: c,
                    fontWeight: FontWeight.w800,
                    fontSize: 14)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.mataPelajaran ?? '—',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _C.text)),
              if (item.jamMasuk != null)
                Text('Masuk: ${item.jamMasuk}',
                    style: const TextStyle(fontSize: 11, color: _C.text2)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: c.withOpacity(0.2))),
          child: Text(item.statusLabel,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: c)),
        ),
      ]),
    );
  }
}

// ── Rekap Mapel Card ──────────────────────────────────────────────────────────
class _MapelRekapCard extends StatelessWidget {
  const _MapelRekapCard({
    this.rekap,
    required this.bulan,
    required this.tahun,
    required this.onPeriodeChange,
  });
  final AbsensiMapelRekap? rekap;
  final int bulan, tahun;
  final void Function(int, int) onPeriodeChange;

  @override
  Widget build(BuildContext context) {
    final r = rekap?.rekap;
    return _CardShell(
      title: 'Rekap ${_kBulan[bulan]} $tahun',
      icon: Icons.calendar_month_outlined,
      trailing: _PeriodePicker(
          bulan: bulan, tahun: tahun, onChanged: onPeriodeChange),
      child: Column(
        children: [
          Row(children: [
            _RekapPill('Hadir',  r?.hadir ?? 0, _C.green,  _C.greenLight),
            _RekapPill('Izin',   r?.izin  ?? 0, _C.brand,  _C.brandLight),
            _RekapPill('Sakit',  r?.sakit ?? 0, _C.orange, _C.orangeLight),
            _RekapPill('Alfa',   r?.alfa  ?? 0, _C.red,    _C.redLight),
          ]),
          // Rekap per mapel
          if (rekap != null && rekap!.rekapPerMapel.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: _C.border),
            const SizedBox(height: 8),
            ...rekap!.rekapPerMapel.map((m) => _RekapMapelRow(item: m)),
          ],
        ],
      ),
    );
  }
}

class _RekapMapelRow extends StatelessWidget {
  const _RekapMapelRow({required this.item});
  final RekapPerMapel item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(
          child: Text(item.namaMapel,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _C.text)),
        ),
        _MiniPill('${item.hadir}H', _C.green),
        const SizedBox(width: 4),
        _MiniPill('${item.alfa}A', _C.red),
      ]),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(99)),
        child: Text(label,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color)),
      );
}

// ── Riwayat Mapel Card ────────────────────────────────────────────────────────
class _MapelRiwayatCard extends StatelessWidget {
  const _MapelRiwayatCard({
    this.data,
    this.filterStatus,
    required this.onFilterChange,
  });
  final AbsensiMapelRiwayat? data;
  final String? filterStatus;
  final void Function(String?) onFilterChange;

  static const _statuses = [
    null, 'hadir', 'telat', 'izin', 'sakit', 'alfa',
  ];
  static const _labels = [
    'Semua', 'Hadir', 'Telat', 'Izin', 'Sakit', 'Alfa',
  ];

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Riwayat Absensi',
      icon: Icons.history_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_statuses.length, (i) {
                final isActive = filterStatus == _statuses[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => onFilterChange(_statuses[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: isActive ? _C.brand : _C.brandLight,
                          borderRadius: BorderRadius.circular(99)),
                      child: Text(_labels[i],
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isActive ? Colors.white : _C.brand)),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          // List
          if (data == null || data!.absensi.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('Tidak ada data',
                    style: TextStyle(color: _C.text3, fontSize: 13)),
              ),
            )
          else
            ...data!.absensi.asMap().entries.map((e) {
              final item   = e.value;
              final isLast = e.key == data!.absensi.length - 1;
              return _RiwayatRow(item: item, isLast: isLast);
            }),
          // Total
          if (data != null && data!.total > 0) ...[
            const Divider(color: _C.border),
            Text('Total ${data!.total} catatan',
                style: const TextStyle(
                    fontSize: 11, color: _C.text3)),
          ],
        ],
      ),
    );
  }
}

class _RiwayatRow extends StatelessWidget {
  const _RiwayatRow({required this.item, required this.isLast});
  final AbsensiMapelItem item;
  final bool isLast;

  Color _dotColor(String s) => switch (s) {
        'hadir' => _C.green,
        'telat' => _C.yellow,
        'izin'  => _C.brand,
        'sakit' => _C.orange,
        'alfa'  => _C.red,
        _       => _C.text3,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: _C.border))),
      child: Row(children: [
        Container(
          width: 8, height: 8,
          margin: const EdgeInsets.only(right: 10, top: 2),
          decoration: BoxDecoration(
              color: _dotColor(item.status),
              shape: BoxShape.circle),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.tanggal ?? '—',
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _C.text)),
              Text(item.mataPelajaran ?? '—',
                  style: const TextStyle(
                      fontSize: 11, color: _C.text2)),
            ],
          ),
        ),
        Text(item.statusLabel,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _dotColor(item.status))),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TAB 2 — KEHADIRAN GERBANG
// ─────────────────────────────────────────────────────────────────────────────
class _GerbangTab extends ConsumerWidget {
  const _GerbangTab({required this.state});
  final AbsensiOrtuState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.gerbangLoading && state.gerbangHariIni == null) {
      return const _LoadingBody();
    }
    if (state.gerbangError != null && state.gerbangHariIni == null) {
      return _ErrorBody(
        message: state.gerbangError!,
        onRetry: () => ref.read(absensiOrtuProvider.notifier).refreshGerbang(),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // ── Selector anak ─────────────────────────────────────────────────
        if ((state.gerbangHariIni?.anakList.length ?? 0) > 1) ...[
          _AnakSelector(
            anakList: state.gerbangHariIni!.anakList,
            selectedId: state.selectedSiswaId ?? state.gerbangHariIni!.anak.id,
            onSelect: (id) =>
                ref.read(absensiOrtuProvider.notifier).changeAnak(id),
          ),
          const SizedBox(height: 12),
        ],

        // ── Status masuk/pulang hari ini ──────────────────────────────────
        _GerbangHariIniCard(data: state.gerbangHariIni),
        const SizedBox(height: 12),

        // ── Rekap gerbang ─────────────────────────────────────────────────
        _GerbangRekapCard(
          rekap: state.rekapGerbang,
          bulan: state.bulan,
          tahun: state.tahun,
          onPeriodeChange: (b, t) =>
              ref.read(absensiOrtuProvider.notifier).changePeriode(b, t),
        ),
        const SizedBox(height: 12),

        // ── Riwayat gerbang ───────────────────────────────────────────────
        _GerbangRiwayatCard(data: state.riwayatGerbang),
      ],
    );
  }
}

// ── Status Gerbang Hari Ini ───────────────────────────────────────────────────
class _GerbangHariIniCard extends StatelessWidget {
  const _GerbangHariIniCard({this.data});
  final GerbangHariIni? data;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Status Gerbang Hari Ini',
      icon: Icons.sensor_door_outlined,
      child: Row(children: [
        Expanded(
          child: _GerbangStatusBox(
            label: 'Masuk',
            scan: data?.scanMasuk,
            sudah: data?.sudahMasuk ?? false,
            color: _C.green,
            bg: _C.greenLight,
            icon: Icons.login_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _GerbangStatusBox(
            label: 'Pulang',
            scan: data?.scanPulang,
            sudah: data?.sudahPulang ?? false,
            color: _C.brand,
            bg: _C.brandLight,
            icon: Icons.logout_rounded,
          ),
        ),
      ]),
    );
  }
}

class _GerbangStatusBox extends StatelessWidget {
  const _GerbangStatusBox({
    required this.label,
    required this.scan,
    required this.sudah,
    required this.color,
    required this.bg,
    required this.icon,
  });
  final String label;
  final GerbangScanItem? scan;
  final bool sudah;
  final Color color, bg;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sudah ? bg : _C.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: sudah ? color.withOpacity(0.25) : _C.border,
            width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: sudah ? color : _C.text3, size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: sudah ? color : _C.text3)),
          ]),
          const SizedBox(height: 8),
          Text(
            sudah ? (scan?.jamFormatted ?? '—') : 'Belum',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: sudah ? color : _C.text3),
          ),
          if (sudah && scan?.tanggalScan != null)
            Text(scan!.tanggalScan!,
                style: const TextStyle(fontSize: 10.5, color: _C.text3)),
        ],
      ),
    );
  }
}

// ── Rekap Gerbang Card ────────────────────────────────────────────────────────
class _GerbangRekapCard extends StatelessWidget {
  const _GerbangRekapCard({
    this.rekap,
    required this.bulan,
    required this.tahun,
    required this.onPeriodeChange,
  });
  final GerbangRekap? rekap;
  final int bulan, tahun;
  final void Function(int, int) onPeriodeChange;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Rekap ${_kBulan[bulan]} $tahun',
      icon: Icons.calendar_month_outlined,
      trailing: _PeriodePicker(
          bulan: bulan, tahun: tahun, onChanged: onPeriodeChange),
      child: Column(
        children: [
          Row(children: [
            _RekapPill('Hari Masuk',  rekap?.totalHariMasuk  ?? 0, _C.green, _C.greenLight),
            _RekapPill('Hari Pulang', rekap?.totalHariPulang ?? 0, _C.brand, _C.brandLight),
            _RekapPill('Total Scan',  rekap?.totalScan       ?? 0, _C.purple, _C.purpleLight),
          ]),
          // Calendar-like day list
          if (rekap != null && rekap!.hariPerTanggal.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: _C.border),
            const SizedBox(height: 8),
            ...rekap!.hariPerTanggal.map((h) => _HariGerbangRow(item: h)),
          ],
        ],
      ),
    );
  }
}

class _HariGerbangRow extends StatelessWidget {
  const _HariGerbangRow({required this.item});
  final HariGerbang item;

  @override
  Widget build(BuildContext context) {
    // Format tanggal dd/MM
    final parts = item.tanggal.split('-');
    final label = parts.length == 3 ? '${parts[2]}/${parts[1]}' : item.tanggal;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        SizedBox(
          width: 40,
          child: Text(label,
              style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _C.text2,
                  fontFamily: 'monospace')),
        ),
        const SizedBox(width: 8),
        _GerbangChip(
          label: item.masuk != null ? item.masuk!.jamFormatted : '—',
          color: item.masuk != null ? _C.green : _C.text3,
          icon: Icons.login_rounded,
        ),
        const SizedBox(width: 6),
        _GerbangChip(
          label: item.pulang != null ? item.pulang!.jamFormatted : '—',
          color: item.pulang != null ? _C.brand : _C.text3,
          icon: Icons.logout_rounded,
        ),
      ]),
    );
  }
}

class _GerbangChip extends StatelessWidget {
  const _GerbangChip({
    required this.label,
    required this.color,
    required this.icon,
  });
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(6)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontFamily: 'monospace')),
        ]),
      );
}

// ── Riwayat Gerbang Card ──────────────────────────────────────────────────────
class _GerbangRiwayatCard extends StatelessWidget {
  const _GerbangRiwayatCard({this.data});
  final GerbangRiwayat? data;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Riwayat Scan Gerbang',
      icon: Icons.history_rounded,
      child: data == null || data!.riwayat.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('Belum ada data scan gerbang',
                    style: TextStyle(color: _C.text3, fontSize: 13)),
              ),
            )
          : Column(
              children: data!.riwayat.asMap().entries.map((e) {
                final item   = e.value;
                final isLast = e.key == data!.riwayat.length - 1;
                return _GerbangRiwayatRow(item: item, isLast: isLast);
              }).toList(),
            ),
    );
  }
}

class _GerbangRiwayatRow extends StatelessWidget {
  const _GerbangRiwayatRow({required this.item, required this.isLast});
  final GerbangScanItem item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isMasuk = item.tipe == 'masuk';
    final color   = isMasuk ? _C.green : _C.brand;
    final icon    = isMasuk ? Icons.login_rounded : Icons.logout_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: _C.border))),
      child: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.tanggalScan ?? '—',
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _C.text)),
              if (item.keterangan != null && item.keterangan!.isNotEmpty)
                Text(item.keterangan!,
                    style: const TextStyle(fontSize: 11, color: _C.text2)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(isMasuk ? 'Masuk' : 'Pulang',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: color)),
            Text(item.jamFormatted,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _C.text,
                    fontFamily: 'monospace')),
          ],
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

// ── Anak Selector ─────────────────────────────────────────────────────────────
class _AnakSelector extends StatelessWidget {
  const _AnakSelector({
    required this.anakList,
    required this.selectedId,
    required this.onSelect,
  });
  final List<AnakInfo> anakList;
  final int selectedId;
  final void Function(int) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _C.cardBdr, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pilih Anak',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _C.text2)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: anakList.map((a) {
              final isActive = a.id == selectedId;
              return GestureDetector(
                onTap: () => onSelect(a.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                      color: isActive ? _C.brand : _C.brandLight,
                      borderRadius: BorderRadius.circular(99)),
                  child: Text(a.namaLengkap,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isActive ? Colors.white : _C.brand)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Periode Picker ────────────────────────────────────────────────────────────
class _PeriodePicker extends StatelessWidget {
  const _PeriodePicker({
    required this.bulan,
    required this.tahun,
    required this.onChanged,
  });
  final int bulan, tahun;
  final void Function(int, int) onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pick(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: _C.brandLight,
            borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('${_kBulan[bulan].substring(0, 3)} $tahun',
              style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _C.brand)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down, color: _C.brand, size: 16),
        ]),
      ),
    );
  }

  Future<void> _pick(BuildContext ctx) async {
    int selBulan = bulan;
    int selTahun = tahun;

    await showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx2, setModal) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: _C.border,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 14),
              const Text('Pilih Periode',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _C.text)),
              const SizedBox(height: 16),
              // Tahun
              Row(children: [
                IconButton(
                    onPressed: () => setModal(() => selTahun--),
                    icon: const Icon(Icons.chevron_left, color: _C.brand)),
                Expanded(
                  child: Text('$selTahun',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _C.text)),
                ),
                IconButton(
                    onPressed: () => setModal(() => selTahun++),
                    icon: const Icon(Icons.chevron_right, color: _C.brand)),
              ]),
              const SizedBox(height: 10),
              // Bulan grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8),
                itemCount: 12,
                itemBuilder: (_, i) {
                  final m       = i + 1;
                  final isActive = m == selBulan;
                  return GestureDetector(
                    onTap: () => setModal(() => selBulan = m),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: isActive ? _C.brand : _C.brandLight,
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(_kBulan[m].substring(0, 3),
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? Colors.white
                                  : _C.brand)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx2);
                    onChanged(selBulan, selTahun);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: _C.brand,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text('Terapkan',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Rekap Pill ────────────────────────────────────────────────────────────────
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
            color: bg, borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Text('$value',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: _C.text2)),
        ]),
      ),
    );
  }
}

// ── Card Shell ────────────────────────────────────────────────────────────────
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
    this.titleColor = _C.text,
  });
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;
  final Color titleColor;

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
          Row(children: [
            Container(
              width: 28, height: 28,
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
            if (trailing != null) trailing!,
          ]),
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

// ── Loading Body ──────────────────────────────────────────────────────────────
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: List.generate(
        3,
        (i) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: i == 0 ? 100 : 160,
          decoration: BoxDecoration(
              color: _C.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _C.cardBdr, width: 0.8)),
          child: const Center(
              child: CircularProgressIndicator(
                  color: _C.brand, strokeWidth: 2)),
        ),
      ),
    );
  }
}

// ── Error Body ────────────────────────────────────────────────────────────────
class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: _C.red, size: 40),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _C.red, fontSize: 13.5)),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Coba Lagi'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: _C.red,
                  side: const BorderSide(color: _C.red),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
            ),
          ],
        ),
      ),
    );
  }
}