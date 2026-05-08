// lib/features/notifikasi/screens/notifikasi_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/providers/notifikasi_provider.dart';
import '../../../data/models/notifikasi_model.dart';

// ── Design tokens (selaras _DC dashboard) ─────────────────────────────────
class _NC {
  static const bg = Color(0xFFF0F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const cardBdr = Color(0xFFD6E8FF);
  static const border = Color(0xFFD0E2F7);

  static const brand = Color(0xFF1A6FE8);
  static const brandDim = Color(0xFF1259C4);
  static const brandLight = Color(0xFFE8F1FD);
  static const brandLight2 = Color(0xFFD0E2F7);

  static const green = Color(0xFF10B77F);
  static const greenLight = Color(0xFFE6F9F3);
  static const red = Color(0xFFD93636);
  static const redLight = Color(0xFFFFF0F0);
  static const orange = Color(0xFFF59E0B);
  static const orangeLight = Color(0xFFFFF7E6);
  static const purple = Color(0xFF8B5CF6);
  static const purpleLight = Color(0xFFF3F0FF);
  static const teal = Color(0xFF0D9488);
  static const tealLight = Color(0xFFE6F7F6);

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFFAABDD4);
  static const text4 = Color(0xFFAABDD4);
}

// ══════════════════════════════════════════════════════════════════════════
class NotifikasiScreen extends ConsumerWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notifikasiProvider);
    final unread = state.data?.unread ?? 0;

    return Scaffold(
      backgroundColor: _NC.bg,
      body: RefreshIndicator(
        color: _NC.brand,
        onRefresh: () => ref.read(notifikasiProvider.notifier).fetch(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Hero Header ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: _NotifikasiHeroHeader(unread: unread),
            ),

            // ── Filter bar ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: _FilterBar(
                filterStatus: state.filterStatus,
                unread: unread,
                onFilter: (f) =>
                    ref.read(notifikasiProvider.notifier).setFilter(f),
                onMarkAll: () =>
                    ref.read(notifikasiProvider.notifier).markAllRead(),
              ),
            ),

            // ── Content ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                child: state.isLoading
                    ? const _LoadingView()
                    : state.error != null
                        ? _ErrorRetry(
                            message: state.error!,
                            onRetry: () =>
                                ref.read(notifikasiProvider.notifier).fetch(),
                          )
                        : (state.data == null || state.data!.notifikasi.isEmpty)
                            ? const _EmptyView()
                            : Column(
                                children: state.data!.notifikasi
                                    .map(
                                      (item) => _NotifikasiTile(
                                        item: item,
                                        onTap: () =>
                                            _showDetail(context, ref, item),
                                        onDelete: () => ref
                                            .read(notifikasiProvider.notifier)
                                            .delete(item.id),
                                      ),
                                    )
                                    .toList(),
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDetail(
      BuildContext context, WidgetRef ref, NotifikasiItem item) async {
    if (!item.sudahDibaca) {
      ref.read(notifikasiProvider.notifier).markRead(item.id);
    }
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(item: item),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// HERO HEADER — selaras dashboard
// ══════════════════════════════════════════════════════════════════════════
class _NotifikasiHeroHeader extends StatelessWidget {
  const _NotifikasiHeroHeader({required this.unread});
  final int unread;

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
                  // Icon container
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.28), width: 0.8),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.notifications_outlined,
                            color: Colors.white, size: 22),
                        if (unread > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: _NC.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notifikasi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          unread > 0
                              ? '$unread pesan belum dibaca'
                              : 'Semua sudah dibaca',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (unread > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.25), width: 0.8),
                      ),
                      child: Text(
                        '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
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
// FILTER BAR
// ══════════════════════════════════════════════════════════════════════════
class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filterStatus,
    required this.unread,
    required this.onFilter,
    required this.onMarkAll,
  });
  final String? filterStatus;
  final int unread;
  final void Function(String?) onFilter;
  final VoidCallback onMarkAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _NC.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          _FilterChip(
            label: 'Semua',
            selected: filterStatus == null,
            onTap: () => onFilter(null),
          ),
          const SizedBox(width: 6),
          _FilterChip(
            label: 'Belum Dibaca',
            selected: filterStatus == 'belum_dibaca',
            onTap: () => onFilter('belum_dibaca'),
          ),
          const SizedBox(width: 6),
          _FilterChip(
            label: 'Dibaca',
            selected: filterStatus == 'dibaca',
            onTap: () => onFilter('dibaca'),
          ),
          const Spacer(),
          if (unread > 0)
            GestureDetector(
              onTap: onMarkAll,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _NC.brandLight,
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: _NC.brand.withOpacity(0.2), width: 0.8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.done_all_rounded, size: 13, color: _NC.brand),
                    SizedBox(width: 4),
                    Text(
                      'Baca semua',
                      style: TextStyle(
                        fontSize: 11,
                        color: _NC.brand,
                        fontWeight: FontWeight.w700,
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

// ── Filter chip ───────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFF1A6FE8), Color(0xFF1259C4)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: selected ? null : _NC.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? Colors.transparent : _NC.border,
            width: 0.8,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _NC.brand.withOpacity(0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : _NC.text3,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// NOTIFIKASI TILE
// ══════════════════════════════════════════════════════════════════════════
class _NotifikasiTile extends StatelessWidget {
  const _NotifikasiTile({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });
  final NotifikasiItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final (iconColor, iconBg, icon) = _jenisStyle(item.jenis);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: _NC.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
            SizedBox(height: 4),
            Text(
              'Hapus',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: item.sudahDibaca ? _NC.surface : _NC.brandLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  item.sudahDibaca ? _NC.cardBdr : _NC.brand.withOpacity(0.25),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: _NC.brand.withOpacity(item.sudahDibaca ? 0.03 : 0.08),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: iconColor.withOpacity(0.15), width: 0.8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.judul,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: item.sudahDibaca
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                              color: _NC.text,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!item.sudahDibaca)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _NC.brand,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.pesan,
                      style: const TextStyle(
                          fontSize: 12, color: _NC.text2, height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 10, color: _NC.text3),
                        const SizedBox(width: 3),
                        Text(
                          _formatWaktu(item.createdAt),
                          style:
                              const TextStyle(fontSize: 10, color: _NC.text3),
                        ),
                        const Spacer(),
                        // Jenis label
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _jenisLabel(item.jenis),
                            style: TextStyle(
                              fontSize: 9.5,
                              color: iconColor,
                              fontWeight: FontWeight.w700,
                            ),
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
      ),
    );
  }

  (Color, Color, IconData) _jenisStyle(String jenis) => switch (jenis) {
        'nilai' => (_NC.green, _NC.greenLight, Icons.grade_outlined),
        'absensi' => (_NC.brand, _NC.brandLight, Icons.fact_check_outlined),
        'tugas' => (_NC.orange, _NC.orangeLight, Icons.assignment_outlined),
        'pengumuman' => (_NC.purple, _NC.purpleLight, Icons.campaign_outlined),
        'peringatan' => (_NC.red, _NC.redLight, Icons.warning_amber_outlined),
        _ => (_NC.teal, _NC.tealLight, Icons.info_outline),
      };

  String _jenisLabel(String jenis) => switch (jenis) {
        'nilai' => 'Nilai',
        'absensi' => 'Absensi',
        'tugas' => 'Tugas',
        'pengumuman' => 'Pengumuman',
        'peringatan' => 'Peringatan',
        _ => 'Info',
      };

  String _formatWaktu(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'Baru saja';
      if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
      if (diff.inHours < 24) return '${diff.inHours} jam lalu';
      if (diff.inDays < 7) return '${diff.inDays} hari lalu';
      return '${dt.day}/${dt.month}/${dt.year}';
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
  final NotifikasiItem item;

  (Color, Color, IconData) _jenisStyle(String jenis) => switch (jenis) {
        'nilai' => (_NC.green, _NC.greenLight, Icons.grade_outlined),
        'absensi' => (_NC.brand, _NC.brandLight, Icons.fact_check_outlined),
        'tugas' => (_NC.orange, _NC.orangeLight, Icons.assignment_outlined),
        'pengumuman' => (_NC.purple, _NC.purpleLight, Icons.campaign_outlined),
        'peringatan' => (_NC.red, _NC.redLight, Icons.warning_amber_outlined),
        _ => (_NC.teal, _NC.tealLight, Icons.info_outline),
      };

  @override
  Widget build(BuildContext context) {
    final (iconColor, iconBg, icon) = _jenisStyle(item.jenis);

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      maxChildSize: 0.88,
      minChildSize: 0.3,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: _NC.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 24,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Drag handle
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _NC.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 4),

            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // ── Icon + judul ─────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: iconColor.withOpacity(0.2), width: 0.8),
                        ),
                        child: Icon(icon, color: iconColor, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.judul,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _NC.text,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.access_time_rounded,
                                    size: 11, color: _NC.text3),
                                const SizedBox(width: 3),
                                Text(
                                  _formatWaktu(item.createdAt),
                                  style: const TextStyle(
                                      fontSize: 11, color: _NC.text3),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: iconBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.jenis,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      color: iconColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Divider selaras dashboard
                  Container(
                    height: 1,
                    color: _NC.border,
                  ),
                  const SizedBox(height: 16),

                  // ── Pesan ────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _NC.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _NC.cardBdr, width: 0.8),
                    ),
                    child: Text(
                      item.pesan,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _NC.text2,
                        height: 1.7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Status badge ─────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: item.sudahDibaca ? _NC.greenLight : _NC.brandLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: item.sudahDibaca
                            ? _NC.green.withOpacity(0.2)
                            : _NC.brand.withOpacity(0.2),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.sudahDibaca
                              ? Icons.check_circle_outline
                              : Icons.radio_button_unchecked,
                          size: 14,
                          color: item.sudahDibaca ? _NC.green : _NC.brand,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.sudahDibaca ? 'Sudah dibaca' : 'Belum dibaca',
                          style: TextStyle(
                            fontSize: 12,
                            color: item.sudahDibaca ? _NC.green : _NC.brand,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

  String _formatWaktu(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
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
      return '${dt.day} ${months[dt.month]} ${dt.year}, '
          '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }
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
        5,
        (i) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          height: 88,
          decoration: BoxDecoration(
            color: _NC.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _NC.cardBdr, width: 0.8),
          ),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _NC.brand.withOpacity(0.4),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 52, horizontal: 24),
      decoration: BoxDecoration(
        color: _NC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _NC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _NC.brand.withOpacity(0.05),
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
                colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _NC.brand.withOpacity(0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.notifications_off_outlined,
                color: Colors.white, size: 32),
          ),
          const SizedBox(height: 20),
          const Text(
            'Tidak Ada Notifikasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _NC.text,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Belum ada notifikasi saat ini.\nKamu akan menerima pemberitahuan di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: _NC.text2,
              height: 1.6,
            ),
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
        color: _NC.redLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _NC.red.withOpacity(0.2), width: 0.8),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, color: _NC.red, size: 36),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _NC.red, fontSize: 13),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: _NC.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _NC.red.withOpacity(0.4)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, size: 15, color: _NC.red),
                  SizedBox(width: 6),
                  Text(
                    'Coba Lagi',
                    style:
                        TextStyle(color: _NC.red, fontWeight: FontWeight.w700),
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
