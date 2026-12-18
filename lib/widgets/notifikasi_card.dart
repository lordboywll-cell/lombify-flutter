import 'package:flutter/material.dart';

import '../models/notifikasi.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';

/// Ikon dan warna badge per kategori pengumuman.
(IconData, Color) gayaKategori(String kategori) {
  switch (kategori) {
    case 'Maintenance':
      return (Icons.build_rounded, const Color(0xFFB45309));
    case 'Lomba':
      return (Icons.emoji_events_rounded, const Color(0xFF15803D));
    default:
      return (Icons.campaign_rounded, AppColors.primary);
  }
}

/// Kartu pengumuman. Dipakai di sisi admin (ada tombol Edit/Hapus)
/// dan sisi mahasiswa (onEdit/onDelete null = cuma baca).
class NotifikasiCard extends StatelessWidget {
  const NotifikasiCard({
    super.key,
    required this.notifikasi,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final Notifikasi notifikasi;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  bool get _bisaDikelola => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = gayaKategori(notifikasi.kategori);

    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Di grid tingginya tetap, jadi isi tengah dibuat bisa di-scroll.
              final bounded = constraints.hasBoundedHeight;
              final isi = Text(
                notifikasi.isi,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
              );
              return Column(
                mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: color.withValues(alpha: 0.12),
                        child: Icon(icon, color: color, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${notifikasi.kategori} • ${formatTanggal(notifikasi.tanggal)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    notifikasi.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.darkPurple,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (bounded)
                    Expanded(child: SingleChildScrollView(child: isi))
                  else
                    isi,
                  if (_bisaDikelola)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit, color: Color(0xFF2563EB)),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete, color: AppColors.danger),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// BottomSheet isi lengkap pengumuman (dipakai admin dan mahasiswa).
void showNotifikasiSheet(BuildContext context, Notifikasi notifikasi) {
  final (icon, color) = gayaKategori(notifikasi.kategori);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${notifikasi.kategori} • ${formatTanggal(notifikasi.tanggal)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              notifikasi.judul,
              style: const TextStyle(
                color: AppColors.darkPurple,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(notifikasi.isi, style: const TextStyle(color: AppColors.textMain)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    ),
  );
}
