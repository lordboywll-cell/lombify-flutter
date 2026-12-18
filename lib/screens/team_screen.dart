import 'package:flutter/material.dart';

import '../models/team.dart';
import '../services/data_store.dart';
import '../services/team_http.dart';
import '../utils/api_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/responsive_list.dart';
import '../widgets/team_card.dart';

/// Team Matching (CRUD 2): daftar, tambah, edit, hapus tim.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  final DataStore _store = DataStore.instance;

  void _showSnack(String message, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    // persist: false supaya SnackBar ber-aksi tetap hilang sendiri.
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        persist: false,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Buka form. Form mengirim Team kembali lewat Navigator.pop(context, team).
  Future<void> _openForm([Team? team]) async {
    final result = await Navigator.pushNamed(
      context,
      Routes.teamForm,
      arguments: team,
    );
    if (result is! Team || !mounted) return;
    try {
      await _store.saveTeam(result);
      if (!mounted) return;
      setState(() {});
      _showSnack(
        team == null ? 'Tim berhasil dibuat!' : 'Tim berhasil diperbarui!',
      );
    } catch (error) {
      if (mounted) tampilkanErrorApi(context, error);
    }
  }

  Future<void> _delete(Team team) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus Tim',
      message: 'Yakin ingin menghapus tim ini?',
      confirmLabel: 'Hapus',
    );
    if (!ok || !mounted) return;

    final removed = _store.removeTeam(team.id);
    // Sudah terhapus (mis. tombol ditekan dua kali).
    if (removed == null) return;
    setState(() {});
    tampilkanHapusDenganBatal(
      context,
      pesan: 'Tim berhasil dihapus!',
      hapusDiServer: () => TeamHttp.instance.hapus(team.id),
      kembalikan: () {
        _store.restoreTeam(removed.index, removed.team);
        if (mounted) setState(() {});
      },
    );
  }

  /// Tim + kategori (pilihan bidang di form tim) diambil dari API.
  Future<void> _muat() async {
    await Future.wait([_store.muatTeam(), _store.muatKategori()]);
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Portal Mahasiswa',
      currentRoute: Routes.team,
      body: ApiLoader(muat: _muat, builder: (context) => _isi()),
    );
  }

  Widget _isi() {
    final teams = _store.teamList;
    final userId = _store.currentUser?.id;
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
                    'Team Matching',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.darkPurple,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${teams.length} tim tersedia',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              key: const Key('team-add'),
              onPressed: () => _openForm(),
              child: const Text('+ Buat Tim'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ResponsiveList(
            cardExtent: 320,
            itemCount: teams.length,
            emptyMessage: 'Belum ada tim yang tersedia. Jadilah yang pertama membuat tim.',
            itemBuilder: (context, index) {
              final team = teams[index];
              final isOwner = team.userId == userId;
              return TeamCard(
                team: team,
                isOwner: isOwner,
                onEdit: isOwner ? () => _openForm(team) : null,
                onDelete: isOwner ? () => _delete(team) : null,
              );
            },
          ),
        ),
      ],
    );
  }
}
