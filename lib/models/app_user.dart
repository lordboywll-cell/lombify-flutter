/// User aplikasi (sama seperti tabel users di PABW, tanpa data sensitif).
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
