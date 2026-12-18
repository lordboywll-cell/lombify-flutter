/// Data lomba (CRUD 1). id 0 berarti belum disimpan ke DataStore.
class Lomba {
  const Lomba({
    required this.id,
    required this.namaLomba,
    required this.kategori,
    required this.deskripsi,
  });

  final int id;
  final String namaLomba;
  final String kategori;
  final String deskripsi;

  Lomba copyWith({
    int? id,
    String? namaLomba,
    String? kategori,
    String? deskripsi,
  }) {
    return Lomba(
      id: id ?? this.id,
      namaLomba: namaLomba ?? this.namaLomba,
      kategori: kategori ?? this.kategori,
      deskripsi: deskripsi ?? this.deskripsi,
    );
  }
}
