import 'package:flutter/material.dart';

import '../models/rekan.dart';
import '../utils/app_theme.dart';
import 'rekan_avatar.dart';

/// Satu baris rekan di tab Daftar (ListTile di dalam Card).
class RekanTile extends StatelessWidget {
  const RekanTile({super.key, required this.rekan, required this.onTap});

  final Rekan rekan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white.withValues(alpha: 0.9),
      child: ListTile(
        onTap: onTap,
        leading: RekanAvatar(url: rekan.foto, nama: rekan.namaLengkap),
        title: Text(
          rekan.namaLengkap,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.darkPurple,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          rekan.kampus,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

/// Kartu rekan di tab Galeri (GridView).
class RekanGridCard extends StatelessWidget {
  const RekanGridCard({super.key, required this.rekan, required this.onTap});

  final Rekan rekan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white.withValues(alpha: 0.9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RekanAvatar(url: rekan.foto, nama: rekan.namaLengkap, size: 64),
              const SizedBox(height: 10),
              Text(
                rekan.namaLengkap,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.darkPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                rekan.kampus,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
