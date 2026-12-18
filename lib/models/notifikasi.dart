import 'json_util.dart';

/// Pengumuman yang di-broadcast admin ke semua mahasiswa (CRUD 4).
/// Contohnya info maintenance aplikasi atau kabar lomba baru.
///
/// Tabel notifikasi di Laravel cuma punya kolom `pesan` dan `tipe`, jadi
/// judul disimpan sebagai baris pertama `pesan`, isinya di baris berikutnya.
class Notifikasi {
  const Notifikasi({
    required this.id,
    required this.judul,
    required this.isi,
    required this.kategori,
    required this.tanggal,
  });

  /// Pilihan kategori di form admin (disimpan di kolom tipe).
  static const List<String> kategoriList = [
    'Informasi',
    'Maintenance',
    'Lomba',
  ];

  final int id;
  final String judul;
  final String isi;
  final String kategori;
  final DateTime tanggal;

  factory Notifikasi.fromJson(Map<String, dynamic> json) {
    final pesan = bacaTeks(json['pesan']).trim();
    final pisah = pesan.indexOf('\n');
    // Pengumuman satu baris (misalnya dibuat dari web PABW) cuma punya judul,
    // supaya teksnya tidak tampil dua kali di kartu.
    final judul = pisah < 0 ? pesan : pesan.substring(0, pisah).trim();
    final isi = pisah < 0 ? '' : pesan.substring(pisah + 1).trim();
    final tipe = bacaTeks(json['tipe']);
    return Notifikasi(
      id: bacaInt(json['id']),
      judul: judul,
      isi: isi,
      kategori: tipe.isEmpty ? 'Informasi' : tipe,
      tanggal: bacaTanggal(json['created_at']),
    );
  }

  /// Body untuk POST/PUT /api/notifikasi.
  Map<String, dynamic> toJson() => {'pesan': '$judul\n$isi', 'tipe': kategori};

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
