import 'json_util.dart';

/// Data tim untuk Team Matching (CRUD 2).
/// Objek ini punya List di dalamnya (kebutuhanSkill) -> struktur bersarang.
class Team {
  const Team({
    required this.id,
    required this.userId,
    required this.ownerName,
    required this.namaTeam,
    required this.bidang,
    required this.kebutuhanSkill,
    required this.deskripsi,
  });

  final int id;
  final int userId;
  final String ownerName;
  final String namaTeam;
  final String bidang;
  final List<String> kebutuhanSkill;
  final String deskripsi;

  /// Dari /api/team. Nama pemilik diambil dari relasi user.
  factory Team.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    return Team(
      id: bacaInt(json['id']),
      userId: bacaInt(json['user_id']),
      ownerName: user is Map<String, dynamic> ? bacaTeks(user['name']) : '-',
      namaTeam: bacaTeks(json['nama_team']),
      bidang: bacaTeks(json['bidang']),
      kebutuhanSkill: parseSkills(bacaTeks(json['kebutuhan_skill'])),
      deskripsi: bacaTeks(json['deskripsi']),
    );
  }

  /// Body untuk POST/PUT /api/team. Pemilik ditentukan server dari token.
  Map<String, dynamic> toJson() => {
    'nama_team': namaTeam,
    'bidang': bidang,
    'kebutuhan_skill': kebutuhanSkill.join(', '),
    'deskripsi': deskripsi,
  };

  Team copyWith({
    int? id,
    int? userId,
    String? ownerName,
    String? namaTeam,
    String? bidang,
    List<String>? kebutuhanSkill,
    String? deskripsi,
  }) {
    return Team(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      ownerName: ownerName ?? this.ownerName,
      namaTeam: namaTeam ?? this.namaTeam,
      bidang: bidang ?? this.bidang,
      kebutuhanSkill: kebutuhanSkill ?? this.kebutuhanSkill,
      deskripsi: deskripsi ?? this.deskripsi,
    );
  }

  /// "Vue.js, Tailwind CSS, Figma" -> ['Vue.js', 'Tailwind CSS', 'Figma']
  static List<String> parseSkills(String raw) {
    return raw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
