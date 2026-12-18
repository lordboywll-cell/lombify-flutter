import 'package:flutter/material.dart';

import '../models/pengajuan_bimbingan.dart';
import '../services/data_store.dart';
import '../utils/api_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/pengajuan_card.dart';
import '../widgets/responsive_list.dart';

/// Halaman akun mentor: pengajuan bimbingan yang masuk ke dia.
/// Mentor cuma bisa Terima atau Tolak, hasilnya langsung kelihatan
/// di halaman Bimbingan Mentor punya mahasiswa.
class MentorBimbinganScreen extends StatefulWidget {
  const MentorBimbinganScreen({super.key});

  @override
  State<MentorBimbinganScreen> createState() => _MentorBimbinganScreenState();
}

class _MentorBimbinganScreenState extends State<MentorBimbinganScreen> {
  final DataStore _store = DataStore.instance;

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Kirim status baru ke server (PUT /api/bimbingan/{id}).
  Future<void> _ubahStatus(
    PengajuanBimbingan pengajuan,
    String status,
    String pesan,
  ) async {
    try {
      final ok = await _store.ubahStatusPengajuan(pengajuan.id, status);
      if (!ok || !mounted) return;
      setState(() {});
      _showSnack(pesan);
    } catch (error) {
      if (mounted) tampilkanErrorApi(context, error);
    }
  }

  Future<void> _terima(PengajuanBimbingan pengajuan) => _ubahStatus(
    pengajuan,
    PengajuanBimbingan.statusDiterima,
    'Pengajuan "${pengajuan.topik}" diterima.',
  );

  Future<void> _tolak(PengajuanBimbingan pengajuan) async {
    final yakin = await showConfirmDialog(
      context,
      title: 'Tolak Pengajuan',
      message:
          'Yakin ingin menolak pengajuan "${pengajuan.topik}"? '
          'Status ini tidak bisa diubah lagi.',
      confirmLabel: 'Tolak',
    );
    if (!yakin || !mounted) return;
    await _ubahStatus(
      pengajuan,
      PengajuanBimbingan.statusDitolak,
      'Pengajuan "${pengajuan.topik}" ditolak.',
    );
  }

  Widget _tombolAksi(PengajuanBimbingan pengajuan) {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      children: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => _tolak(pengajuan),
          icon: const Icon(Icons.close_rounded, size: 18),
          label: const Text('Tolak'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF15803D),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          onPressed: () => _terima(pengajuan),
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Terima'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Portal Mentor',
      currentRoute: Routes.mentorBimbingan,
      body: ApiLoader(muat: _store.muatPengajuan, builder: (context) => _isi()),
    );
  }

  Widget _isi() {
    // Server mengirim semua pengajuan ke akun mentor; yang tampil cuma
    // pengajuan ke data mentor milik akun ini.
    final mentorId = _store.currentUser?.mentorId;
    final list = mentorId == null
        ? <PengajuanBimbingan>[]
        : _store.pengajuanUntukMentor(mentorId);
    final menunggu = list.where((p) => p.bisaDiubah).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Pengajuan Masuk',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.darkPurple,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '$menunggu menunggu jawaban dari ${list.length} pengajuan',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ResponsiveList(
            cardExtent: 240,
            itemCount: list.length,
            emptyMessage: 'Belum ada mahasiswa yang mengajukan bimbingan.',
            itemBuilder: (context, index) {
              final pengajuan = list[index];
              return PengajuanCard(
                pengajuan: pengajuan,
                keterangan:
                    pengajuan.namaMahasiswa ??
                    _store.userById(pengajuan.userId)?.name,
                ikonKeterangan: Icons.school_rounded,
                keteranganKosong: 'Mahasiswa sudah tidak terdaftar',
                aksi: pengajuan.bisaDiubah
                    ? _tombolAksi(pengajuan)
                    : Text(
                        pengajuan.status == PengajuanBimbingan.statusDiterima
                            ? 'Sudah kamu terima.'
                            : 'Sudah kamu tolak.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}
