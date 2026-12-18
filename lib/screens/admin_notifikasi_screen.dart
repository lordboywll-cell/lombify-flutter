import 'package:flutter/material.dart';

import '../models/notifikasi.dart';
import '../services/data_store.dart';
import '../services/notifikasi_http.dart';
import '../utils/api_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/notifikasi_card.dart';
import '../widgets/notifikasi_form_dialog.dart';
import '../widgets/responsive_list.dart';

/// Notifikasi / pengumuman broadcast (CRUD 4, admin).
/// Yang dibuat di sini langsung muncul di menu Notifikasi mahasiswa.
class AdminNotifikasiScreen extends StatefulWidget {
  const AdminNotifikasiScreen({super.key});

  @override
  State<AdminNotifikasiScreen> createState() => _AdminNotifikasiScreenState();
}

class _AdminNotifikasiScreenState extends State<AdminNotifikasiScreen> {
  final DataStore _store = DataStore.instance;

  void _showSnack(String message, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        persist: false,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _openForm([Notifikasi? notifikasi]) async {
    final result = await showDialog<Notifikasi>(
      context: context,
      builder: (_) => NotifikasiFormDialog(notifikasi: notifikasi),
    );
    if (result == null || !mounted) return;
    try {
      await _store.saveNotifikasi(result);
      if (!mounted) return;
      setState(() {});
      _showSnack(
        notifikasi == null
            ? 'Pengumuman berhasil dikirim ke semua mahasiswa.'
            : 'Pengumuman berhasil diperbarui.',
      );
    } catch (error) {
      if (mounted) tampilkanErrorApi(context, error);
    }
  }

  Future<void> _delete(Notifikasi notifikasi) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus Pengumuman',
      message:
          'Yakin ingin menghapus pengumuman "${notifikasi.judul}"? '
          'Mahasiswa tidak akan melihatnya lagi.',
      confirmLabel: 'Hapus',
    );
    if (!ok || !mounted) return;
    final removed = _store.removeNotifikasi(notifikasi.id);
    if (removed == null) return;
    setState(() {});
    tampilkanHapusDenganBatal(
      context,
      pesan: 'Pengumuman berhasil dihapus.',
      hapusDiServer: () => NotifikasiHttp.instance.hapus(notifikasi.id),
      kembalikan: () {
        _store.restoreNotifikasi(removed.index, removed.notifikasi);
        if (mounted) setState(() {});
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Notifikasi & Pengumuman',
      currentRoute: Routes.adminNotifikasi,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text(
                'Daftar Pengumuman',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.campaign_rounded),
                label: const Text('Buat Pengumuman'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ApiLoader(
              muat: _store.muatNotifikasi,
              builder: (context) => _daftar(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftar() {
    final list = _store.notifikasiList;
    return ResponsiveList(
      cardExtent: 230,
      itemCount: list.length,
      emptyMessage: 'Belum ada pengumuman.',
      itemBuilder: (context, index) {
        final notifikasi = list[index];
        return NotifikasiCard(
          notifikasi: notifikasi,
          onTap: () => showNotifikasiSheet(context, notifikasi),
          onEdit: () => _openForm(notifikasi),
          onDelete: () => _delete(notifikasi),
        );
      },
    );
  }
}
