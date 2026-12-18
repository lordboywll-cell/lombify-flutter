import 'package:flutter/material.dart';

import '../services/data_store.dart';
import '../utils/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/notifikasi_card.dart';
import '../widgets/responsive_list.dart';

/// Notifikasi di sisi mahasiswa: cuma baca pengumuman dari admin.
class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Portal Mahasiswa',
      currentRoute: Routes.notifikasi,
      body: ApiLoader(
        muat: DataStore.instance.muatNotifikasi,
        builder: (context) => _isi(context),
      ),
    );
  }

  Widget _isi(BuildContext context) {
    final list = DataStore.instance.notifikasiList;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Notifikasi',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.darkPurple,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '${list.length} pengumuman dari admin',
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ResponsiveList(
            cardExtent: 190,
            itemCount: list.length,
            emptyMessage: 'Belum ada pengumuman dari admin.',
            itemBuilder: (context, index) {
              final notifikasi = list[index];
              return NotifikasiCard(
                notifikasi: notifikasi,
                onTap: () => showNotifikasiSheet(context, notifikasi),
              );
            },
          ),
        ),
      ],
    );
  }
}
