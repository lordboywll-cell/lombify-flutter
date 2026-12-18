import 'package:flutter/material.dart';

import '../models/notifikasi.dart';
import '../utils/validators.dart';

/// Dialog tambah/edit pengumuman. Hasil dikirim lewat Navigator.pop.
class NotifikasiFormDialog extends StatefulWidget {
  const NotifikasiFormDialog({super.key, this.notifikasi});

  final Notifikasi? notifikasi;

  @override
  State<NotifikasiFormDialog> createState() => _NotifikasiFormDialogState();
}

class _NotifikasiFormDialogState extends State<NotifikasiFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _isiController;
  late String _kategori;

  @override
  void initState() {
    super.initState();
    final lama = widget.notifikasi;
    _judulController = TextEditingController(text: lama?.judul);
    _isiController = TextEditingController(text: lama?.isi);
    _kategori = Notifikasi.kategoriList.contains(lama?.kategori)
        ? lama!.kategori
        : Notifikasi.kategoriList.first;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final lama = widget.notifikasi;
    Navigator.pop(
      context,
      Notifikasi(
        id: lama?.id ?? 0,
        judul: _judulController.text.trim(),
        isi: _isiController.text.trim(),
        kategori: _kategori,
        // Waktu broadcast tetap yang lama kalau cuma diedit.
        tanggal: lama?.tanggal ?? DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.notifikasi == null
          ? 'Buat Pengumuman'
          : 'Edit Pengumuman'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('notifikasi-judul'),
                  controller: _judulController,
                  decoration: const InputDecoration(labelText: 'Judul'),
                  validator: (v) => validateRequired(v, 'Judul'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const Key('notifikasi-kategori'),
                  initialValue: _kategori,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final k in Notifikasi.kategoriList)
                      DropdownMenuItem(value: k, child: Text(k)),
                  ],
                  onChanged: (v) => setState(() => _kategori = v ?? _kategori),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('notifikasi-isi'),
                  controller: _isiController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Isi Pengumuman',
                    hintText: 'Contoh: Aplikasi maintenance Sabtu malam',
                  ),
                  validator: (v) => validateRequired(v, 'Isi pengumuman'),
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
