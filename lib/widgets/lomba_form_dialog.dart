import 'package:flutter/material.dart';

import '../models/kategori_lomba.dart';
import '../models/lomba.dart';
import '../services/data_store.dart';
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
  late final TextEditingController _deskripsiController;

  /// Pilihan kategori dari /api/kategori-lomba (dimuat halaman lomba).
  final List<KategoriLomba> _kategoriList = DataStore.instance.kategoriList;
  int? _kategoriId;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.lomba?.namaLomba);
    _deskripsiController = TextEditingController(text: widget.lomba?.deskripsi);
    final lama = widget.lomba?.kategoriId;
    _kategoriId = _kategoriList.any((k) => k.id == lama) ? lama : null;
  }

  @override
  void dispose() {
    _namaController.dispose();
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
        kategoriId: _kategoriId!,
        kategori: _kategoriList.firstWhere((k) => k.id == _kategoriId).nama,
        deskripsi: _deskripsiController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.lomba == null ? 'Tambah Lomba Baru' : 'Edit Data Lomba',
      ),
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
                DropdownButtonFormField<int>(
                  key: const Key('lomba-kategori'),
                  initialValue: _kategoriId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final k in _kategoriList)
                      DropdownMenuItem(
                        value: k.id,
                        child: Text(k.nama, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => _kategoriId = v),
                  validator: (v) => v == null ? 'Kategori wajib diisi.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('lomba-deskripsi'),
                  controller: _deskripsiController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Lomba',
                  ),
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
