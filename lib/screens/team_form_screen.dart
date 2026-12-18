import 'package:flutter/material.dart';

import '../models/team.dart';
import '../services/data_store.dart';
import '../utils/routes.dart';
import '../utils/validators.dart';
import '../widgets/gradient_background.dart';

/// Form buat/edit tim. Tim yang diedit diterima lewat `arguments`,
/// hasilnya dikirim kembali dengan Navigator.pop(context, team).
class TeamFormScreen extends StatefulWidget {
  const TeamFormScreen({super.key});

  @override
  State<TeamFormScreen> createState() => _TeamFormScreenState();
}

class _TeamFormScreenState extends State<TeamFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _skillController = TextEditingController();
  final _deskripsiController = TextEditingController();
  Team? _existing;
  bool _initialized = false;

  /// Laravel cuma menerima bidang yang sama dengan nama kategori lomba.
  late final List<String> _bidangList;
  String? _bidang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _existing = ModalRoute.of(context)?.settings.arguments as Team?;
    final team = _existing;
    _bidangList = [
      for (final k in DataStore.instance.kategoriList) k.nama,
      // Tim lama yang bidangnya di luar daftar tetap bisa diedit.
      if (team != null &&
          team.bidang.isNotEmpty &&
          !DataStore.instance.kategoriList.any((k) => k.nama == team.bidang))
        team.bidang,
    ];
    if (team != null) {
      _namaController.text = team.namaTeam;
      _bidang = team.bidang.isEmpty ? null : team.bidang;
      _skillController.text = team.kebutuhanSkill.join(', ');
      _deskripsiController.text = team.deskripsi;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _skillController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  String? _validateSkill(String? value) {
    final required = validateRequired(value, 'Kebutuhan skill');
    if (required != null) return required;
    return Team.parseSkills(value!).isEmpty
        ? 'Kebutuhan skill wajib diisi.'
        : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final user = DataStore.instance.currentUser;
    if (user == null) {
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
      return;
    }
    final team = Team(
      id: _existing?.id ?? 0,
      userId: user.id,
      ownerName: user.name,
      namaTeam: _namaController.text.trim(),
      bidang: _bidang!,
      kebutuhanSkill: Team.parseSkills(_skillController.text),
      deskripsi: _deskripsiController.text.trim(),
    );
    Navigator.pop(context, team);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _existing != null;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withValues(alpha: 0.8),
          title: Text(isEdit ? 'Edit Tim' : 'Buat Tim'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const Key('team-name'),
                          controller: _namaController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Tim',
                          ),
                          validator: (v) => validateRequired(v, 'Nama tim'),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          key: const Key('team-bidang'),
                          initialValue: _bidang,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Bidang Kompetisi / Proyek',
                          ),
                          items: [
                            for (final b in _bidangList)
                              DropdownMenuItem(
                                value: b,
                                child: Text(b, overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (v) => setState(() => _bidang = v),
                          validator: (v) => validateRequired(v, 'Bidang'),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('team-skill'),
                          controller: _skillController,
                          decoration: const InputDecoration(
                            labelText: 'Kebutuhan Skill',
                            helperText:
                                'Pisahkan dengan koma, contoh: Flutter, Figma',
                          ),
                          validator: _validateSkill,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('team-deskripsi'),
                          controller: _deskripsiController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi Tim',
                          ),
                          validator: (v) =>
                              validateRequired(v, 'Deskripsi tim'),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          key: const Key('team-save'),
                          onPressed: _save,
                          child: Text(
                            isEdit ? 'Simpan Perubahan' : 'Simpan Tim',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
