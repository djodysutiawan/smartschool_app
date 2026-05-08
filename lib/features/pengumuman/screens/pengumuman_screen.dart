// lib/features/pengumuman/screens/pengumuman_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/providers/pengumuman_provider.dart';
import '../../../data/models/pengumuman_model.dart';

// ── Design tokens — selaras dengan dashboard_screen.dart ──────────────────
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
  static const teal = Color(0xFF0D9488);
  static const tealLight = Color(0xFFE6F7F6);

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFF7A94B0);
  static const text4 = Color(0xFFAABDD4);
}

// ── Kategori / tag warna per target role ──────────────────────────────────
class _RoleStyle {
  final Color color;
  final Color bg;
  final String label;
  const _RoleStyle(this.color, this.bg, this.label);
}

_RoleStyle _roleStyle(String? role) => switch (role) {
      'siswa' => const _RoleStyle(_DC.brand, _DC.brandLight, 'Siswa'),
      'guru' => const _RoleStyle(_DC.teal, _DC.tealLight, 'Guru'),
      'orang_tua' => const _RoleStyle(_DC.green, _DC.greenLight, 'Orang Tua'),
      'admin' => const _RoleStyle(_DC.purple, _DC.purpleLight, 'Admin'),
      _ => const _RoleStyle(_DC.orange, _DC.orangeLight, 'Semua'),
    };

// ══════════════════════════════════════════════════════════════════════════
class PengumumanScreen extends ConsumerStatefulWidget {
  const PengumumanScreen({super.key});

  @override
  ConsumerState<PengumumanScreen> createState() => _PengumumanScreenState();
}

class _PengumumanScreenState extends ConsumerState<PengumumanScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _searchActive = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pengumumanProvider);

    return Scaffold(
      backgroundColor: _DC.bg,
      body: RefreshIndicator(
        color: _DC.brand,
        onRefresh: () => ref.read(pengumumanProvider.notifier).fetch(),
        child: CustomScrollView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Hero header — selaras dengan dashboard ─────────────────
            SliverToBoxAdapter(child: _HeroHeader()),
            // ── Search + stats bar ─────────────────────────────────────
            SliverToBoxAdapter(
              child: _SearchStatsBar(
                controller: _searchCtrl,
                isActive: _searchActive,
                total: state.data?.total,
                query: state.searchQuery,
                onChanged: (v) {
                  setState(() => _searchActive = v.isNotEmpty);
                  if (v.isEmpty) {
                    ref.read(pengumumanProvider.notifier).clearSearch();
                  }
                },
                onSubmitted: (v) =>
                    ref.read(pengumumanProvider.notifier).search(v),
                onClear: () {
                  _searchCtrl.clear();
                  setState(() => _searchActive = false);
                  ref.read(pengumumanProvider.notifier).clearSearch();
                },
              ),
            ),
            // ── Konten ────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: state.isLoading
                  ? _LoadingSliver()
                  : state.error != null
                      ? SliverToBoxAdapter(
                          child: _ErrorCard(
                            message: state.error!,
                            onRetry: () =>
                                ref.read(pengumumanProvider.notifier).fetch(),
                          ),
                        )
                      : state.data == null || state.data!.pengumuman.isEmpty
                          ? SliverToBoxAdapter(
                              child: _EmptyCard(
                                  isSearch: state.searchQuery.isNotEmpty),
                            )
                          : _PengumumanList(
                              items: state.data!.pengumuman,
                              onTap: (item) => _showDetail(context, item),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, PengumumanItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(item: item),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// HERO HEADER — gradient identik dengan dashboard
// ══════════════════════════════════════════════════════════════════════════
class _HeroHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
          // Dot pattern — sama dengan dashboard
          Positioned.fill(child: CustomPaint(painter: _DotPatternPainter())),
          // Circle accent kanan atas
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.white.withOpacity(0.06), Colors.transparent],
                ),
              ),
            ),
          ),
          // Circle accent kiri bawah — teal aksen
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
                    const Color(0xFF10B77F).withOpacity(0.15),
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
              child: Row(
                children: [
                  // Icon container — sama style dengan dashboard menu tile
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.28), width: 0.8),
                    ),
                    child: const Icon(Icons.campaign_outlined,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PENGUMUMAN',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.55),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Informasi Sekolah',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge jumlah pengumuman
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.22), width: 0.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B77F),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Terbaru',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
// SEARCH + STATS BAR
// ══════════════════════════════════════════════════════════════════════════
class _SearchStatsBar extends StatelessWidget {
  const _SearchStatsBar({
    required this.controller,
    required this.isActive,
    required this.total,
    required this.query,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool isActive;
  final int? total;
  final String query;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _DC.surface,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        children: [
          // Search input — selaras gaya dari dashboard _SearchBar
          // FIX: Gunakan TextField langsung dengan InputDecoration penuh
          // agar tap area maksimal dan teks tidak terpotong
          TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            style: const TextStyle(
              fontSize: 14,
              color: _DC.text,
              height: 1.4,
            ),
            decoration: InputDecoration(
              hintText: 'Cari pengumuman...',
              hintStyle: const TextStyle(fontSize: 14, color: _DC.text4),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 14, right: 10),
                child: Icon(
                  Icons.search_rounded,
                  color: isActive ? _DC.brand : _DC.text4,
                  size: 20,
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 56,
              ),
              suffixIcon: isActive
                  ? GestureDetector(
                      onTap: onClear,
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: _DC.text4.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            color: _DC.text3, size: 14),
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: _DC.brandLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.tune_rounded,
                          color: _DC.brand, size: 16),
                    ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 56,
              ),
              filled: true,
              fillColor: const Color(0xFFF5F9FF),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: isActive ? _DC.brand : _DC.border,
                    width: isActive ? 1.2 : 0.8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _DC.border, width: 0.8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _DC.brand, width: 1.5),
              ),
            ),
          ),
          // Info hasil pencarian
          if (total != null && query.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 4,
                  height: 14,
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
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 12, color: _DC.text2),
                    children: [
                      TextSpan(
                        text: '$total ',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: _DC.brand),
                      ),
                      const TextSpan(text: 'hasil untuk '),
                      TextSpan(
                        text: '"$query"',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, color: _DC.text),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// PENGUMUMAN LIST — SliverList
// ══════════════════════════════════════════════════════════════════════════
class _PengumumanList extends StatelessWidget {
  const _PengumumanList({required this.items, required this.onTap});
  final List<PengumumanItem> items;
  final void Function(PengumumanItem) onTap;

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          if (i == 0) return const SizedBox(height: 12);
          final item = items[i - 1];
          return _PengumumanCard(item: item, onTap: () => onTap(item));
        },
        childCount: items.length + 1,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// PENGUMUMAN CARD — desain selaras CardShell dashboard
// ══════════════════════════════════════════════════════════════════════════
class _PengumumanCard extends StatelessWidget {
  const _PengumumanCard({required this.item, required this.onTap});
  final PengumumanItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rs = _roleStyle(item.targetRole);
    final tanggal = _formatTanggal(item.dipublikasikanPada);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
            // ── Header card ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon container — sama style dengan _MenuTile dashboard
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _DC.brandLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _DC.brand.withOpacity(0.13), width: 0.8),
                    ),
                    child: const Icon(Icons.campaign_outlined,
                        color: _DC.brand, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.judul,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _DC.text,
                            height: 1.3,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded,
                                size: 10, color: _DC.text4),
                            const SizedBox(width: 3),
                            Text(
                              tanggal,
                              style: const TextStyle(
                                  fontSize: 11, color: _DC.text4),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right_rounded,
                      color: _DC.text4, size: 18),
                ],
              ),
            ),
            // ── Divider ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Divider(height: 1, color: _DC.border),
            ),
            // ── Isi preview ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Text(
                item.isi,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _DC.text3,
                  height: 1.55,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // ── Footer — target role badge ─────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: rs.bg,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                          color: rs.color.withOpacity(0.2), width: 0.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: rs.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          rs.label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: rs.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: _DC.brandLight,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      'Baca selengkapnya',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: _DC.brand,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTanggal(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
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

// ══════════════════════════════════════════════════════════════════════════
// DETAIL BOTTOM SHEET
// ══════════════════════════════════════════════════════════════════════════
class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.item});
  final PengumumanItem item;

  @override
  Widget build(BuildContext context) {
    final rs = _roleStyle(item.targetRole);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.92,
      minChildSize: 0.45,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: _DC.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Color(0x1A0D1B38),
              blurRadius: 40,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Handle ──────────────────────────────────────────────
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _DC.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 4),
            // ── Header sheet — gradient tipis ────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.campaign_outlined,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PENGUMUMAN',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatTanggalPanjang(item.dipublikasikanPada),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Role badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.2), width: 0.8),
                    ),
                    child: Text(
                      rs.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ── Konten scrollable ────────────────────────────────────
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                children: [
                  // Judul
                  Text(
                    item.judul,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _DC.text,
                      height: 1.3,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Divider dengan aksen gradien — identik _CardShell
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
                        'Isi Pengumuman',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _DC.text2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Isi pengumuman
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _DC.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _DC.border, width: 0.8),
                    ),
                    child: Text(
                      item.isi,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _DC.text2,
                        height: 1.75,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Info chips — mirip _InfoChip dashboard
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.group_outlined,
                        label: 'Untuk: ${rs.label}',
                        color: rs.color,
                        bg: rs.bg,
                      ),
                      const SizedBox(width: 10),
                      _InfoChip(
                        icon: Icons.calendar_month_outlined,
                        label: _formatTanggal(item.dipublikasikanPada),
                        color: _DC.brand,
                        bg: _DC.brandLight,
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

  String _formatTanggal(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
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

  String _formatTanggalPanjang(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const bulan = [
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
      return '${dt.day} ${bulan[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }
}

// ── Info chip — identik dengan dashboard ──────────────────────────────────
class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
  });
  final IconData icon;
  final String label;
  final Color color, bg;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// LOADING — Sliver shimmer identik dashboard
// ══════════════════════════════════════════════════════════════════════════
class _LoadingSliver extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          if (i == 0) return const SizedBox(height: 12);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 150,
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
          );
        },
        childCount: 4,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// EMPTY
// ══════════════════════════════════════════════════════════════════════════
class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.isSearch});
  final bool isSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          color: _DC.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _DC.cardBdr, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: _DC.brand.withOpacity(0.05),
              blurRadius: 24,
              offset: const Offset(0, 8),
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
                    color: _DC.brand.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                isSearch ? Icons.search_off_rounded : Icons.campaign_outlined,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isSearch ? 'Tidak Ada Hasil' : 'Belum Ada Pengumuman',
              style: const TextStyle(
                color: _DC.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isSearch
                  ? 'Coba gunakan kata kunci yang berbeda'
                  : 'Pengumuman dari sekolah akan muncul di sini',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: _DC.text2, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// ERROR
// ══════════════════════════════════════════════════════════════════════════
class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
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
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _DC.red, fontSize: 13),
            ),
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
      ),
    );
  }
}

// ── Dot pattern painter — identik dengan dashboard ────────────────────────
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
