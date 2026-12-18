import 'json_util.dart';

/// User aplikasi (tabel users di PABW, tanpa data sensitif).
/// User dengan role mahasiswa dikelola admin di Manajemen Mahasiswa (CRUD 5).
/// User dengan role mentor nyambung ke satu data Mentor lewat [mentorId].
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.nim = '',
    this.prodi = '',
    this.mentorId,
  });

  final int id;
  final String name;
  final String email;

  /// 'admin', 'mahasiswa', atau 'mentor'.
  final String role;

  /// Cuma diisi untuk mahasiswa.
  final String nim;
  final String prodi;

  /// Cuma diisi untuk mentor: id data mentor di Manajemen Mentor.
  final int? mentorId;

  bool get isAdmin => role == 'admin';
  bool get isMahasiswa => role == 'mahasiswa';
  bool get isMentor => role == 'mentor';

  /// Dari /api/login, /api/me, dan /api/mahasiswa.
  /// Endpoint mahasiswa tidak mengirim role, jadi bawaannya 'mahasiswa'.
  factory AppUser.fromJson(Map<String, dynamic> json) {
    final role = json['role'];
    return AppUser(
      id: bacaInt(json['id']),
      name: bacaTeks(json['name']),
      email: bacaTeks(json['email']),
      role: role is String && role.isNotEmpty ? role : 'mahasiswa',
      nim: bacaTeks(json['nim']),
      prodi: bacaTeks(json['prodi']),
    );
  }

  /// Body untuk POST/PUT /api/mahasiswa. Password tidak dikirim, jadi
  /// akun baru memakai password bawaan dari server (12345678).
  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'nim': nim,
    'prodi': prodi,
  };

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? nim,
    String? prodi,
    int? mentorId,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      nim: nim ?? this.nim,
      prodi: prodi ?? this.prodi,
      mentorId: mentorId ?? this.mentorId,
    );
  }
}
