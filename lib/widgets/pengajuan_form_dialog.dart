import 'package:flutter/material.dart';

import '../models/pengajuan_bimbingan.dart';
import '../services/data_store.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';

/// Dialog ajukan/edit bimbingan. Mentor dipilih dari data Manajemen Mentor.
class PengajuanFormDialog extends StatefulWidget {
  const PengajuanFormDialog({
    super.key,
    required this.userId,
    this.pengajuan,
  });

  final int userId;
  final PengajuanBimbingan? pengajuan;

  @override
  State<PengajuanFormDialog> createState() => _PengajuanFormDialogState();
}

class _PengajuanFormDialogState extends State<PengajuanFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _mentorList = DataStore.instance.mentorList;
  late final TextEditingController _topikController;
  late final TextEditingController _catatanController;
  int? _mentorId;

  @override
  void initState() {
    super.initState();
    final lama = widget.pengajuan;
    _topikController = TextEditingController(text: lama?.topik);
    _catatanController = TextEditingController(text: lama?.catatan);
    // Kalau mentor lamanya sudah dihapus admin, user harus pilih ulang.
    final mentorMasihAda =
        lama != null && _mentorList.any((m) => m.id == lama.mentorId);
    _mentorId = mentorMasihAda ? lama.mentorId : null;
  }

  @override
  void dispose() {
    _topikController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final lama = widget.pengajuan;
    final data = PengajuanBimbingan(
      id: 0,
      userId: widget.userId,
      mentorId: _mentorId!,
      topik: _topikController.text.trim(),
      catatan: _catatanController.text.trim(),
      tanggal: DateTime.now(),
    );
    Navigator.pop(
      context,
      lama == null
          ? data
          : lama.copyWith(
              mentorId: data.mentorId,
              topik: data.topik,
              catatan: data.catatan,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adaMentor = _mentorList.isNotEmpty;

    return AlertDialog(
      title: Text(widget.pengajuan == null
          ? 'Ajukan Bimbingan'
          : 'Edit Pengajuan Bimbingan'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!adaMentor)
                  const Text(
                    'Belum ada mentor yang bisa dipilih. Hubungi admin dulu ya.',
                    style: TextStyle(color: AppColors.danger),
                  )
                else
                  DropdownButtonFormField<int>(
                    key: const Key('pengajuan-mentor'),
                    initialValue: _mentorId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Pilih Mentor'),
                    items: [
                      for (final m in _mentorList)
                        DropdownMenuItem(
                          value: m.id,
                          child: Text(
                            '${m.namaMentor} (${m.spesialisasi})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _mentorId = v),
                    validator: (v) => v == null ? 'Mentor wajib dipilih.' : null,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('pengajuan-topik'),
                  controller: _topikController,
                  decoration: const InputDecoration(
                    labelText: 'Topik Bimbingan',
                    hintText: 'Contoh: Review proposal lomba',
                  ),
                  validator: (v) => validateRequired(v, 'Topik'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('pengajuan-catatan'),
                  controller: _catatanController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Catatan untuk Mentor',
                  ),
                  // Kolom catatan di Laravel wajib diisi (required).
                  validator: (v) => validateRequired(v, 'Catatan'),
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
        ElevatedButton(
          onPressed: adaMentor ? _save : null,
          child: const Text('Kirim'),
        ),
      ],
    );
  }
}
