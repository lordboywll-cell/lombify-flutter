import 'package:flutter/material.dart';

import '../models/mentor.dart';
import '../services/data_store.dart';
import '../services/mentor_http.dart';
import '../utils/api_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/api_loader.dart';
import '../widgets/app_shell.dart';
import '../widgets/mentor_card.dart';
import '../widgets/mentor_form_dialog.dart';
import '../widgets/responsive_list.dart';

/// Manajemen Mentor (CRUD 3, admin).
class AdminMentorScreen extends StatefulWidget {
  const AdminMentorScreen({super.key});

  @override
  State<AdminMentorScreen> createState() => _AdminMentorScreenState();
}

class _AdminMentorScreenState extends State<AdminMentorScreen> {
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

  Future<void> _openForm([Mentor? mentor]) async {
    final result = await showDialog<Mentor>(
      context: context,
      builder: (_) => MentorFormDialog(mentor: mentor),
    );
    if (result == null || !mounted) return;
    try {
      await _store.saveMentor(result);
      if (!mounted) return;
      setState(() {});
      _showSnack(
        mentor == null
            ? 'Mentor berhasil ditambahkan.'
            : 'Data mentor berhasil diperbarui.',
      );
    } catch (error) {
      if (mounted) tampilkanErrorApi(context, error);
    }
  }

  Future<void> _delete(Mentor mentor) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus Mentor',
      message: 'Yakin ingin menghapus mentor ${mentor.namaMentor}?',
      confirmLabel: 'Hapus',
    );
    if (!ok || !mounted) return;
    final removed = _store.removeMentor(mentor.id);
    // Sudah terhapus (mis. tombol ditekan dua kali).
    if (removed == null) return;
    setState(() {});
    tampilkanHapusDenganBatal(
      context,
      pesan: 'Mentor berhasil dihapus.',
      hapusDiServer: () => MentorHttp.instance.hapus(mentor.id),
      kembalikan: () {
        // Kembali ke posisi semula di List.
        _store.restoreMentor(removed.index, removed.mentor);
        if (mounted) setState(() {});
      },
    );
  }

  /// BottomSheet berisi detail singkat mentor.
  void _showDetail(Mentor mentor) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.badgeBg,
                child: Icon(
                  Icons.co_present_rounded,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                mentor.namaMentor,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mentor.spesialisasi,
                style: const TextStyle(color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                'Mentor ID: ${mentor.id}',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Manajemen Data Mentor',
      currentRoute: Routes.adminMentor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Wrap: kalau judul + tombol nggak muat satu baris (layar sempit
          // atau font HP diperbesar), tombol turun ke baris bawah, jadi
          // nggak ada overflow dan teks tombol tetap utuh.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text(
                'Daftar Mentor',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Mentor'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ApiLoader(
              muat: _store.muatMentor,
              builder: (context) => _daftar(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftar() {
    final list = _store.mentorList;
    return ResponsiveList(
      cardExtent: 200,
      itemCount: list.length,
      emptyMessage: 'Belum ada data mentor.',
      itemBuilder: (context, index) {
        final mentor = list[index];
        return MentorCard(
          mentor: mentor,
          onTap: () => _showDetail(mentor),
          onEdit: () => _openForm(mentor),
          onDelete: () => _delete(mentor),
        );
      },
    );
  }
}
