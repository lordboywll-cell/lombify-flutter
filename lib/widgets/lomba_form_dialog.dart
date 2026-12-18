import 'package:flutter/material.dart';

import '../models/lomba.dart';
import '../utils/validators.dart';

/// Dialog tambah/edit lomba (pengganti modal di admin_lomba.blade.php).
/// Hasilnya dikirim kembali dengan Navigator.pop(context, lomba).
class LombaFormDialog extends StatefulWidget {
  const LombaFormDialog({super.key, this.lomba});

  final Lomba? lomba;

  @override
  State<LombaFormDialog> createState() => _LombaFormDialogState();
}

class _LombaFormDialogState extends State<LombaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _kategoriController;
  late final TextEditingController _deskripsiController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.lomba?.namaLomba);
    _kategoriController = TextEditingController(text: widget.lomba?.kategori);
    _deskripsiController = TextEditingController(text: widget.lomba?.deskripsi);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kategoriController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Lomba(
        id: widget.lomba?.id ?? 0,
        namaLomba: _namaController.text.trim(),
        kategori: _kategoriController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.lomba == null ? 'Tambah Lomba Baru' : 'Edit Data Lomba'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('lomba-nama'),
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lomba',
                    hintText: 'Contoh: Hackathon Nasional',
                  ),
                  validator: (v) => validateRequired(v, 'Nama lomba'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('lomba-kategori'),
                  controller: _kategoriController,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    hintText: 'Contoh: Teknologi / Desain',
                  ),
                  validator: (v) => validateRequired(v, 'Kategori'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('lomba-deskripsi'),
                  controller: _deskripsiController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Deskripsi Lomba'),
                ),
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
