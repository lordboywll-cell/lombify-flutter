import 'package:flutter/material.dart';

import '../models/lomba.dart';
import '../utils/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/gradient_background.dart';

/// Detail lomba. Data lomba diterima dari Beranda lewat `arguments`.
class LombaDetailScreen extends StatelessWidget {
  const LombaDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lomba = ModalRoute.of(context)!.settings.arguments as Lomba;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withValues(alpha: 0.8),
          title: const Text('Detail Lomba'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.badgeBg,
                            child: Icon(Icons.emoji_events_rounded,
                                color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Kategori: ${lomba.kategori}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        lomba.namaLomba,
                        style: const TextStyle(
                          color: AppColors.darkPurple,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        lomba.deskripsi.isNotEmpty
                            ? lomba.deskripsi
                            : 'Belum ada deskripsi untuk lomba ini.',
                        style: const TextStyle(
                          color: Color(0xFF4B5563),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          // Buang Beranda + Detail dari stack, Team jadi halaman utama.
                          onPressed: () => Navigator.pushNamedAndRemoveUntil(
                              context, Routes.team, (_) => false),
                          icon: const Icon(Icons.group_add_rounded),
                          label: const Text('Bentuk Tim Lomba'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
