import 'package:flutter/material.dart';

import '../models/pengajuan_bimbingan.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';

/// Warna latar dan teks badge status.
(Color, Color) _warnaStatus(String status) {
  switch (status) {
    case PengajuanBimbingan.statusDiterima:
      return (const Color(0xFFDCFCE7), const Color(0xFF15803D));
    case PengajuanBimbingan.statusDitolak:
      return (const Color(0xFFFEE2E2), const Color(0xFFB91C1C));
    default:
      return (const Color(0xFFFEF3C7), const Color(0xFFB45309));
  }
}

/// Kartu pengajuan bimbingan. Dipakai di dua sisi:
/// - mahasiswa: keterangan = nama mentor, aksi = Edit/Hapus
/// - mentor: keterangan = nama mahasiswa, aksi = Terima/Tolak
class PengajuanCard extends StatelessWidget {
  const PengajuanCard({
    super.key,
    required this.pengajuan,
    required this.keterangan,
    required this.ikonKeterangan,
    required this.aksi,
    this.keteranganKosong = 'Data sudah tidak tersedia',
  });

  final PengajuanBimbingan pengajuan;

  /// null kalau datanya sudah dihapus admin.
  final String? keterangan;
  final IconData ikonKeterangan;
  final String keteranganKosong;

  /// Baris tombol di bagian bawah kartu.
  final Widget aksi;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _warnaStatus(pengajuan.status);

    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bounded = constraints.hasBoundedHeight;
            final tengah = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pengajuan.topik,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.darkPurple,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(ikonKeterangan, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        keterangan ?? keteranganKosong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: keterangan == null
                              ? AppColors.danger
                              : AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (pengajuan.catatan.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    pengajuan.catatan,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
                  ),
                ],
              ],
            );

            return Column(
              mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        pengajuan.status,
                        style: TextStyle(
                          color: fg,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        formatTanggal(pengajuan.tanggal),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style:
                            const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (bounded)
                  Expanded(child: SingleChildScrollView(child: tengah))
                else
                  tengah,
                const Divider(height: 20),
                aksi,
              ],
            );
          },
        ),
      ),
    );
  }
}
