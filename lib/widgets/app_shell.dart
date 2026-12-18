import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/data_store.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import 'gradient_background.dart';

class _MenuItem {
  const _MenuItem(this.label, this.icon, this.route);

  final String label;
  final IconData icon;

  /// null = menu Keluar (logout).
  final String? route;
}

List<_MenuItem> _menuFor(AppUser? user) {
  final isAdmin = user?.isAdmin ?? false;
  final isMentor = user?.isMentor ?? false;
  return [
    if (isMentor) ...const [
      _MenuItem('Pengajuan Masuk', Icons.inbox_rounded, Routes.mentorBimbingan),
    ] else if (isAdmin) ...const [
      _MenuItem('Dashboard', Icons.home_rounded, Routes.adminDashboard),
      _MenuItem('Manajemen Lomba', Icons.emoji_events_rounded, Routes.adminLomba),
      _MenuItem('Manajemen Mentor', Icons.co_present_rounded, Routes.adminMentor),
      _MenuItem('Manajemen Mahasiswa', Icons.school_rounded, Routes.adminMahasiswa),
      _MenuItem('Notifikasi', Icons.campaign_rounded, Routes.adminNotifikasi),
    ] else ...const [
      _MenuItem('Beranda', Icons.home_rounded, Routes.beranda),
      _MenuItem('Team Matching', Icons.group_rounded, Routes.team),
      _MenuItem('Cari Rekan Tim', Icons.person_search_rounded, Routes.rekan),
      _MenuItem('Bimbingan Mentor', Icons.support_agent_rounded, Routes.bimbingan),
      _MenuItem('Notifikasi', Icons.notifications_rounded, Routes.notifikasi),
    ],
    const _MenuItem('Keluar', Icons.logout_rounded, null),
  ];
}

/// Logout dengan AlertDialog konfirmasi. Semua halaman lama dibuang dari
/// back stack supaya tombol back tidak membuka halaman yang butuh login.
Future<void> confirmLogout(BuildContext context) async {
  final ok = await showConfirmDialog(
    context,
    title: 'Keluar',
    message: 'Yakin ingin keluar dari akun?',
    confirmLabel: 'Keluar',
  );
  if (!ok || !context.mounted) return;
  final navigator = Navigator.of(context);
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  // POST /api/logout lalu token dihapus dari secure storage.
  await DataStore.instance.logout();
  navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false);
}

/// Kerangka halaman seperti PABW.
/// Lebar >= 600 px: sidebar tetap di kiri (dua panel).
/// Lebar < 600 px: AppBar + Drawer.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.body,
    this.floatingActionButton,
  });

  final String title;
  final String currentRoute;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final menu = _menuFor(DataStore.instance.currentUser);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        if (isWide) {
          return GradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: floatingActionButton,
              body: SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 260,
                      child: _Sidebar(menu: menu, currentRoute: currentRoute),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Header(title: title),
                            const SizedBox(height: 16),
                            Expanded(child: body),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return GradientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.white.withValues(alpha: 0.8),
              title: Text(
                title,
                style: const TextStyle(
                  color: AppColors.darkPurple,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ),
            drawer: Drawer(
              child: _Sidebar(menu: menu, currentRoute: currentRoute),
            ),
            floatingActionButton: floatingActionButton,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: body,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.menu, required this.currentRoute});

  final List<_MenuItem> menu;
  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        // ListView supaya sidebar tidak overflow di landscape yang pendek.
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'LOMBIFY.',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 32),
            for (final item in menu)
              _MenuTile(
                item: item,
                active: item.route == currentRoute,
                onTap: () {
                  if (item.route == null) {
                    confirmLogout(context);
                  } else if (item.route != currentRoute) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    Navigator.pushReplacementNamed(context, item.route!);
                  } else if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
                    Navigator.pop(context);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final _MenuItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : AppColors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: active ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(item.icon, color: color, size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.darkPurple,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onPressed: () => confirmLogout(context),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
