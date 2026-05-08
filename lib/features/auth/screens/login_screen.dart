// lib/features/auth/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/providers/auth_provider.dart';

// ── Design tokens ──────────────────────────────────────────────────────────
class _C {
  // Backgrounds
  static const bg = Color(0xFFF0F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const card = Color(0xFFFFFFFF);
  static const cardBdr = Color(0xFFD6E8FF);
  static const brandBg = Color(0xFF0D2554);

  // Primary — blue
  static const blue = Color(0xFF1A6FE8);
  static const blueDim = Color(0xFF1259C4);
  static const blueLight = Color(0xFFE8F1FD);

  // Secondary — green
  static const green = Color(0xFF10B77F);
  static const greenLight = Color(0xFFE6F9F3);

  // Text
  static const textPri = Color(0xFF0D1B38);
  static const textSec = Color(0xFF4B6485);
  static const textHint = Color(0xFFAABDD4);

  // Text on brand bg
  static const onBrandMuted = Color(0xFF8AAFD4);
  static const onBrandFaint = Color(0xFF3D608A);

  // Input
  static const inputBg = Color(0xFFF5F9FF);
  static const inputBdr = Color(0xFFD0E2F7);

  // Status
  static const error = Color(0xFFD93636);
  static const errorBg = Color(0xFFFFF0F0);
  static const errorBdr = Color(0xFFFFCCCC);
}

// ══════════════════════════════════════════════════════════════════════════
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await ref.read(authProvider.notifier).login(
          _emailCtrl.text.trim(),
          _passCtrl.text,
        );

    if (!ok || !mounted) return;

    // FIX: baca redirect path dari state (sudah di-set per role di AuthNotifier)
    final redirectTo =
        ref.read(authProvider).pendingRedirect ?? AppRoutes.dashboard;
    context.go(redirectTo);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider);
    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: _C.bg,
      body: isWide
          ? _WideLayout(
              formKey: _formKey,
              emailCtrl: _emailCtrl,
              passCtrl: _passCtrl,
              obscure: _obscure,
              onToggle: () => setState(() => _obscure = !_obscure),
              onSubmit: _submit,
              isLoading: state.isLoading,
              error: state.error,
              fadeAnim: _fadeAnim,
              slideAnim: _slideAnim,
            )
          : _NarrowLayout(
              formKey: _formKey,
              emailCtrl: _emailCtrl,
              passCtrl: _passCtrl,
              obscure: _obscure,
              onToggle: () => setState(() => _obscure = !_obscure),
              onSubmit: _submit,
              isLoading: state.isLoading,
              error: state.error,
              fadeAnim: _fadeAnim,
              slideAnim: _slideAnim,
            ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Wide layout (tablet/desktop)
// ══════════════════════════════════════════════════════════════════════════
class _WideLayout extends StatelessWidget {
  const _WideLayout({
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.onToggle,
    required this.onSubmit,
    required this.isLoading,
    required this.fadeAnim,
    required this.slideAnim,
    this.error,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passCtrl;
  final bool obscure, isLoading;
  final VoidCallback onToggle, onSubmit;
  final String? error;
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: _BrandPanel()),
        SizedBox(
          width: 500,
          child: Container(
            color: _C.surface,
            child: FadeTransition(
              opacity: fadeAnim,
              child: SlideTransition(
                position: slideAnim,
                child: _FormContent(
                  formKey: formKey,
                  emailCtrl: emailCtrl,
                  passCtrl: passCtrl,
                  obscure: obscure,
                  onToggle: onToggle,
                  onSubmit: onSubmit,
                  isLoading: isLoading,
                  error: error,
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
// Narrow layout (mobile)
// ══════════════════════════════════════════════════════════════════════════
class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout({
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.onToggle,
    required this.onSubmit,
    required this.isLoading,
    required this.fadeAnim,
    required this.slideAnim,
    this.error,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passCtrl;
  final bool obscure, isLoading;
  final VoidCallback onToggle, onSubmit;
  final String? error;
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background gradient
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE8F1FD),
                  Color(0xFFF0F7FF),
                  Color(0xFFFFFFFF),
                ],
                stops: [0.0, 0.4, 1.0],
              ),
            ),
          ),
        ),

        // Dot grid texture
        Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

        // Blue blob top-left
        Positioned(
          top: -100,
          left: -60,
          child: _GlowBlob(color: _C.blue, opacity: 0.12, size: 320),
        ),

        // Green blob bottom-right
        Positioned(
          bottom: -80,
          right: -50,
          child: _GlowBlob(color: _C.green, opacity: 0.10, size: 280),
        ),

        SafeArea(
          child: FadeTransition(
            opacity: fadeAnim,
            child: SlideTransition(
              position: slideAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 52),
                    const _MobileHeader(),
                    const SizedBox(height: 32),
                    _FormContent(
                      formKey: formKey,
                      emailCtrl: emailCtrl,
                      passCtrl: passCtrl,
                      obscure: obscure,
                      onToggle: onToggle,
                      onSubmit: onSubmit,
                      isLoading: isLoading,
                      error: error,
                      compact: true,
                    ),
                    const SizedBox(height: 28),
                    const _RoleChipRow(),
                    const SizedBox(height: 36),
                    Text(
                      '© ${DateTime.now().year} ${AppConstants.schoolName}',
                      style: const TextStyle(
                        color: _C.textHint,
                        fontSize: 11,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Glow blob helper ───────────────────────────────────────────────────────
class _GlowBlob extends StatelessWidget {
  const _GlowBlob({
    required this.color,
    required this.opacity,
    required this.size,
  });
  final Color color;
  final double opacity, size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(opacity), Colors.transparent],
        ),
      ),
    );
  }
}

// ── Mobile header ──────────────────────────────────────────────────────────
class _MobileHeader extends StatelessWidget {
  const _MobileHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B7EFF), Color(0xFF1259C4)],
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: _C.blue.withOpacity(0.28),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 14,
                left: 14,
                child: Container(
                  width: 24,
                  height: 3,
                  decoration: BoxDecoration(
                    color: _C.green,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          AppConstants.appName,
          style: const TextStyle(
            color: _C.textPri,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: _C.blueLight,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: _C.blue.withOpacity(0.2), width: 0.8),
          ),
          child: Text(
            AppConstants.schoolName,
            style: const TextStyle(
              color: _C.blue,
              fontSize: 11.5,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Role chip row ──────────────────────────────────────────────────────────
class _RoleChipRow extends StatelessWidget {
  const _RoleChipRow();

  static const _roles = [
    ('Siswa', Color(0xFF1A6FE8)),
    ('Guru', Color(0xFF10B77F)),
    ('Admin', Color(0xFF7C4DFF)),
    ('Ortu', Color(0xFF00B0C8)),
    ('Piket', Color(0xFFE8891A)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'TERSEDIA UNTUK',
          style: TextStyle(
            color: _C.textHint,
            fontSize: 9.5,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: _roles.map((r) {
            final (label, color) = r;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: const TextStyle(
                    color: _C.textSec,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Brand panel (wide left)
// ══════════════════════════════════════════════════════════════════════════
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF082050), Color(0xFF0D2D7A), Color(0xFF0F4090)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _BrandGridPainter())),
          Positioned(
            bottom: -60,
            left: -40,
            child: _GlowBlob(color: _C.green, opacity: 0.15, size: 340),
          ),
          Positioned(
            top: -80,
            right: -80,
            child: _GlowBlob(color: Colors.white, opacity: 0.06, size: 380),
          ),
          Padding(
            padding: const EdgeInsets.all(56),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _BrandLogo(),
                const SizedBox(height: 48),

                const Text(
                  'Platform Manajemen\nSekolah Digital',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Solusi terpadu untuk guru, siswa,\ndan orang tua dalam satu platform.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: 14.5,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 40),

                // Stat bar
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: Row(
                    children: [
                      _StatChip(
                          value: '2.400+', label: 'Siswa', color: _C.blue),
                      _VertDivider(),
                      _StatChip(value: '180+', label: 'Guru', color: _C.green),
                      _VertDivider(),
                      _StatChip(
                          value: '40+',
                          label: 'Kelas',
                          color: const Color(0xFF00C8E0)),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // Feature pills
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FeaturePill(label: 'Absensi Digital', accent: _C.blue),
                    _FeaturePill(label: 'Nilai & Rapor', accent: _C.green),
                    _FeaturePill(label: 'Tugas Online', accent: _C.blue),
                    _FeaturePill(label: 'Jadwal Pelajaran', accent: _C.green),
                    _FeaturePill(
                        label: 'Notifikasi Real-time', accent: _C.blue),
                  ],
                ),

                const SizedBox(height: 52),

                const Text(
                  'TERSEDIA UNTUK',
                  style: TextStyle(
                    color: Color(0xFF3D608A),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    _RoleDot(label: 'Siswa', color: Color(0xFF60A5FA)),
                    SizedBox(width: 20),
                    _RoleDot(label: 'Guru', color: Color(0xFF34D399)),
                    SizedBox(width: 20),
                    _RoleDot(label: 'Admin', color: Color(0xFF818CF8)),
                    SizedBox(width: 20),
                    _RoleDot(label: 'Orang Tua', color: Color(0xFF22D3EE)),
                    SizedBox(width: 20),
                    _RoleDot(label: 'Piket', color: Color(0xFFFBBF24)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(b),
              child: const Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.appName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              AppConstants.schoolName,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip(
      {required this.value, required this.label, required this.color});
  final String value, label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.45),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.5,
      height: 32,
      color: Colors.white.withOpacity(0.12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.label, required this.accent});
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: accent.withOpacity(0.3), width: 0.8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _RoleDot extends StatelessWidget {
  const _RoleDot({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Form content
// ══════════════════════════════════════════════════════════════════════════
class _FormContent extends StatelessWidget {
  const _FormContent({
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.onToggle,
    required this.onSubmit,
    required this.isLoading,
    this.error,
    this.compact = false,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passCtrl;
  final bool obscure, isLoading, compact;
  final VoidCallback onToggle, onSubmit;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final form = Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Accent bar (wide only)
          if (!compact) ...[
            Row(
              children: [
                Container(
                  width: 28,
                  height: 3,
                  decoration: BoxDecoration(
                    color: _C.blue,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 10,
                  height: 3,
                  decoration: BoxDecoration(
                    color: _C.green,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
          ],

          Text(
            'Selamat datang kembali',
            style: TextStyle(
              color: _C.textPri,
              fontSize: compact ? 22 : 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Masuk ke akun SmartSchool Anda',
            style: TextStyle(color: _C.textSec, fontSize: 13.5),
          ),
          const SizedBox(height: 30),

          // Error banner
          if (error != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _C.errorBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _C.errorBdr),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: _C.error, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      error!,
                      style: const TextStyle(color: _C.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Email
          const _FieldLabel(label: 'Email'),
          const SizedBox(height: 8),
          _InputField(
            controller: emailCtrl,
            hint: 'nama@sekolah.sch.id',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.alternate_email_rounded,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Email wajib diisi';
              if (!v.contains('@')) return 'Format email tidak valid';
              return null;
            },
          ),
          const SizedBox(height: 18),

          // Password
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _FieldLabel(label: 'Password'),
              GestureDetector(
                onTap: () {
                  // TODO: implementasi lupa password
                },
                child: const Text(
                  'Lupa password?',
                  style: TextStyle(
                    color: _C.blue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _InputField(
            controller: passCtrl,
            hint: '••••••••',
            obscure: obscure,
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffixTap: onToggle,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password wajib diisi';
              if (v.length < 6) return 'Minimal 6 karakter';
              return null;
            },
          ),
          const SizedBox(height: 28),

          _SubmitButton(isLoading: isLoading, onSubmit: onSubmit),

          if (!compact) ...[
            const SizedBox(height: 36),
            Center(
              child: Text(
                '© ${DateTime.now().year} ${AppConstants.schoolName}',
                style: const TextStyle(fontSize: 11, color: _C.textHint),
              ),
            ),
          ],
        ],
      ),
    );

    if (compact) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _C.cardBdr, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: _C.blue.withOpacity(0.08),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: form,
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: form,
        ),
      ),
    );
  }
}

// ── Field label ────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _C.textSec,
        letterSpacing: 0.1,
      ),
    );
  }
}

// ── Input field ────────────────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    required this.validator,
    this.keyboardType,
    this.obscure = false,
    this.suffixIcon,
    this.onSuffixTap,
  });

  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final bool obscure;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      autocorrect: false,
      style: const TextStyle(
        fontSize: 14,
        color: _C.textPri,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _C.textHint, fontSize: 14),
        filled: true,
        fillColor: _C.inputBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Icon(prefixIcon, size: 17, color: _C.textHint),
        ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: suffixIcon != null
            ? IconButton(
                onPressed: onSuffixTap,
                icon: Icon(suffixIcon, size: 17, color: _C.textHint),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.inputBdr),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.inputBdr, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.blue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.error, width: 1.5),
        ),
        errorStyle: const TextStyle(color: _C.error, fontSize: 11.5),
      ),
      validator: validator,
    );
  }
}

// ── Submit button ──────────────────────────────────────────────────────────
class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.isLoading, required this.onSubmit});
  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isLoading
              ? null
              : const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                ),
          color: isLoading ? _C.blue.withOpacity(0.4) : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isLoading
              ? null
              : [
                  BoxShadow(
                    color: _C.blue.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : const Text(
                  'Masuk',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Painters ───────────────────────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A6FE8).withOpacity(0.07)
      ..style = PaintingStyle.fill;

    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _BrandGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 0.5;

    const spacing = 52.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
