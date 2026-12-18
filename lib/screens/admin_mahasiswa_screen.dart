import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/data_store.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/app_shell.dart';
import '../widgets/mahasiswa_card.dart';
import '../widgets/mahasiswa_form_dialog.dart';
import '../widgets/responsive_list.dart';

/// Manajemen Mahasiswa (CRUD 5, admin): kelola akun pengguna mahasiswa.
/// Mahasiswa yang ditambah di sini bisa langsung login pakai password default.
class AdminMahasiswaScreen extends StatefulWidget {
  const AdminMahasiswaScreen({super.key});

  @override
  State<AdminMahasiswaScreen> createState() => _AdminMahasiswaScreenState();
}

class _AdminMahasiswaScreenState extends State<AdminMahasiswaScreen> {
  final DataStore _store = DataStore.instance;

  void _showSnack(String message, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      action: action,
      persist: false,
      duration: const Duration(seconds: 4),
    ));
  }

  Future<void> _openForm([AppUser? mahasiswa]) async {
    final result = await showDialog<AppUser>(
      context: context,
      builder: (_) => MahasiswaFormDialog(mahasiswa: mahasiswa),
    );
    if (result == null || !mounted) return;
    setState(() => _store.saveMahasiswa(result));
    _showSnack(mahasiswa == null
        ? 'Mahasiswa berhasil ditambahkan.'
        : 'Data mahasiswa berhasil diperbarui.');
  }

  Future<void> _delete(AppUser mahasiswa) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus Mahasiswa',
      message: 'Yakin ingin menghapus ${mahasiswa.name}? '
          'Akun ini tidak bisa login lagi.',
      confirmLabel: 'Hapus',
    );
    if (!ok || !mounted) return;
    final removed = _store.removeMahasiswa(mahasiswa.id);
    if (removed == null) return;
    setState(() {});
    _showSnack(
      'Mahasiswa berhasil dihapus.',
      action: SnackBarAction(
        label: 'BATAL',
        onPressed: () {
          _store.restoreMahasiswa(removed.index, removed.mahasiswa);
          if (mounted) setState(() {});
        },
      ),
    );
  }

  void _showDetail(AppUser mahasiswa) {
    final jumlahTim =
        _store.teamList.where((t) => t.userId == mahasiswa.id).length;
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
                child: Icon(Icons.school_rounded,
                    color: AppColors.primary, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                mahasiswa.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text('NIM ${mahasiswa.nim}',
                  style: const TextStyle(color: AppColors.primary)),
              Text(mahasiswa.prodi,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMain)),
              Text(mahasiswa.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 8),
              Text('Tim yang dibuat: $jumlahTim',
                  style: const TextStyle(color: AppColors.muted)),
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
    final list = _store.mahasiswaList;

    return AppShell(
      title: 'Manajemen Data Mahasiswa',
      currentRoute: Routes.adminMahasiswa,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                'Daftar Mahasiswa (${list.length})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Tambah Mahasiswa'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ResponsiveList(
              cardExtent: 180,
              itemCount: list.length,
              emptyMessage: 'Belum ada data mahasiswa.',
              itemBuilder: (context, index) {
                final mahasiswa = list[index];
                return MahasiswaCard(
                  mahasiswa: mahasiswa,
                  onTap: () => _showDetail(mahasiswa),
                  onEdit: () => _openForm(mahasiswa),
                  onDelete: () => _delete(mahasiswa),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
