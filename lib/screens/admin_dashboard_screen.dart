import 'package:flutter/material.dart';

import '../services/data_store.dart';
import '../utils/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';

/// Dashboard admin: sapaan dan ringkasan jumlah data.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Dashboard Admin',
      currentRoute: Routes.adminDashboard,
      // Jumlah data diambil dari lima endpoint API sekaligus.
      body: ApiLoader(
        muat: DataStore.instance.muatDashboard,
        builder: (context) => _isi(),
      ),
    );
  }

  Widget _isi() {
    final store = DataStore.instance;
    final name = store.currentUser?.name ?? 'Admin';
    final stats = [
      _StatCard(
        label: 'Total Lomba',
        value: store.lombaList.length,
        icon: Icons.emoji_events_rounded,
        color: AppColors.primary,
      ),
      _StatCard(
        label: 'Total Mentor',
        value: store.mentorList.length,
        icon: Icons.co_present_rounded,
        color: const Color(0xFF0369A1),
      ),
      _StatCard(
        label: 'Tim Terbentuk',
        value: store.teamList.length,
        icon: Icons.group_rounded,
        color: const Color(0xFF15803D),
      ),
      _StatCard(
        label: 'Total Mahasiswa',
        value: store.mahasiswaList.length,
        icon: Icons.school_rounded,
        color: const Color(0xFFB45309),
      ),
      _StatCard(
        label: 'Pengumuman',
        value: store.notifikasiList.length,
        icon: Icons.campaign_rounded,
        color: const Color(0xFFBE185D),
      ),
    ];

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, Color(0xFF6D28D9)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat datang, $name',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kelola data lomba, mentor, mahasiswa, dan pengumuman LOMBIFY dari sini.',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            // Lebar cukup: kartu statistik berjajar (Row + Expanded),
            // 3 per baris kalau lebar banget, 2 per baris kalau sedang.
            if (constraints.maxWidth >= 500) {
              final perBaris = constraints.maxWidth >= 900 ? 3 : 2;
              return Column(
                children: [
                  for (var mulai = 0; mulai < stats.length; mulai += perBaris)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          for (var i = mulai; i < mulai + perBaris; i++) ...[
                            if (i > mulai) const SizedBox(width: 16),
                            // Slot kosong biar kartu di baris terakhir
                            // lebarnya sama dengan baris atas.
                            Expanded(
                              child: i < stats.length
                                  ? stats[i]
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              );
            }
            return Column(
              children: [
                for (final stat in stats)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: stat,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
