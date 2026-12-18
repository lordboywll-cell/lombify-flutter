/// Pengajuan bimbingan mahasiswa ke mentor (CRUD 6).
/// Di PABW datanya numpang di tabel notifikasi, di sini dibuat model sendiri.
class PengajuanBimbingan {
  const PengajuanBimbingan({
    required this.id,
    required this.userId,
    required this.mentorId,
    required this.topik,
    required this.catatan,
    required this.tanggal,
    this.status = statusMenunggu,
  });

  static const String statusMenunggu = 'Menunggu';
  static const String statusDiterima = 'Diterima';
  static const String statusDitolak = 'Ditolak';

  final int id;

  /// Mahasiswa yang mengajukan.
  final int userId;
  final int mentorId;
  final String topik;
  final String catatan;
  final DateTime tanggal;
  final String status;

  /// Yang sudah diterima/ditolak mentor nggak bisa diubah lagi.
  bool get bisaDiubah => status == statusMenunggu;

  PengajuanBimbingan copyWith({
    int? id,
    int? userId,
    int? mentorId,
    String? topik,
    String? catatan,
    DateTime? tanggal,
    String? status,
  }) {
    return PengajuanBimbingan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      mentorId: mentorId ?? this.mentorId,
      topik: topik ?? this.topik,
      catatan: catatan ?? this.catatan,
      tanggal: tanggal ?? this.tanggal,
      status: status ?? this.status,
    );
  }
}
