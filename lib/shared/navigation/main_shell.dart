// lib/shared/navigation/main_shell.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_router.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/models/user_model.dart';

class _SC {
  static const surface = Color(0xFFFFFFFF);
  static const bg = Color(0xFFF0F7FF);
  static const border = Color(0xFFD6E8FF);
  static const brand = Color(0xFF1A6FE8);
  static const green = Color(0xFF10B77F);
  static const text3 = Color(0xFFAABDD4);
}

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.login);
      });
      return const Scaffold(
        backgroundColor: Color(0xFFF0F7FF),
        body: Center(
          child: CircularProgressIndicator(
              color: Color(0xFF1A6FE8), strokeWidth: 2.5),
        ),
      );
    }

    return _MobileShell(user: user, child: child);
  }
}

class _MobileShell extends ConsumerWidget {
  const _MobileShell({required this.user, required this.child});
  final UserModel user;
  final Widget child;

  /// Nav items per role — hanya 5 tab yang paling sering diakses
  List<_NavBarItem> _navItems(String role) => switch (role) {
        'siswa' => [
            _NavBarItem(AppRoutes.dashboard, Icons.home_rounded,
                Icons.home_outlined, 'Beranda'),
            _NavBarItem(AppRoutes.siswaJadwal, Icons.calendar_today_rounded,
                Icons.calendar_today_outlined, 'Jadwal'),
            _NavBarItem(AppRoutes.siswaAbsensi, Icons.fingerprint,
                Icons.fingerprint, 'Absensi'),
            _NavBarItem(AppRoutes.notifikasi, Icons.notifications_rounded,
                Icons.notifications_outlined, 'Notifikasi'),
            _NavBarItem(AppRoutes.profile, Icons.person_rounded,
                Icons.person_outline, 'Profil'),
          ],
        _ /* orang_tua */ => [
            _NavBarItem(AppRoutes.dashboard, Icons.home_rounded,
                Icons.home_outlined, 'Beranda'),
            _NavBarItem(AppRoutes.ortuAbsensi, Icons.check_circle_rounded,
                Icons.check_circle_outline, 'Kehadiran'),
            _NavBarItem(AppRoutes.ortuNilai, Icons.bar_chart_rounded,
                Icons.bar_chart_outlined, 'Nilai'),
            _NavBarItem(AppRoutes.notifikasi, Icons.notifications_rounded,
                Icons.notifications_outlined, 'Notifikasi'),
            _NavBarItem(AppRoutes.profile, Icons.person_rounded,
                Icons.person_outline, 'Profil'),
          ],
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = GoRouterState.of(context).matchedLocation;
    final items = _navItems(user.role);

    // Tentukan tab aktif berdasarkan prefix route
    int activeIndex = 0;
    for (int i = 0; i < items.length; i++) {
      final r = items[i].route;
      if (r == AppRoutes.dashboard) {
        if (loc == r) {
          activeIndex = i;
          break;
        }
      } else if (loc.startsWith(r)) {
        activeIndex = i;
        break;
      }
    }

    return Scaffold(
      backgroundColor: _SC.bg,
      body: child,
      bottomNavigationBar: _BottomNav(items: items, activeIndex: activeIndex),
    );
  }
}

class _NavBarItem {
  const _NavBarItem(this.route, this.iconActive, this.iconInactive, this.label);
  final String route;
  final IconData iconActive, iconInactive;
  final String label;
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.items, required this.activeIndex});
  final List<_NavBarItem> items;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _SC.surface,
        border: Border(top: BorderSide(color: _SC.border)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A6FE8).withOpacity(0.07),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: items.asMap().entries.map((e) {
              final i = e.key;
              final item = e.value;
              final isActive = i == activeIndex;
              return Expanded(
                child: _BottomNavTile(
                  item: item,
                  isActive: isActive,
                  onTap: () => context.go(item.route),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _BottomNavTile extends StatelessWidget {
  const _BottomNavTile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });
  final _NavBarItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(
              gradient: isActive
                  ? const LinearGradient(
                      colors: [_SC.brand, _SC.green],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              color: isActive ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Icon(
              isActive ? item.iconActive : item.iconInactive,
              size: 21,
              color: isActive ? Colors.white : _SC.text3,
            ),
          ),
          const SizedBox(height: 2),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? _SC.brand : _SC.text3,
            ),
            child: Text(item.label),
          ),
        ],
      ),
    );
  }
}
