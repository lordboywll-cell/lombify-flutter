/// Data mahasiswa calon rekan tim dari REST API (dummyjson.com/users).
class Rekan {
  const Rekan({
    required this.id,
    required this.namaDepan,
    required this.namaBelakang,
    required this.email,
    required this.foto,
    required this.kampus,
    required this.keahlian,
    required this.kota,
  });

  final int id;
  final String namaDepan;
  final String namaBelakang;
  final String email;

  /// URL foto profil, ditampilkan pakai Image.network.
  final String foto;
  final String kampus;

  /// Diambil dari company.title di API.
  final String keahlian;
  final String kota;

  String get namaLengkap => '$namaDepan $namaBelakang'.trim();

  /// Mengubah satu objek JSON dari API jadi objek Rekan.
  factory Rekan.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final namaDepan = json['firstName'];
    if (id is! int || namaDepan is! String) {
      throw const FormatException('Data rekan dari API tidak lengkap.');
    }
    final company = json['company'];
    final address = json['address'];
    return Rekan(
      id: id,
      namaDepan: namaDepan,
      namaBelakang: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '-',
      foto: json['image'] as String? ?? '',
      kampus: json['university'] as String? ?? '-',
      keahlian: company is Map<String, dynamic>
          ? company['title'] as String? ?? '-'
          : '-',
      kota: address is Map<String, dynamic>
          ? address['city'] as String? ?? '-'
          : '-',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': namaDepan,
        'lastName': namaBelakang,
        'email': email,
        'image': foto,
        'university': kampus,
        'company': {'title': keahlian},
        'address': {'city': kota},
      };
}
