/// Data mentor (CRUD 3). id 0 berarti belum disimpan ke DataStore.
class Mentor {
  const Mentor({
    required this.id,
    required this.namaMentor,
    required this.spesialisasi,
  });

  final int id;
  final String namaMentor;
  final String spesialisasi;

  Mentor copyWith({int? id, String? namaMentor, String? spesialisasi}) {
    return Mentor(
      id: id ?? this.id,
      namaMentor: namaMentor ?? this.namaMentor,
      spesialisasi: spesialisasi ?? this.spesialisasi,
    );
  }
}
