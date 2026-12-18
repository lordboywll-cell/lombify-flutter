import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/data_store.dart';
import '../utils/validators.dart';

/// Dialog tambah/edit data mahasiswa (akun user role mahasiswa).
class MahasiswaFormDialog extends StatefulWidget {
  const MahasiswaFormDialog({super.key, this.mahasiswa});

  final AppUser? mahasiswa;

  @override
  State<MahasiswaFormDialog> createState() => _MahasiswaFormDialogState();
}

class _MahasiswaFormDialogState extends State<MahasiswaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _nimController;
  late final TextEditingController _emailController;
  late final TextEditingController _prodiController;

  @override
  void initState() {
    super.initState();
    final m = widget.mahasiswa;
    _namaController = TextEditingController(text: m?.name);
    _nimController = TextEditingController(text: m?.nim);
    _emailController = TextEditingController(text: m?.email);
    _prodiController = TextEditingController(text: m?.prodi);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _prodiController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final error = validateEmail(value);
    if (error != null) return error;
    final dipakai = DataStore.instance
        .emailDipakai(value!, exceptId: widget.mahasiswa?.id ?? 0);
    return dipakai ? 'Email sudah dipakai akun lain.' : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      AppUser(
        id: widget.mahasiswa?.id ?? 0,
        name: _namaController.text.trim(),
        email: _emailController.text.trim(),
        role: 'mahasiswa',
        nim: _nimController.text.trim(),
        prodi: _prodiController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baru = widget.mahasiswa == null;
    return AlertDialog(
      title: Text(baru ? 'Tambah Mahasiswa' : 'Edit Data Mahasiswa'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('mahasiswa-nama'),
                  controller: _namaController,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                  validator: (v) => validateRequired(v, 'Nama'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('mahasiswa-nim'),
                  controller: _nimController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'NIM'),
                  validator: validateNim,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('mahasiswa-email'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'nama@email.com',
                  ),
                  validator: _validateEmail,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('mahasiswa-prodi'),
                  controller: _prodiController,
                  decoration: const InputDecoration(
                    labelText: 'Program Studi',
                    hintText: 'Contoh: Sistem Informasi',
                  ),
                  validator: (v) => validateRequired(v, 'Program studi'),
                ),
                if (baru) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Password awal akun ini ${DataStore.defaultPassword}.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
