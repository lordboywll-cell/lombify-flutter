import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Foto profil bulat dari internet (Image.network).
/// Kalau gambar gagal dimuat, tampil inisial nama.
/// Dipakai di daftar, galeri, dan detail rekan.
class RekanAvatar extends StatelessWidget {
  const RekanAvatar({
    super.key,
    required this.url,
    required this.nama,
    this.size = 48,
  });

  final String url;
  final String nama;
  final double size;

  @override
  Widget build(BuildContext context) {
    final inisial = nama.trim().isNotEmpty ? nama.trim()[0].toUpperCase() : '?';
    final fallback = Container(
      color: AppColors.badgeBg,
      alignment: Alignment.center,
      child: Text(
        inisial,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.4,
        ),
      ),
    );

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                errorBuilder: (context, error, stack) => fallback,
              ),
      ),
    );
  }
}
