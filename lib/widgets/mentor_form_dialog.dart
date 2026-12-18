import 'package:flutter/material.dart';

import '../models/mentor.dart';
import '../utils/validators.dart';

/// Dialog tambah/edit mentor. Hasil dikirim lewat Navigator.pop(context, mentor).
class MentorFormDialog extends StatefulWidget {
  const MentorFormDialog({super.key, this.mentor});

  final Mentor? mentor;

  @override
  State<MentorFormDialog> createState() => _MentorFormDialogState();
}

class _MentorFormDialogState extends State<MentorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _spesialisasiController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.mentor?.namaMentor);
    _spesialisasiController =
        TextEditingController(text: widget.mentor?.spesialisasi);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _spesialisasiController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Mentor(
        id: widget.mentor?.id ?? 0,
        namaMentor: _namaController.text.trim(),
        spesialisasi: _spesialisasiController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.mentor == null ? 'Tambah Mentor Baru' : 'Edit Data Mentor'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('mentor-nama'),
                  controller: _namaController,
                  decoration: const InputDecoration(labelText: 'Nama Mentor'),
                  validator: (v) => validateRequired(v, 'Nama mentor'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('mentor-spesialisasi'),
                  controller: _spesialisasiController,
                  decoration: const InputDecoration(
                    labelText: 'Spesialisasi',
                    hintText: 'Contoh: UI/UX Designer',
                  ),
                  validator: (v) => validateRequired(v, 'Spesialisasi'),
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
