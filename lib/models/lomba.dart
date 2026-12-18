import 'json_util.dart';

/// Data lomba (CRUD 1). id 0 berarti belum disimpan ke server.
class Lomba {
  const Lomba({
    required this.id,
    required this.namaLomba,
    required this.kategori,
    required this.deskripsi,
    this.kategoriId = 0,
  });

  final int id;
  final String namaLomba;

  /// Nama kategori (untuk ditampilkan), diambil dari relasi kategori.
  final String kategori;

  /// Kolom kategori_id di tabel lomba Laravel.
  final int kategoriId;
  final String deskripsi;

  factory Lomba.fromJson(Map<String, dynamic> json) {
    final kategori = json['kategori'];
    return Lomba(
      id: bacaInt(json['id']),
      namaLomba: bacaTeks(json['nama_lomba']),
      kategoriId: bacaInt(json['kategori_id']),
      kategori: kategori is Map<String, dynamic>
          ? bacaTeks(kategori['nama'])
          : 'Tanpa Kategori',
      deskripsi: bacaTeks(json['deskripsi']),
    );
  }

  /// Body untuk POST/PUT /api/lomba.
  Map<String, dynamic> toJson() => {
    'nama_lomba': namaLomba,
    'kategori_id': kategoriId,
    'deskripsi': deskripsi,
  };

  Lomba copyWith({
    int? id,
    String? namaLomba,
    String? kategori,
    int? kategoriId,
    String? deskripsi,
  }) {
    return Lomba(
      id: id ?? this.id,
      namaLomba: namaLomba ?? this.namaLomba,
      kategori: kategori ?? this.kategori,
      kategoriId: kategoriId ?? this.kategoriId,
      deskripsi: deskripsi ?? this.deskripsi,
    );
  }
}
