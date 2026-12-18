import 'package:flutter/material.dart';

import '../models/lomba.dart';
import '../services/data_store.dart';
import '../utils/api_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/lomba_card.dart';
import '../widgets/lomba_form_dialog.dart';
import '../widgets/responsive_list.dart';

/// Manajemen Lomba (CRUD 1, admin).
class AdminLombaScreen extends StatefulWidget {
  const AdminLombaScreen({super.key});

  @override
  State<AdminLombaScreen> createState() => _AdminLombaScreenState();
}

class _AdminLombaScreenState extends State<AdminLombaScreen> {
  final DataStore _store = DataStore.instance;

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm([Lomba? lomba]) async {
    final result = await showDialog<Lomba>(
      context: context,
      builder: (_) => LombaFormDialog(lomba: lomba),
    );
    if (result == null || !mounted) return;
    try {
      await _store.saveLomba(result);
      if (!mounted) return;
      setState(() {});
      _showSnack(
        lomba == null
            ? 'Lomba berhasil ditambahkan.'
            : 'Lomba berhasil diperbarui.',
      );
    } catch (error) {
      if (mounted) tampilkanErrorApi(context, error);
    }
  }

  Future<void> _delete(Lomba lomba) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus Lomba',
      message: 'Yakin ingin menghapus data ini?',
      confirmLabel: 'Hapus',
    );
    if (!ok || !mounted) return;
    try {
      await _store.removeLomba(lomba.id);
      if (!mounted) return;
      setState(() {});
      _showSnack('Lomba berhasil dihapus.');
    } catch (error) {
      if (mounted) tampilkanErrorApi(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Manajemen Data Lomba',
      currentRoute: Routes.adminLomba,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Wrap: kalau judul + tombol nggak muat satu baris (layar sempit
          // atau font HP diperbesar), tombol turun ke baris bawah, jadi
          // nggak ada overflow dan teks tombol tetap utuh.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text(
                'Daftar Kompetisi / Lomba',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Lomba'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            // Lomba + kategori (untuk dropdown form) diambil dari API.
            child: ApiLoader(
              muat: _store.muatLombaDanKategori,
              builder: (context) => _daftar(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftar() {
    final list = _store.lombaList;
    return ResponsiveList(
      cardExtent: 300,
      itemCount: list.length,
      emptyMessage: 'Belum ada data lomba.',
      itemBuilder: (context, index) {
        final lomba = list[index];
        return LombaCard(
          lomba: lomba,
          onTap: () => _openForm(lomba),
          onEdit: () => _openForm(lomba),
          onDelete: () => _delete(lomba),
        );
      },
    );
  }
}
