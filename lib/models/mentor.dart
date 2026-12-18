import 'json_util.dart';

/// Data mentor (CRUD 3). id 0 berarti belum disimpan ke server.
class Mentor {
  const Mentor({
    required this.id,
    required this.namaMentor,
    required this.spesialisasi,
    this.userId,
  });

  final int id;
  final String namaMentor;
  final String spesialisasi;

  /// Akun login mentor (kolom mentor.user_id), boleh kosong.
  final int? userId;

  factory Mentor.fromJson(Map<String, dynamic> json) => Mentor(
    id: bacaInt(json['id']),
    namaMentor: bacaTeks(json['nama_mentor']),
    spesialisasi: bacaTeks(json['spesialisasi']),
    userId: bacaIntOpsional(json['user_id']),
  );

  /// Body untuk POST/PUT /api/mentor. user_id sengaja tidak dikirim supaya
  /// sambungan akun mentor yang diatur di web PABW tidak terhapus.
  Map<String, dynamic> toJson() => {
    'nama_mentor': namaMentor,
    'spesialisasi': spesialisasi,
  };

  Mentor copyWith({int? id, String? namaMentor, String? spesialisasi}) {
    return Mentor(
      id: id ?? this.id,
      namaMentor: namaMentor ?? this.namaMentor,
      spesialisasi: spesialisasi ?? this.spesialisasi,
      userId: userId,
    );
  }
}
