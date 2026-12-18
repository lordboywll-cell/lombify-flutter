import 'package:flutter/material.dart';

import '../services/data_store.dart';
import '../utils/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/lomba_card.dart';
import '../widgets/responsive_list.dart';

/// Beranda mahasiswa (mahasiswa_beranda.blade.php).
/// Lomba dikelompokkan per kategori memakai `Map<String, List<Lomba>>`.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Portal Mahasiswa',
      currentRoute: Routes.beranda,
      // Daftar lomba diambil dari GET /api/lomba.
      body: ApiLoader(
        muat: DataStore.instance.muatLomba,
        builder: (context) => _isi(context),
      ),
    );
  }

  Widget _isi(BuildContext context) {
    final grouped = DataStore.instance.lombaByKategori();
    final user = DataStore.instance.currentUser;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _WelcomeCard(name: user?.name ?? 'Mahasiswa'),
        const SizedBox(height: 24),
        const Text(
          'Rekomendasi Lomba Terbaru',
          style: TextStyle(
            color: AppColors.darkPurple,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (grouped.isEmpty)
          const Text(
            'Belum ada rekomendasi lomba terbaru.',
            style: TextStyle(color: AppColors.muted),
          ),
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 10),
            child: Text(
              '${entry.key} (${entry.value.length})',
              style: const TextStyle(
                color: AppColors.textMain,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ResponsiveList(
            shrinkWrap: true,
            cardExtent: 300,
            itemCount: entry.value.length,
            itemBuilder: (context, index) {
              final lomba = entry.value[index];
              return LombaCard(
                lomba: lomba,
                onTap: () => Navigator.pushNamed(
                  context,
                  Routes.lombaDetail,
                  arguments: lomba,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, Color(0xFF6D28D9)],
          ),
        ),
        // Stack: lingkaran dekoratif di belakang teks sambutan.
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat Datang Mahasiswa! 🚀',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Halo $name, temukan kompetisi terbaik, kembangkan portofolio, '
                    'dan dapatkan bimbingan langsung dari para mentor ahli.',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
