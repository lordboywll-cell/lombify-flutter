import 'package:flutter/material.dart';

import '../models/pengajuan_bimbingan.dart';
import '../services/bimbingan_http.dart';
import '../services/data_store.dart';
import '../utils/api_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/pengajuan_card.dart';
import '../widgets/pengajuan_form_dialog.dart';
import '../widgets/responsive_list.dart';

/// Pengajuan bimbingan ke mentor (CRUD 6, mahasiswa).
/// Mahasiswa cuma lihat dan kelola pengajuannya sendiri.
class BimbinganScreen extends StatefulWidget {
  const BimbinganScreen({super.key});

  @override
  State<BimbinganScreen> createState() => _BimbinganScreenState();
}

class _BimbinganScreenState extends State<BimbinganScreen> {
  final DataStore _store = DataStore.instance;

  int get _userId => _store.currentUser?.id ?? 0;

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

  Future<void> _openForm([PengajuanBimbingan? pengajuan]) async {
    final result = await showDialog<PengajuanBimbingan>(
      context: context,
      builder: (_) =>
          PengajuanFormDialog(userId: _userId, pengajuan: pengajuan),
    );
    if (result == null || !mounted) return;
    try {
      await _store.savePengajuan(result);
      if (!mounted) return;
      setState(() {});
      _showSnack(
        pengajuan == null
            ? 'Pengajuan bimbingan berhasil dikirim.'
            : 'Pengajuan bimbingan berhasil diperbarui.',
      );
    } catch (error) {
      if (mounted) tampilkanErrorApi(context, error);
    }
  }

  Future<void> _delete(PengajuanBimbingan pengajuan) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus Pengajuan',
      message: 'Yakin ingin membatalkan pengajuan "${pengajuan.topik}"?',
      confirmLabel: 'Hapus',
    );
    if (!ok || !mounted) return;
    final removed = _store.removePengajuan(pengajuan.id);
    if (removed == null) return;
    setState(() {});
    tampilkanHapusDenganBatal(
      context,
      pesan: 'Pengajuan bimbingan dihapus.',
      hapusDiServer: () => BimbinganHttp.instance.hapus(pengajuan.id),
      kembalikan: () {
        _store.restorePengajuan(removed.index, removed.pengajuan);
        if (mounted) setState(() {});
      },
    );
  }

  Widget _tombolAksi(PengajuanBimbingan pengajuan) {
    // Wrap: di kolom grid yang sempit tombol turun ke baris berikutnya.
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      children: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF2563EB)),
          onPressed: () => _openForm(pengajuan),
          icon: const Icon(Icons.edit_note, size: 18),
          label: const Text('Edit'),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => _delete(pengajuan),
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Hapus'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Portal Mahasiswa',
      currentRoute: Routes.bimbingan,
      // Pengajuan + daftar mentor (pilihan di form) diambil dari API.
      body: ApiLoader(
        muat: _store.muatPengajuanDanMentor,
        builder: (context) => _isi(),
      ),
    );
  }

  Widget _isi() {
    final list = _store.pengajuanMilik(_userId);
    final menunggu = list.where((p) => p.bisaDiubah).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bimbingan Mentor',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.darkPurple,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${list.length} pengajuan, $menunggu menunggu',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              key: const Key('pengajuan-add'),
              onPressed: () => _openForm(),
              child: const Text('+ Ajukan'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ResponsiveList(
            cardExtent: 240,
            itemCount: list.length,
            emptyMessage:
                'Belum ada pengajuan. Ajukan bimbingan ke mentor pilihanmu.',
            itemBuilder: (context, index) {
              final pengajuan = list[index];
              return PengajuanCard(
                pengajuan: pengajuan,
                keterangan:
                    pengajuan.namaMentor ??
                    _store.mentorById(pengajuan.mentorId)?.namaMentor,
                ikonKeterangan: Icons.co_present_rounded,
                keteranganKosong: 'Mentor sudah tidak tersedia',
                aksi: pengajuan.bisaDiubah
                    ? _tombolAksi(pengajuan)
                    : const Text(
                        'Sudah diproses mentor, tidak bisa diubah.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}
