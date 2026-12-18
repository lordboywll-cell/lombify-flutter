import 'package:flutter/material.dart';

import '../models/lomba.dart';
import '../utils/app_theme.dart';

/// Kartu lomba (mirip .card-item di PABW).
/// Tombol Edit/Hapus hanya muncul bila callback-nya diisi (halaman admin).
class LombaCard extends StatelessWidget {
  const LombaCard({
    super.key,
    required this.lomba,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final Lomba lomba;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isAdmin = onEdit != null || onDelete != null;

    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Di grid tingginya tetap, jadi deskripsi memakai sisa ruang.
            final bounded = constraints.hasBoundedHeight;
            final description = Text(
              lomba.deskripsi.isEmpty ? 'Belum ada deskripsi.' : lomba.deskripsi,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
            );

            return Column(
              mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 72,
                  color: const Color(0xFFE5E7EB),
                  child: const Icon(Icons.image_outlined,
                      size: 32, color: Color(0xFF9CA3AF)),
                ),
                if (bounded)
                  Expanded(child: _body(description))
                else
                  _body(description),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: isAdmin
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton.filledTonal(
                              tooltip: 'Edit',
                              onPressed: onEdit,
                              icon: const Icon(Icons.edit, color: Color(0xFF2563EB)),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip: 'Hapus',
                              onPressed: onDelete,
                              icon: const Icon(Icons.delete, color: AppColors.danger),
                            ),
                          ],
                        )
                      : TextButton.icon(
                          onPressed: onTap,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Lihat Detail'),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(Widget description) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _KategoriBadge(kategori: lomba.kategori),
          const SizedBox(height: 8),
          Text(
            lomba.namaLomba,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.darkPurple,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Flexible(child: description),
        ],
      ),
    );
  }
}

class _KategoriBadge extends StatelessWidget {
  const _KategoriBadge({required this.kategori});

  final String kategori;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.badgeBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        // Ekspresi kondisional: kategori kosong ditampilkan sebagai "Umum".
        kategori.isEmpty ? 'Umum' : kategori,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
