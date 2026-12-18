import 'package:flutter/material.dart';

import '../models/rekan.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/gradient_background.dart';
import '../widgets/rekan_avatar.dart';

/// Detail rekan. Data diterima dari Cari Rekan lewat `arguments`,
/// dan dikirim balik dengan Navigator.pop(context, rekan) kalau diajak.
class RekanDetailScreen extends StatelessWidget {
  const RekanDetailScreen({super.key});

  Future<void> _ajak(BuildContext context, Rekan rekan) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Ajak ke Tim',
      message: 'Ajak ${rekan.namaLengkap} gabung ke tim kamu?',
      confirmLabel: 'Ajak',
    );
    if (ok && context.mounted) Navigator.pop(context, rekan);
  }

  @override
  Widget build(BuildContext context) {
    final rekan = ModalRoute.of(context)?.settings.arguments as Rekan?;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withValues(alpha: 0.8),
          title: const Text('Detail Rekan'),
        ),
        body: rekan == null
            ? const Center(child: Text('Data rekan tidak ditemukan.'))
            : SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Card(
                        color: Colors.white.withValues(alpha: 0.9),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: RekanAvatar(
                                  url: rekan.foto,
                                  nama: rekan.namaLengkap,
                                  size: 96,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                rekan.namaLengkap,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.darkPurple,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ListTile(
                                leading: const Icon(Icons.school_rounded),
                                title: const Text('Kampus'),
                                subtitle: Text(rekan.kampus),
                              ),
                              ListTile(
                                leading: const Icon(Icons.work_outline_rounded),
                                title: const Text('Keahlian'),
                                subtitle: Text(rekan.keahlian),
                              ),
                              ListTile(
                                leading: const Icon(Icons.location_on_outlined),
                                title: const Text('Kota'),
                                subtitle: Text(rekan.kota),
                              ),
                              ListTile(
                                leading: const Icon(Icons.email_outlined),
                                title: const Text('Email'),
                                subtitle: Text(rekan.email),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () => _ajak(context, rekan),
                                icon: const Icon(Icons.group_add_rounded),
                                label: const Text('Ajak ke Tim'),
                              ),
                            ],
                          ),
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
