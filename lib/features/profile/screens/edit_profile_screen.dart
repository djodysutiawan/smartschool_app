// lib/features/profile/screens/edit_profile_screen.dart

import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/router/app_router.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/models/user_model.dart';

// ── Design tokens ──────────────────────────────────────────────────────────
class _EC {
  static const bg = Color(0xFFF0F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const cardBdr = Color(0xFFD6E8FF);
  static const border = Color(0xFFD0E2F7);

  static const brand = Color(0xFF1A6FE8);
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

  static const text = Color(0xFF0D1B38);
  static const text2 = Color(0xFF4B6485);
  static const text3 = Color(0xFFAABDD4);
  static const text4 = Color(0xFFAABDD4);
}

// ══════════════════════════════════════════════════════════════════════════
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _profileKey = GlobalKey<FormState>();
  final _passKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  final _currPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _obscureCurr = true;
  bool _obscureNew = true;
  bool _obscureConf = true;
  String? _profileMsg;
  String? _passMsg;
  bool _profileSuccess = false;
  bool _passSuccess = false;

  Uint8List? _pendingImageBytes;
  String? _pendingImageName;
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final user = ref.read(currentUserProvider);
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _currPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pendingImageBytes = bytes;
      _pendingImageName = file.name;
    });
  }

  Future<void> _uploadAvatar() async {
    if (_pendingImageBytes == null || _pendingImageName == null) return;
    setState(() => _uploadingAvatar = true);

    final ok = await ref.read(authProvider.notifier).uploadAvatar(
          _pendingImageBytes!,
          _pendingImageName!,
        );

    if (!mounted) return;

    if (ok) {
      // Bersihkan Flutter image cache agar Image.network tidak tampilkan
      // gambar lama yang masih di-cache setelah upload berhasil.
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      debugPrint('🧹 Image cache cleared after avatar upload');
    }

    setState(() {
      _uploadingAvatar = false;
      _pendingImageBytes = null;
      _pendingImageName = null;
      _profileMsg =
          ok ? 'Foto profil berhasil diperbarui.' : 'Gagal mengunggah foto.';
      _profileSuccess = ok;
    });
  }

  Future<void> _saveProfile() async {
    if (!_profileKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).updateProfile(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
        );
    if (!mounted) return;
    final err = ref.read(authProvider).error;
    setState(() {
      _profileSuccess = ok;
      _profileMsg =
          ok ? 'Profil berhasil diperbarui.' : (err ?? 'Gagal menyimpan.');
    });
  }

  Future<void> _savePassword() async {
    if (!_passKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).updatePassword(
          current: _currPassCtrl.text,
          newPass: _newPassCtrl.text,
          confirm: _confirmPassCtrl.text,
        );
    if (!mounted) return;
    final err = ref.read(authProvider).error;
    setState(() {
      _passSuccess = ok;
      _passMsg = ok
          ? 'Password berhasil diubah.'
          : (err ?? 'Gagal mengubah password.');
    });
    if (ok) {
      _currPassCtrl.clear();
      _newPassCtrl.clear();
      _confirmPassCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider);
    final user = state.user;

    return Scaffold(
      backgroundColor: _EC.bg,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _EditHeroHeader(
              onBack: () => context.go(AppRoutes.profile),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: _EC.surface,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: _StyledTabBar(controller: _tabController),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              child: SizedBox(
                height: 560,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 0 — Foto Profil
                    _AvatarTab(
                      user: user,
                      pendingBytes: _pendingImageBytes,
                      isUploading: _uploadingAvatar,
                      isLoading: state.isLoading,
                      message: _profileMsg,
                      isSuccess: _profileSuccess,
                      onPick: _pickImage,
                      onUpload: _uploadAvatar,
                      onCancel: () => setState(() {
                        _pendingImageBytes = null;
                        _pendingImageName = null;
                      }),
                    ),

                    // Tab 1 — Info Akun
                    SingleChildScrollView(
                      child: _FormCard(
                        title: 'Informasi Akun',
                        icon: Icons.person_outline,
                        child: Form(
                          key: _profileKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_profileMsg != null) ...[
                                _FeedbackBanner(
                                  message: _profileMsg!,
                                  isSuccess: _profileSuccess,
                                ),
                                const SizedBox(height: 14),
                              ],
                              _LabeledField(
                                label: 'Nama Lengkap',
                                icon: Icons.person_outline,
                                child: TextFormField(
                                  controller: _nameCtrl,
                                  style: const TextStyle(
                                      fontSize: 14, color: _EC.text),
                                  decoration: const InputDecoration(
                                      hintText: 'Masukkan nama lengkap'),
                                  validator: (v) => (v?.isEmpty ?? true)
                                      ? 'Nama wajib diisi'
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _LabeledField(
                                label: 'Email',
                                icon: Icons.email_outlined,
                                child: TextFormField(
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  style: const TextStyle(
                                      fontSize: 14, color: _EC.text),
                                  decoration: const InputDecoration(
                                      hintText: 'email@contoh.com'),
                                  validator: (v) {
                                    if (v?.isEmpty ?? true)
                                      return 'Email wajib diisi';
                                    if (!v!.contains('@'))
                                      return 'Email tidak valid';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              _PrimaryButton(
                                label: 'Simpan Perubahan',
                                icon: Icons.check_rounded,
                                isLoading: state.isLoading,
                                onTap: _saveProfile,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Tab 2 — Password
                    SingleChildScrollView(
                      child: _FormCard(
                        title: 'Ubah Password',
                        icon: Icons.lock_outlined,
                        child: Form(
                          key: _passKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_passMsg != null) ...[
                                _FeedbackBanner(
                                  message: _passMsg!,
                                  isSuccess: _passSuccess,
                                ),
                                const SizedBox(height: 14),
                              ],
                              _LabeledField(
                                label: 'Password Saat Ini',
                                icon: Icons.lock_outline,
                                child: TextFormField(
                                  controller: _currPassCtrl,
                                  obscureText: _obscureCurr,
                                  style: const TextStyle(
                                      fontSize: 14, color: _EC.text),
                                  decoration: InputDecoration(
                                    hintText: '••••••••',
                                    suffixIcon: _EyeBtn(
                                      obscure: _obscureCurr,
                                      onTap: () => setState(
                                          () => _obscureCurr = !_obscureCurr),
                                    ),
                                  ),
                                  validator: (v) => (v?.isEmpty ?? true)
                                      ? 'Wajib diisi'
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _LabeledField(
                                label: 'Password Baru',
                                icon: Icons.lock_reset_outlined,
                                child: TextFormField(
                                  controller: _newPassCtrl,
                                  obscureText: _obscureNew,
                                  style: const TextStyle(
                                      fontSize: 14, color: _EC.text),
                                  decoration: InputDecoration(
                                    hintText: 'Min. 8 karakter',
                                    suffixIcon: _EyeBtn(
                                      obscure: _obscureNew,
                                      onTap: () => setState(
                                          () => _obscureNew = !_obscureNew),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v?.isEmpty ?? true)
                                      return 'Wajib diisi';
                                    if (v!.length < 8)
                                      return 'Minimal 8 karakter';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),
                              _LabeledField(
                                label: 'Konfirmasi Password',
                                icon: Icons.verified_outlined,
                                child: TextFormField(
                                  controller: _confirmPassCtrl,
                                  obscureText: _obscureConf,
                                  style: const TextStyle(
                                      fontSize: 14, color: _EC.text),
                                  decoration: InputDecoration(
                                    hintText: 'Ulangi password baru',
                                    suffixIcon: _EyeBtn(
                                      obscure: _obscureConf,
                                      onTap: () => setState(
                                          () => _obscureConf = !_obscureConf),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v?.isEmpty ?? true)
                                      return 'Wajib diisi';
                                    if (v != _newPassCtrl.text)
                                      return 'Password tidak sama';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              _PrimaryButton(
                                label: 'Ubah Password',
                                icon: Icons.lock_rounded,
                                isLoading: state.isLoading,
                                onTap: _savePassword,
                                color: _EC.purple,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// HERO HEADER
// ══════════════════════════════════════════════════════════════════════════
class _EditHeroHeader extends StatelessWidget {
  const _EditHeroHeader({required this.onBack});
  final VoidCallback onBack;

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
              width: 160,
              height: 160,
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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onBack,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.18), width: 0.8),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Edit Profil',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Perbarui informasi akunmu',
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
// STYLED TAB BAR
// ══════════════════════════════════════════════════════════════════════════
class _StyledTabBar extends StatelessWidget {
  const _StyledTabBar({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _EC.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _EC.border, width: 0.8),
      ),
      child: TabBar(
        controller: controller,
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
              color: _EC.brand.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: _EC.text3,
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
                Icon(Icons.photo_camera_outlined, size: 14),
                SizedBox(width: 5),
                Text('Foto'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_outline, size: 14),
                SizedBox(width: 5),
                Text('Info Akun'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outlined, size: 14),
                SizedBox(width: 5),
                Text('Password'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// AVATAR TAB
// ══════════════════════════════════════════════════════════════════════════
class _AvatarTab extends StatelessWidget {
  const _AvatarTab({
    required this.user,
    required this.pendingBytes,
    required this.isUploading,
    required this.isLoading,
    required this.message,
    required this.isSuccess,
    required this.onPick,
    required this.onUpload,
    required this.onCancel,
  });

  final UserModel? user;
  final Uint8List? pendingBytes;
  final bool isUploading, isLoading;
  final String? message;
  final bool isSuccess;
  final VoidCallback onPick, onUpload, onCancel;

  Color _roleColor(String role) => switch (role) {
        'siswa' => _EC.brand,
        'guru' => _EC.green,
        'guru_piket' => _EC.orange,
        'admin' => _EC.purple,
        'orang_tua' => _EC.red,
        _ => _EC.brand,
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
    final fotoUrl = user?.fotoUrl ?? '';
    final name = user?.displayName ?? '';
    final inisial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    final roleColor = _roleColor(user?.role ?? '');

    return SingleChildScrollView(
      child: _FormCard(
        title: 'Foto Profil',
        icon: Icons.photo_camera_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message != null) ...[
              _FeedbackBanner(message: message!, isSuccess: isSuccess),
              const SizedBox(height: 16),
            ],

            // ── Avatar preview ─────────────────────────────────────
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: roleColor,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: _EC.border, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: roleColor.withOpacity(0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _buildAvatarChild(fotoUrl, inisial),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: onPick,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: _EC.brand.withOpacity(0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Center(
              child: Column(
                children: [
                  Text(
                    user?.displayName ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _EC.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: roleColor.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                          color: roleColor.withOpacity(0.2), width: 0.8),
                    ),
                    child: Text(
                      _roleLabel(user?.role ?? ''),
                      style: TextStyle(
                        color: roleColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _EC.brandLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _EC.brand.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: _EC.brand.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.info_outline,
                        size: 14, color: _EC.brand),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Format: JPG, PNG. Ukuran max 2MB. Foto akan ditampilkan di seluruh aplikasi.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: _EC.brand,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (pendingBytes == null) ...[
              _PrimaryButton(
                label: 'Pilih Foto dari Galeri',
                icon: Icons.photo_library_outlined,
                isLoading: false,
                onTap: onPick,
              ),
            ] else ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: _EC.greenLight,
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: _EC.green.withOpacity(0.3), width: 0.8),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline,
                        color: _EC.green, size: 14),
                    SizedBox(width: 6),
                    Text(
                      'Foto dipilih. Klik "Upload Foto" untuk menyimpan.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: _EC.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: _EC.bg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _EC.border, width: 0.8),
                        ),
                        child: const Center(
                          child: Text(
                            'Batal',
                            style: TextStyle(
                              color: _EC.text2,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PrimaryButton(
                      label: 'Upload Foto',
                      icon: Icons.cloud_upload_outlined,
                      isLoading: isUploading,
                      onTap: onUpload,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarChild(String fotoUrl, String inisial) {
    // Tampilkan preview foto yang dipilih (belum di-upload)
    if (pendingBytes != null) {
      return Image.memory(pendingBytes!, fit: BoxFit.cover);
    }

    // Gunakan Image.network — cross-platform (web + mobile).
    // Cache-busting sudah ditangani via ?v=timestamp di authProvider,
    // sehingga ValueKey(fotoUrl) di parent cukup memaksa rebuild widget.
    if (fotoUrl.isNotEmpty) {
      return _AvatarNetworkImage(
        key: ValueKey(fotoUrl),
        url: fotoUrl,
        inisial: inisial,
      );
    }

    return _InitialsWidget(inisial: inisial);
  }
}

// ══════════════════════════════════════════════════════════════════════════
// AVATAR NETWORK IMAGE — Cross-platform (Web + Mobile)
// Menggunakan Image.network. dart:io / HttpClient tidak dipakai karena
// tidak support Flutter Web.
// ══════════════════════════════════════════════════════════════════════════
class _AvatarNetworkImage extends StatelessWidget {
  const _AvatarNetworkImage({
    super.key,
    required this.url,
    required this.inisial,
  });
  final String url;
  final String inisial;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      headers: const {'Cache-Control': 'no-cache'},
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white54,
          ),
        );
      },
      errorBuilder: (_, __, ___) => _InitialsWidget(inisial: inisial),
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
            color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ══════════════════════════════════════════════════════════════════════════
class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.title,
    required this.icon,
    required this.child,
  });
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _EC.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _EC.cardBdr, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: _EC.brand.withOpacity(0.05),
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
                  color: _EC.brandLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: _EC.brand, size: 14),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _EC.text,
                ),
              ),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded,
                  color: _EC.text3, size: 18),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: _EC.border),
          ),
          child,
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.icon,
    required this.child,
  });
  final String label;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: _EC.text3),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _EC.text2,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _EyeBtn extends StatelessWidget {
  const _EyeBtn({required this.obscure, required this.onTap});
  final bool obscure;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 16,
        color: _EC.text3,
      ),
      onPressed: onTap,
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.onTap,
    this.color = _EC.brand,
  });
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, Color.lerp(color, Colors.black, 0.15)!],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isLoading
            ? const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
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

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.message, required this.isSuccess});
  final String message;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final color = isSuccess ? _EC.green : _EC.red;
    final bg = isSuccess ? _EC.greenLight : _EC.redLight;
    final icon = isSuccess ? Icons.check_circle_outline : Icons.error_outline;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25), width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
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
