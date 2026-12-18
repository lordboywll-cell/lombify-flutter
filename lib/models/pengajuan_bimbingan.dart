import 'json_util.dart';

/// Pengajuan bimbingan mahasiswa ke mentor (CRUD 6), tabel bimbingan Laravel.
class PengajuanBimbingan {
  const PengajuanBimbingan({
    required this.id,
    required this.userId,
    required this.mentorId,
    required this.topik,
    required this.catatan,
    required this.tanggal,
    this.status = statusMenunggu,
    this.namaMentor,
    this.namaMahasiswa,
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

  /// Dari relasi mentor dan user yang ikut dikirim /api/bimbingan.
  final String? namaMentor;
  final String? namaMahasiswa;

  /// Yang sudah diterima/ditolak mentor nggak bisa diubah lagi.
  bool get bisaDiubah => status == statusMenunggu;

  /// Status di Laravel: menunggu | disetujui | ditolak.
  static String statusDariServer(String status) {
    switch (status) {
      case 'disetujui':
        return statusDiterima;
      case 'ditolak':
        return statusDitolak;
      default:
        return statusMenunggu;
    }
  }

  static String statusKeServer(String status) =>
      status == statusDiterima ? 'disetujui' : 'ditolak';

  factory PengajuanBimbingan.fromJson(Map<String, dynamic> json) {
    final mentor = json['mentor'];
    final user = json['user'];
    return PengajuanBimbingan(
      id: bacaInt(json['id']),
      userId: bacaInt(json['user_id']),
      mentorId: bacaInt(json['mentor_id']),
      topik: bacaTeks(json['topik']),
      catatan: bacaTeks(json['catatan']),
      tanggal: bacaTanggal(json['created_at']),
      status: statusDariServer(bacaTeks(json['status'])),
      namaMentor: mentor is Map<String, dynamic>
          ? bacaTeks(mentor['nama_mentor'])
          : null,
      namaMahasiswa: user is Map<String, dynamic>
          ? bacaTeks(user['name'])
          : null,
    );
  }

  /// Body untuk POST/PUT /api/bimbingan oleh mahasiswa.
  Map<String, dynamic> toJson() => {
    'mentor_id': mentorId,
    'topik': topik,
    'catatan': catatan,
  };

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
      namaMentor: namaMentor,
      namaMahasiswa: namaMahasiswa,
    );
  }
}
