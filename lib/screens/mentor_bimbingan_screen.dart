import 'package:flutter/material.dart';

import '../models/pengajuan_bimbingan.dart';
import '../services/data_store.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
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

  void _terima(PengajuanBimbingan pengajuan) {
    final ok = _store.ubahStatusPengajuan(
        pengajuan.id, PengajuanBimbingan.statusDiterima);
    if (!ok) return;
    setState(() {});
    _showSnack('Pengajuan "${pengajuan.topik}" diterima.');
  }

  Future<void> _tolak(PengajuanBimbingan pengajuan) async {
    final yakin = await showConfirmDialog(
      context,
      title: 'Tolak Pengajuan',
      message: 'Yakin ingin menolak pengajuan "${pengajuan.topik}"? '
          'Status ini tidak bisa diubah lagi.',
      confirmLabel: 'Tolak',
    );
    if (!yakin || !mounted) return;
    final ok = _store.ubahStatusPengajuan(
        pengajuan.id, PengajuanBimbingan.statusDitolak);
    if (!ok) return;
    setState(() {});
    _showSnack('Pengajuan "${pengajuan.topik}" ditolak.');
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
    final mentorId = _store.currentUser?.mentorId;
    final list = mentorId == null
        ? <PengajuanBimbingan>[]
        : _store.pengajuanUntukMentor(mentorId);
    final menunggu = list.where((p) => p.bisaDiubah).length;

    return AppShell(
      title: 'Portal Mentor',
      currentRoute: Routes.mentorBimbingan,
      body: Column(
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
                  keterangan: _store.userById(pengajuan.userId)?.name,
                  ikonKeterangan: Icons.school_rounded,
                  keteranganKosong: 'Mahasiswa sudah tidak terdaftar',
                  aksi: pengajuan.bisaDiubah
                      ? _tombolAksi(pengajuan)
                      : Text(
                          pengajuan.status == PengajuanBimbingan.statusDiterima
                              ? 'Sudah kamu terima.'
                              : 'Sudah kamu tolak.',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
