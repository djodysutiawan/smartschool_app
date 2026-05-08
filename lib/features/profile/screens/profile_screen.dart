// lib/features/profile/screens/profile_screen.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/models/user_model.dart';

// ── Design tokens ───────────────────────────────────────────────────────────
class _PC {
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
  static const purple = Color(0xFF8B5CF6);
  static const purpleLight = Color(0xFFF3F0FF);

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFFAABDD4);
  static const text4 = Color(0xFFAABDD4);
}

// ══════════════════════════════════════════════════════════════════════════
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox();

    return Scaffold(
      backgroundColor: _PC.bg,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _ProfileHeroHeader(user: user),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _QuickStatsRow(user: user),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Informasi Akun',
                    icon: Icons.account_circle_outlined,
                    children: [
                      _InfoRow('Nama Pengguna', user.name),
                      _InfoRow('Email', user.email),
                      _InfoRow(
                        'Role',
                        _roleLabel(user.role),
                        isRole: true,
                        role: user.role,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _RoleInfoCard(user: user),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Pengaturan Akun',
                    icon: Icons.settings_outlined,
                    children: [
                      _ActionRow(
                        label: 'Edit Profil',
                        sublabel: 'Ubah nama & email',
                        icon: Icons.edit_outlined,
                        iconColor: _PC.brand,
                        iconBg: _PC.brandLight,
                        onTap: () => context.go(AppRoutes.editProfile),
                      ),
                      _ActionRow(
                        label: 'Ubah Password',
                        sublabel: 'Keamanan akun',
                        icon: Icons.lock_outlined,
                        iconColor: _PC.purple,
                        iconBg: _PC.purpleLight,
                        onTap: () => context.go(AppRoutes.editProfile),
                      ),
                      _ActionRow(
                        label: 'Notifikasi',
                        sublabel: 'Atur preferensi notifikasi',
                        icon: Icons.notifications_outlined,
                        iconColor: _PC.orange,
                        iconBg: _PC.orangeLight,
                        onTap: () => context.go(AppRoutes.notifikasi),
                        isLast: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _LogoutButton(
                    onTap: () async {
                      final ok = await _confirmLogout(context);
                      if (ok && context.mounted) {
                        await ref.read(authProvider.notifier).logout();
                        context.go(AppRoutes.login);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'v1.0.0 • School Management System',
                      style: TextStyle(
                        fontSize: 11,
                        color: _PC.text3,
                        fontWeight: FontWeight.w500,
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

  Future<bool> _confirmLogout(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: EdgeInsets.zero,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  decoration: const BoxDecoration(
                    color: _PC.redLight,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.logout_rounded, color: _PC.red, size: 40),
                      SizedBox(height: 10),
                      Text(
                        'Keluar Akun',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _PC.red,
                        ),
                      ),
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
                            fontSize: 13.5, color: _PC.text2, height: 1.5),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _PC.text2,
                                side: const BorderSide(color: _PC.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Batal',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _PC.red,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Keluar',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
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
        ) ??
        false;
  }

  String _roleLabel(String role) => switch (role) {
        'siswa' => 'Siswa',
        'guru' => 'Guru',
        'guru_piket' => 'Guru Piket',
        'admin' => 'Admin',
        'orang_tua' => 'Orang Tua',
        _ => role,
      };
}

// ══════════════════════════════════════════════════════════════════════════
// HERO HEADER
// ══════════════════════════════════════════════════════════════════════════
class _ProfileHeroHeader extends StatelessWidget {
  const _ProfileHeroHeader({required this.user});
  final UserModel user;

  Color _roleColor(String role) => switch (role) {
        'siswa' => _PC.brand,
        'guru' => _PC.green,
        'guru_piket' => _PC.orange,
        'admin' => _PC.purple,
        'orang_tua' => _PC.red,
        _ => _PC.brand,
      };

  String _roleLabel(String role) => switch (role) {
        'siswa' => 'Siswa',
        'guru' => 'Guru',
        'guru_piket' => 'Guru Piket',
        'admin' => 'Admin',
        'orang_tua' => 'Orang Tua',
        _ => role,
      };

  @override
  Widget build(BuildContext context) {
    final inisial =
        (user.displayName.isNotEmpty) ? user.displayName[0].toUpperCase() : 'U';

    // FIX: strip /api prefix dari URL gambar sebelum dipakai Image.network
    final rawUrl = user.fotoUrl ?? '';
    final fotoUrl = AppConstants.fixImageUrl(rawUrl);
    final hasFoto = fotoUrl.isNotEmpty;

    // Debug log URL agar mudah di-trace
    if (rawUrl.isNotEmpty) {
      debugPrint('📷 rawFotoUrl   : $rawUrl');
      debugPrint('📷 fixedFotoUrl : $fotoUrl');
    }

    final roleColor = _roleColor(user.role);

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
                  colors: [Colors.white.withOpacity(0.06), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -30,
            child: Container(
              width: 200,
              height: 200,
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        'Profil Saya',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const Spacer(),
                      _IconBtn(
                        icon: Icons.edit_outlined,
                        onTap: () => context.go(AppRoutes.editProfile),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Avatar ───────────────────────────────────────
                  Stack(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: roleColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: roleColor.withOpacity(0.4),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: hasFoto
                            ? _ProfileImage(
                                url: fotoUrl,
                                inisial: inisial,
                              )
                            : _InitialsWidget(inisial: inisial),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: _PC.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    user.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user.email,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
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
                        letterSpacing: 0.5,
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

// ── Profile image widget — HttpClient manual (stabil untuk php artisan serve) ──
//
// Image.network Flutter sering "Connection closed while receiving data" saat
// server adalah php artisan serve (single-threaded, lambat kirim binary).
// Solusi: download bytes manual via HttpClient dengan timeout eksplisit,
// lalu tampilkan dengan Image.memory — jauh lebih stabil.
class _ProfileImage extends StatefulWidget {
  const _ProfileImage({required this.url, required this.inisial});
  final String url;
  final String inisial;

  @override
  State<_ProfileImage> createState() => _ProfileImageState();
}

class _ProfileImageState extends State<_ProfileImage> {
  late Future<Uint8List?> _future;

  @override
  void initState() {
    super.initState();
    _future = _downloadImage(widget.url);
  }

  @override
  void didUpdateWidget(_ProfileImage old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _future = _downloadImage(widget.url);
    }
  }

  static Future<Uint8List?> _downloadImage(String url,
      {int attempt = 1}) async {
    const maxAttempts = 3;
    const timeoutSec = 15;
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: timeoutSec)
        ..idleTimeout = const Duration(seconds: timeoutSec);

      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.connectionHeader, 'close');
      req.headers.set(HttpHeaders.acceptHeader, 'image/*');

      final res =
          await req.close().timeout(const Duration(seconds: timeoutSec));
      if (res.statusCode != 200) {
        debugPrint('❌ Foto profil HTTP ${res.statusCode}: $url');
        client.close();
        return null;
      }

      final bytes = await consolidateHttpClientResponseBytes(res)
          .timeout(const Duration(seconds: timeoutSec));
      client.close();
      debugPrint('✅ Foto profil OK (${bytes.length} bytes, attempt $attempt)');
      return bytes;
    } catch (e) {
      // Log error LENGKAP agar bisa diketahui penyebabnya
      debugPrint('⚠️  Foto attempt $attempt/$maxAttempts ERROR: $e');
      if (attempt < maxAttempts) {
        await Future.delayed(Duration(milliseconds: 500 * attempt));
        return _downloadImage(url, attempt: attempt + 1);
      }
      debugPrint('❌ Foto profil gagal setelah $maxAttempts percobaan: $url');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Colors.white54),
          );
        }
        final bytes = snap.data;
        if (bytes == null || bytes.isEmpty) {
          return _InitialsWidget(inisial: widget.inisial);
        }
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _InitialsWidget(inisial: widget.inisial),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────
class _InitialsWidget extends StatelessWidget {
  const _InitialsWidget({required this.inisial});
  final String inisial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        inisial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 38,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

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
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// QUICK STATS ROW
// ══════════════════════════════════════════════════════════════════════════
class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final stats = _buildStats(user);
    if (stats.isEmpty) return const SizedBox();

    return Row(
      children: stats
          .map(
            (s) => Expanded(
              child: Container(
                margin: EdgeInsets.only(right: s == stats.last ? 0 : 8),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: _PC.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _PC.cardBdr, width: 0.8),
                  boxShadow: [
                    BoxShadow(
                      color: _PC.brand.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: s.bg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(s.icon, color: s.color, size: 17),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.value,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: s.color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.label,
                      style: const TextStyle(
                          fontSize: 9.5,
                          color: _PC.text2,
                          fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  List<_StatItem> _buildStats(UserModel user) {
    switch (user.role) {
      case 'siswa':
        return [
          _StatItem('NIS', user.siswa?.nis ?? '—', Icons.badge_outlined,
              _PC.brand, _PC.brandLight),
          _StatItem('Kelas', user.siswa?.kelas ?? '—', Icons.class_outlined,
              _PC.green, _PC.greenLight),
          _StatItem('Status', 'Aktif', Icons.check_circle_outline, _PC.green,
              _PC.greenLight),
        ];
      case 'guru':
      case 'guru_piket':
        return [
          _StatItem('NIP', user.guru?.nip ?? '—', Icons.badge_outlined,
              _PC.brand, _PC.brandLight),
          _StatItem('Mapel', user.guru?.mapel ?? '—', Icons.menu_book_outlined,
              _PC.purple, _PC.purpleLight),
          _StatItem('Status', 'Aktif', Icons.check_circle_outline, _PC.green,
              _PC.greenLight),
        ];
      case 'orang_tua':
        return [
          _StatItem('Hubungan', user.orangTua?.hubungan ?? '—',
              Icons.family_restroom_outlined, _PC.orange, _PC.orangeLight),
          _StatItem('Status', 'Aktif', Icons.check_circle_outline, _PC.green,
              _PC.greenLight),
        ];
      default:
        return [];
    }
  }
}

class _StatItem {
  final String label, value;
  final IconData icon;
  final Color color, bg;
  const _StatItem(this.label, this.value, this.icon, this.color, this.bg);
}

// ══════════════════════════════════════════════════════════════════════════
// ROLE INFO CARD
// ══════════════════════════════════════════════════════════════════════════
class _RoleInfoCard extends StatelessWidget {
  const _RoleInfoCard({required this.user});
  final UserModel user;

  String _roleLabel(String role) => switch (role) {
        'siswa' => 'Siswa',
        'guru' => 'Guru',
        'guru_piket' => 'Guru Piket',
        'admin' => 'Admin',
        'orang_tua' => 'Orang Tua',
        _ => role,
      };

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    switch (user.role) {
      case 'siswa':
        final s = user.siswa;
        if (s != null) {
          if (s.nis != null) rows.add(_InfoRow('NIS', s.nis!));
          if (s.kelas != null) rows.add(_InfoRow('Kelas', s.kelas!));
          if (s.jenisKelamin != null)
            rows.add(_InfoRow('Jenis Kelamin', s.jenisKelamin!));
          if (s.tempatLahir != null)
            rows.add(_InfoRow('Tempat Lahir', s.tempatLahir!));
          if (s.tanggalLahir != null)
            rows.add(_InfoRow('Tanggal Lahir', s.tanggalLahir!));
          if (s.noTelp != null) rows.add(_InfoRow('No. Telepon', s.noTelp!));
          if (s.alamat != null)
            rows.add(_InfoRow('Alamat', s.alamat!, isLast: true));
        }
        break;

      case 'guru':
      case 'guru_piket':
        final g = user.guru;
        if (g != null) {
          if (g.nip != null) rows.add(_InfoRow('NIP', g.nip!));
          if (g.mapel != null) rows.add(_InfoRow('Mata Pelajaran', g.mapel!));
          if (g.jenisKelamin != null)
            rows.add(_InfoRow('Jenis Kelamin', g.jenisKelamin!));
          if (g.noTelp != null) rows.add(_InfoRow('No. Telepon', g.noTelp!));
          if (g.alamat != null)
            rows.add(_InfoRow('Alamat', g.alamat!, isLast: true));
        }
        break;

      case 'orang_tua':
        final o = user.orangTua;
        if (o != null) {
          if (o.hubungan != null) rows.add(_InfoRow('Hubungan', o.hubungan!));
          if (o.pekerjaan != null)
            rows.add(_InfoRow('Pekerjaan', o.pekerjaan!));
          if (o.noTelp != null) rows.add(_InfoRow('No. Telepon', o.noTelp!));
          if (o.alamat != null)
            rows.add(_InfoRow('Alamat', o.alamat!, isLast: true));
        }
        break;
    }

    if (rows.isEmpty) return const SizedBox();

    return _SectionCard(
      title: 'Data ${_roleLabel(user.role)}',
      icon: Icons.badge_outlined,
      children: rows,
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ══════════════════════════════════════════════════════════════════════════
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _PC.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _PC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _PC.brand.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _PC.brandLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: _PC.brand, size: 14),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _PC.text,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: _PC.border),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
    this.label,
    this.value, {
    this.isRole = false,
    this.role,
    this.isLast = false,
  });
  final String label, value;
  final bool isRole;
  final String? role;
  final bool isLast;

  Color _roleColor(String r) => switch (r) {
        'siswa' => _PC.brand,
        'guru' => _PC.green,
        'guru_piket' => _PC.orange,
        'admin' => _PC.purple,
        'orang_tua' => _PC.red,
        _ => _PC.brand,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: _PC.border, width: 0.8)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: _PC.text3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: isRole && role != null
                ? Container(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: _roleColor(role!).withOpacity(0.10),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        value,
                        style: TextStyle(
                          color: _roleColor(role!),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                : Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _PC.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
    this.isLast = false,
  });
  final String label, sublabel;
  final IconData icon;
  final Color iconColor, iconBg;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: _PC.border, width: 0.8)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _PC.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    sublabel,
                    style: const TextStyle(
                      fontSize: 11,
                      color: _PC.text3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: _PC.text3),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _PC.redLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _PC.red.withOpacity(0.25), width: 0.8),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: _PC.red, size: 18),
            SizedBox(width: 8),
            Text(
              'Keluar dari Akun',
              style: TextStyle(
                color: _PC.red,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
