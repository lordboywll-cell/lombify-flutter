/// Pengumuman yang di-broadcast admin ke semua mahasiswa (CRUD 4).
/// Contohnya info maintenance aplikasi atau kabar lomba baru.
class Notifikasi {
  const Notifikasi({
    required this.id,
    required this.judul,
    required this.isi,
    required this.kategori,
    required this.tanggal,
  });

  /// Pilihan kategori di form admin.
  static const List<String> kategoriList = ['Informasi', 'Maintenance', 'Lomba'];

  final int id;
  final String judul;
  final String isi;
  final String kategori;
  final DateTime tanggal;

  Notifikasi copyWith({
    int? id,
    String? judul,
    String? isi,
    String? kategori,
    DateTime? tanggal,
  }) {
    return Notifikasi(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
    );
  }
}
