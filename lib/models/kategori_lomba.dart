import 'json_util.dart';

/// Kategori lomba dari /api/kategori-lomba (Desain, Teknologi, Bisnis, ...).
/// Dipakai dropdown kategori di form lomba dan bidang di form tim.
class KategoriLomba {
  const KategoriLomba({required this.id, required this.nama});

  final int id;
  final String nama;

  factory KategoriLomba.fromJson(Map<String, dynamic> json) =>
      KategoriLomba(id: bacaInt(json['id']), nama: bacaTeks(json['nama']));
}
