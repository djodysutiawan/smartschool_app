// lib/features/auth/screens/splash_screen.dart

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _rotateCtrl;
  late AnimationController _shimmerCtrl;

  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _logoReveal;
  late Animation<double> _textReveal;
  late Animation<double> _badgeReveal;
  late Animation<double> _pulseAnim;
  late Animation<double> _rotateAnim;
  late Animation<double> _shimmerAnim;

  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _mainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _fadeAnim = CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );

    _scaleAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.0, 0.65, curve: Curves.elasticOut),
      ),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
    ));

    _logoReveal = CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );

    _textReveal = CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.35, 0.8, curve: Curves.easeOut),
    );

    _badgeReveal = CurvedAnimation(
      parent: _mainCtrl,
      curve: const Interval(0.5, 0.95, curve: Curves.easeOutBack),
    );

    _pulseAnim = Tween<double>(begin: 0.88, end: 1.12).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _rotateAnim = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _rotateCtrl, curve: Curves.linear),
    );

    _shimmerAnim = Tween<double>(begin: -1.5, end: 2.5).animate(
      CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut),
    );

    _mainCtrl.forward();

    // Minimal splash duration — tunggu animasi selesai (1.6s) lalu cek auth
    _mainCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _tryNavigate();
      }
    });
  }

  void _tryNavigate() {
    if (_hasNavigated || !mounted) return;
    final auth = ref.read(authProvider);
    // Kalau auth masih loading, tunggu — listener di build() yang handle
    if (auth.isLoading) return;

    _hasNavigated = true;
    if (auth.isAuthenticated) {
      context.go(AppRoutes.homeForRole(auth.user?.role));
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _mainCtrl.dispose();
    _pulseCtrl.dispose();
    _rotateCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen auth state — kalau auth selesai setelah animasi, langsung navigate
    ref.listen<AuthState>(authProvider, (prev, next) {
      if (!next.isLoading && _mainCtrl.status == AnimationStatus.completed) {
        _tryNavigate();
      }
    });

    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF071535),
      body: Stack(
        children: [
          // ── Layered background ──
          Positioned.fill(
            child: CustomPaint(painter: _BackgroundPainter()),
          ),

          // ── Rotating hex grid ──
          AnimatedBuilder(
            animation: _rotateAnim,
            builder: (_, __) => Positioned.fill(
              child: Transform.rotate(
                angle: _rotateAnim.value * 0.05,
                child: CustomPaint(painter: _HexGridPainter()),
              ),
            ),
          ),

          // ── Corner accent blobs ──
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x221A6FE8), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -40,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x1810B77F), Colors.transparent],
                ),
              ),
            ),
          ),

          // ── Pulsing rings ──
          Center(
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) => Stack(
                alignment: Alignment.center,
                children: [
                  for (int i = 0; i < 3; i++)
                    Transform.scale(
                      scale: _pulseAnim.value - (i * 0.15),
                      child: Container(
                        width: 160 + (i * 60.0),
                        height: 160 + (i * 60.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color.lerp(
                              const Color(0x301A6FE8),
                              Colors.transparent,
                              i / 3,
                            )!,
                            width: 0.8,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Orbiting particles ──
          AnimatedBuilder(
            animation: _rotateAnim,
            builder: (_, __) {
              final cx = size.width / 2;
              final cy = size.height / 2;
              return Stack(
                children: [
                  _OrbitDot(
                    cx: cx,
                    cy: cy,
                    angle: _rotateAnim.value,
                    radius: 130,
                    dotSize: 5,
                    color: const Color(0xCC1A6FE8),
                  ),
                  _OrbitDot(
                    cx: cx,
                    cy: cy,
                    angle: _rotateAnim.value + math.pi,
                    radius: 130,
                    dotSize: 3,
                    color: const Color(0x6610B77F),
                  ),
                  _OrbitDot(
                    cx: cx,
                    cy: cy,
                    angle: _rotateAnim.value + (math.pi * 0.6),
                    radius: 190,
                    dotSize: 4,
                    color: const Color(0x441A6FE8),
                  ),
                  _OrbitDot(
                    cx: cx,
                    cy: cy,
                    angle: _rotateAnim.value + (math.pi * 1.6),
                    radius: 190,
                    dotSize: 2.5,
                    color: const Color(0x3310B77F),
                  ),
                ],
              );
            },
          ),

          // ── Main center content ──
          Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    ScaleTransition(
                      scale: _scaleAnim,
                      child: FadeTransition(
                        opacity: _logoReveal,
                        child: _SplashLogo(shimmer: _shimmerAnim),
                      ),
                    ),

                    const SizedBox(height: 36),

                    // App name with shimmer
                    FadeTransition(
                      opacity: _textReveal,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.25),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: _mainCtrl,
                          curve: const Interval(0.38, 0.88,
                              curve: Curves.easeOutCubic),
                        )),
                        child: Column(
                          children: [
                            AnimatedBuilder(
                              animation: _shimmerAnim,
                              builder: (_, child) => ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  begin: Alignment(_shimmerAnim.value - 1, 0),
                                  end: Alignment(_shimmerAnim.value, 0),
                                  colors: const [
                                    Colors.white,
                                    Color(0xFF1A6FE8),
                                    Colors.white,
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ).createShader(bounds),
                                child: child,
                              ),
                              child: const Text(
                                AppConstants.appName,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1.2,
                                  height: 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Platform Sekolah Digital',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.35),
                                fontSize: 13,
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // School badge
                    ScaleTransition(
                      scale: _badgeReveal,
                      child: FadeTransition(
                        opacity: _badgeReveal,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A6FE8).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: const Color(0xFF1A6FE8).withOpacity(0.25),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            AppConstants.schoolName,
                            style: const TextStyle(
                              color: Color(0xFF1A6FE8),
                              fontSize: 12,
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 80),

                    // Loading indicator
                    FadeTransition(
                      opacity: _textReveal,
                      child: const _LoadingDots(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom copyright ──
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _textReveal,
              child: Center(
                child: Text(
                  '© ${DateTime.now().year} ${AppConstants.schoolName}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.15),
                    fontSize: 10.5,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Orbit dot helper ───────────────────────────────────────────────────────
class _OrbitDot extends StatelessWidget {
  const _OrbitDot({
    required this.cx,
    required this.cy,
    required this.angle,
    required this.radius,
    required this.dotSize,
    required this.color,
  });

  final double cx, cy, angle, radius, dotSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: cx + math.cos(angle) * radius - dotSize / 2,
      top: cy + math.sin(angle) * radius - dotSize / 2,
      child: Container(
        width: dotSize,
        height: dotSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.6),
              blurRadius: dotSize * 2.5,
              spreadRadius: dotSize * 0.5,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Splash logo ────────────────────────────────────────────────────────────
class _SplashLogo extends StatelessWidget {
  const _SplashLogo({required this.shimmer});
  final Animation<double> shimmer;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        Container(
          width: 116,
          height: 116,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF1A6FE8).withOpacity(0.15),
                Colors.transparent,
              ],
            ),
          ),
        ),
        // Logo box
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0D2554), Color(0xFF0A1A40)],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: const Color(0xFF1A6FE8).withOpacity(0.3),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A6FE8).withOpacity(0.2),
                blurRadius: 40,
                offset: const Offset(0, 12),
                spreadRadius: -4,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Inner highlight strip
              Positioned(
                top: 6,
                left: 6,
                right: 6,
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.06),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              // Letter S with gradient
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A6FE8), Color(0xFF10B77F)],
                ).createShader(bounds),
                child: const Text(
                  'S',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -2,
                    height: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Loading dots ───────────────────────────────────────────────────────────
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      4,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 700),
      ),
    );
    _anims = _controllers
        .map((c) => Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: c, curve: Curves.easeInOut),
            ))
        .toList();

    for (int i = 0; i < 4; i++) {
      Future.delayed(Duration(milliseconds: i * 180), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (i) {
        return AnimatedBuilder(
          animation: _anims[i],
          builder: (_, __) {
            final t = _anims[i].value;
            final isActive = t > 0.5;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: Color.lerp(
                  Colors.white.withOpacity(0.15),
                  const Color(0xFF1A6FE8),
                  t,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: const Color(0xFF1A6FE8).withOpacity(t * 0.5),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            );
          },
        );
      }),
    );
  }
}

// ── Background painter ─────────────────────────────────────────────────────
class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.1),
        radius: 0.9,
        colors: [
          const Color(0xFF0D2554).withOpacity(0.9),
          const Color(0xFFF0F7FF),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Hex grid painter ───────────────────────────────────────────────────────
class _HexGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A6FE8).withOpacity(0.018)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const double spacing = 44.0;
    for (double x = 0; x < size.width + spacing; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height + spacing; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
