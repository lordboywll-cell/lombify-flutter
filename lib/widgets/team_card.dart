import 'package:flutter/material.dart';

import '../models/team.dart';
import '../utils/app_theme.dart';

/// Palet warna badge skill, sama dengan $badgePalette di PABW.
const List<(Color, Color)> _skillPalette = [
  (Color(0xFFEDE9FE), Color(0xFF6D28D9)),
  (Color(0xFFE0F2FE), Color(0xFF0369A1)),
  (Color(0xFFDCFCE7), Color(0xFF15803D)),
  (Color(0xFFFEF3C7), Color(0xFFB45309)),
  (Color(0xFFFCE7F3), Color(0xFFBE185D)),
  (Color(0xFFF3E8FF), Color(0xFF7C3AED)),
];

/// Kartu tim untuk Team Matching (mirip mahasiswa/team/index.blade.php).
class TeamCard extends StatelessWidget {
  const TeamCard({
    super.key,
    required this.team,
    required this.isOwner,
    this.onEdit,
    this.onDelete,
  });

  final Team team;
  final bool isOwner;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bounded = constraints.hasBoundedHeight;
            final middle = _middle();
            return Column(
              mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                const SizedBox(height: 10),
                Text(
                  team.namaTeam,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                // Di grid (tinggi tetap) bagian tengah bisa di-scroll.
                if (bounded)
                  Expanded(child: SingleChildScrollView(child: middle))
                else
                  middle,
                const Divider(height: 20),
                _actions(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              team.bidang,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.account_circle, size: 16, color: Color(0xFF9CA3AF)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            team.ownerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ),
      ],
    );
  }

  Widget _middle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          team.deskripsi,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
        ),
        const SizedBox(height: 12),
        const Text(
          'KEBUTUHAN SKILL:',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (team.kebutuhanSkill.isEmpty)
              const Text('-', style: TextStyle(color: Color(0xFF9CA3AF))),
            for (var i = 0; i < team.kebutuhanSkill.length; i++)
              _SkillBadge(
                label: team.kebutuhanSkill[i],
                colors: _skillPalette[i % _skillPalette.length],
              ),
          ],
        ),
      ],
    );
  }

  Widget _actions() {
    if (!isOwner) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.person_add_alt_1, size: 18),
        label: const Text('Ajukan Gabung'),
      );
    }
    // Wrap: di kolom grid yang sempit tombol turun ke baris berikutnya.
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF2563EB)),
          onPressed: onEdit,
          icon: const Icon(Icons.edit_note, size: 18),
          label: const Text('Edit'),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Hapus'),
        ),
      ],
    );
  }
}

class _SkillBadge extends StatelessWidget {
  const _SkillBadge({required this.label, required this.colors});

  final String label;
  final (Color, Color) colors;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 12, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
