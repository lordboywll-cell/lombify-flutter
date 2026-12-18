import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Server Laravel tiruan untuk test, dipasang lewat MockClient.
/// Bentuk JSON dan aturan aksesnya meniru controller API di project PABW
/// (routes/api.php + Api\*Controller): token Bearer Sanctum, 401, 403, 422.
class FakeLaravel {
  FakeLaravel() {
    _seed();
  }

  static const String password = '12345678';

  final List<Map<String, dynamic>> users = [];
  final List<Map<String, dynamic>> kategori = [];
  final List<Map<String, dynamic>> lomba = [];
  final List<Map<String, dynamic>> mentor = [];
  final List<Map<String, dynamic>> team = [];
  final List<Map<String, dynamic>> notifikasi = [];
  final List<Map<String, dynamic>> bimbingan = [];

  /// token -> id user (seperti tabel personal_access_tokens).
  final Map<String, int> tokens = {};

  /// Semua request yang masuk, untuk dicek di test.
  final List<http.Request> requests = [];

  /// true = server mati (request gagal seperti jaringan putus).
  bool mati = false;

  final Map<String, int> _nextId = {};
  int _jam = 0;
  int _nextToken = 1;

  MockClient get client => MockClient(handle);

  // ---------------------------------------------------------------- data awal

  /// Waktu dibuat. Data awal dibuat makin lama ke belakang supaya urutan
  /// latest() sama dengan urutan data awal; data baru selalu paling atas.
  String _waktuBaru() {
    _jam++;
    return DateTime.utc(2026, 12, 20, 12).add(Duration(minutes: _jam)).toIso8601String();
  }

  String _waktuAwal(int urutan, [DateTime? tanggal]) =>
      (tanggal ?? DateTime.utc(2026, 12, 1, 12).subtract(Duration(minutes: urutan)))
          .toIso8601String();

  int _id(String tabel) {
    final next = _nextId[tabel] ?? 1;
    _nextId[tabel] = next + 1;
    return next;
  }

  void _seed() {
    tambahUser(name: 'Administrator', email: 'admin@lombify.com', role: 'admin');
    tambahUser(
        name: 'Budi Mahasiswa',
        email: 'mahasiswa@lombify.com',
        nim: '1202230001',
        prodi: 'Sistem Informasi');
    tambahUser(
        name: 'Siti Mahasiswa',
        email: 'siti@lombify.com',
        nim: '1202230002',
        prodi: 'Teknik Informatika');
    tambahUser(name: 'Rizky Pratama, M.T', email: 'mentor@lombify.com', role: 'mentor');

    for (final nama in ['Desain', 'Teknologi', 'Bisnis']) {
      kategori.add({'id': _id('kategori'), 'nama': nama, 'deskripsi': null});
    }

    var urutan = 0;
    void seedLomba(String nama, int kategoriId, String deskripsi) {
      lomba.add({
        'id': _id('lomba'),
        'nama_lomba': nama,
        'kategori_id': kategoriId,
        'deskripsi': deskripsi,
        'sumber': null,
        'created_at': _waktuAwal(++urutan),
      });
    }

    seedLomba('Lomba Desain UI/UX Nasional', 1,
        'Kompetisi desain produk digital dan pengalaman pengguna tingkat nasional.');
    seedLomba('Hackathon Web & AI 2026', 2,
        'Ajang inovasi pembuatan aplikasi berbasis AI dan web modern.');
    seedLomba('Cyber Security CTF', 2,
        'Kompetisi capture the flag untuk menguji kemampuan keamanan siber.');
    seedLomba('Business Plan Competition', 3,
        'Lomba rencana bisnis untuk startup mahasiswa tingkat nasional.');

    urutan = 0;
    void seedMentor(String nama, String spesialisasi, [int? userId]) {
      mentor.add({
        'id': _id('mentor'),
        'user_id': userId,
        'nama_mentor': nama,
        'spesialisasi': spesialisasi,
        'created_at': _waktuAwal(++urutan),
      });
    }

    seedMentor('Budi Santoso, M.Kom', 'Web Developer & Cloud');
    seedMentor('Siti Aminah, S.Ds', 'UI/UX Designer');
    // Akun demo mentor (user id 4) nyambung ke mentor id 3.
    seedMentor('Rizky Pratama, M.T', 'Data Science & AI', 4);

    urutan = 0;
    void seedTeam(int userId, String nama, String bidang, String skill, String deskripsi) {
      team.add({
        'id': _id('team'),
        'user_id': userId,
        'nama_team': nama,
        'bidang': bidang,
        'kebutuhan_skill': skill,
        'deskripsi': deskripsi,
        'created_at': _waktuAwal(++urutan),
      });
    }

    seedTeam(2, 'Garuda Tech Dev', 'Web Development', 'Vue.js, Tailwind CSS, Figma',
        'Mencari rekan frontend engineer & UI designer untuk proyek hackathon pembuatan web AI.');
    seedTeam(2, 'Pixel Prodigy', 'UI/UX Design', 'Figma, User Research, Prototyping',
        'Tim fokus pada riset UX dan prototyping mobile apps kesehatan mental.');
    seedTeam(3, 'Byte Breakers', 'Cyber Security', 'Linux, Networking, Python',
        'Mencari anggota untuk ikut Cyber Security CTF.');

    notifikasi.add({
      'id': _id('notifikasi'),
      'pesan': 'Maintenance Server\nLOMBIFY tidak bisa diakses Sabtu pukul '
          '22.00 - 24.00 WIB karena ada perbaikan server.',
      'tipe': 'Maintenance',
      'created_at': _waktuAwal(1, DateTime.utc(2026, 12, 15, 12)),
    });
    notifikasi.add({
      'id': _id('notifikasi'),
      'pesan': 'Pendaftaran Hackathon Dibuka\nPendaftaran Hackathon Web & AI 2026 '
          'sudah dibuka. Segera bentuk tim lewat menu Team Matching.',
      'tipe': 'Lomba',
      'created_at': _waktuAwal(2, DateTime.utc(2026, 12, 10, 12)),
    });

    tambahBimbingan(
      userId: 2,
      mentorId: 2,
      topik: 'Review desain UI lomba UI/UX',
      catatan: 'Minta masukan soal alur onboarding aplikasi.',
      status: 'disetujui',
      tanggal: DateTime.utc(2026, 12, 12, 12),
    );
    tambahBimbingan(
      userId: 2,
      mentorId: 3,
      topik: 'Persiapan Hackathon AI',
      catatan: 'Mau diskusi pilihan model dan dataset.',
      tanggal: DateTime.utc(2026, 12, 16, 12),
    );
  }

  // ------------------------------------------- pembantu untuk menyiapkan test

  Map<String, dynamic> tambahUser({
    required String name,
    required String email,
    String role = 'mahasiswa',
    String? nim,
    String? prodi,
  }) {
    final row = {
      'id': _id('users'),
      'name': name,
      'email': email,
      'role': role,
      'nim': nim,
      'prodi': prodi,
      'created_at': _waktuAwal(users.length + 1),
    };
    users.add(row);
    return row;
  }

  Map<String, dynamic> tambahLomba(String nama, {int kategoriId = 1, String deskripsi = ''}) {
    final row = {
      'id': _id('lomba'),
      'nama_lomba': nama,
      'kategori_id': kategoriId,
      'deskripsi': deskripsi,
      'sumber': null,
      'created_at': _waktuBaru(),
    };
    lomba.add(row);
    return row;
  }

  Map<String, dynamic> tambahMentor(String nama, String spesialisasi) {
    final row = {
      'id': _id('mentor'),
      'user_id': null,
      'nama_mentor': nama,
      'spesialisasi': spesialisasi,
      'created_at': _waktuBaru(),
    };
    mentor.add(row);
    return row;
  }

  Map<String, dynamic> tambahTeam({
    required int userId,
    required String nama,
    String bidang = 'Teknologi',
    String skill = 'Flutter',
    String deskripsi = 'Deskripsi tim.',
  }) {
    final row = {
      'id': _id('team'),
      'user_id': userId,
      'nama_team': nama,
      'bidang': bidang,
      'kebutuhan_skill': skill,
      'deskripsi': deskripsi,
      'created_at': _waktuBaru(),
    };
    team.add(row);
    return row;
  }

  Map<String, dynamic> tambahNotifikasi(String judul, String isi, {String tipe = 'Informasi'}) {
    final row = {
      'id': _id('notifikasi'),
      'pesan': '$judul\n$isi',
      'tipe': tipe,
      'created_at': _waktuBaru(),
    };
    notifikasi.add(row);
    return row;
  }

  Map<String, dynamic> tambahBimbingan({
    required int userId,
    required int mentorId,
    required String topik,
    String catatan = 'Catatan.',
    String status = 'menunggu',
    DateTime? tanggal,
  }) {
    final row = {
      'id': _id('bimbingan'),
      'user_id': userId,
      'mentor_id': mentorId,
      'topik': topik,
      'catatan': catatan,
      'status': status,
      'tanggapan': null,
      'created_at': tanggal?.toIso8601String() ?? _waktuBaru(),
    };
    bimbingan.add(row);
    return row;
  }

  Map<String, dynamic>? userByEmail(String email) =>
      _cari(users, (u) => u['email'] == email);

  /// Isi body JSON request terakhir dengan method + path tertentu.
  Map<String, dynamic>? bodyTerakhir(String method, String path) {
    for (final r in requests.reversed) {
      if (r.method == method && r.url.path.endsWith('/api$path')) {
        return jsonDecode(r.body) as Map<String, dynamic>;
      }
    }
    return null;
  }

  // ------------------------------------------------------------------ server

  Future<http.Response> handle(http.Request request) async {
    requests.add(request);
    if (mati) throw http.ClientException('Connection refused', request.url);

    final path = request.url.path;
    final i = path.indexOf('/api/');
    if (i < 0) return _json(404, {'message': 'Not Found'});
    final segmen = path.substring(i + 5).split('/');
    final resource = segmen.first;
    final id = segmen.length > 1 ? int.tryParse(segmen[1]) : null;
    final method = request.method;
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final user = _userDariToken(request);

    if (resource == 'login' && method == 'POST') return _login(body);
    if (resource == 'me' || resource == 'logout') {
      if (user == null) return _unauthenticated();
      if (resource == 'me') return _ok(_userJson(user));
      tokens.remove(_token(request));
      return _json(200, {'success': true, 'message': 'Logout API berhasil.'});
    }

    // Endpoint baca yang publik di routes/api.php.
    const publik = {'lomba', 'kategori-lomba', 'team', 'mentor', 'notifikasi'};
    final baca = method == 'GET';
    if (!(baca && publik.contains(resource)) && user == null) {
      return _unauthenticated();
    }

    switch (resource) {
      case 'kategori-lomba':
        return _ok(kategori);
      case 'lomba':
        return _crud(method, id, lomba, body, _lombaJson, _validLomba,
            'Lomba tidak ditemukan');
      case 'mentor':
        return _crud(method, id, mentor, body, (r) => r, _validMentor,
            'Mentor tidak ditemukan');
      case 'notifikasi':
        return _crud(method, id, notifikasi, body, (r) => r, _validNotifikasi,
            'Notifikasi tidak ditemukan');
      case 'mahasiswa':
        return _mahasiswa(method, id, body, user!);
      case 'team':
        return _team(method, id, body, user);
      case 'bimbingan':
        return _bimbingan(method, id, body, user!);
    }
    return _json(404, {'message': 'Not Found'});
  }

  // ------------------------------------------------------------ per endpoint

  http.Response _login(Map<String, dynamic> body) {
    final email = body['email'];
    if (email is! String || email.isEmpty || body['password'] is! String) {
      return _json(422, {
        'message': 'The email field is required.',
        'errors': {'email': ['The email field is required.']},
      });
    }
    final user = userByEmail(email);
    if (user == null || body['password'] != password) {
      return _json(401, {'success': false, 'message': 'Email atau password salah!'});
    }
    final token = '${_nextToken++}|tokenrahasia';
    tokens[token] = user['id'] as int;
    return _json(200, {
      'success': true,
      'message': 'Login berhasil.',
      'data': {'user': _userJson(user), 'token': token, 'token_type': 'Bearer'},
    });
  }

  http.Response _crud(
    String method,
    int? id,
    List<Map<String, dynamic>> tabel,
    Map<String, dynamic> body,
    Map<String, dynamic> Function(Map<String, dynamic>) keJson,
    String? Function(Map<String, dynamic>) validasi,
    String tidakAda,
  ) {
    if (method == 'GET') {
      if (id == null) return _ok(_terbaru(tabel).map(keJson).toList());
      final row = _cari(tabel, (r) => r['id'] == id);
      return row == null ? _tidakAda(tidakAda) : _ok(keJson(row));
    }
    if (method == 'POST') {
      final error = validasi(body);
      if (error != null) return _invalid(error);
      // id mengikuti id terbesar di tabel, seperti auto increment.
      final row = {...body, 'id': _maxId(tabel) + 1, 'created_at': _waktuBaru()};
      tabel.add(row);
      return _json(201, {'success': true, 'message': 'Berhasil', 'data': row});
    }
    final row = id == null ? null : _cari(tabel, (r) => r['id'] == id);
    if (row == null) return _tidakAda(tidakAda);
    if (method == 'PUT' || method == 'PATCH') {
      final error = validasi({...row, ...body});
      if (error != null) return _invalid(error);
      row.addAll(body);
      return _ok(row);
    }
    if (method == 'DELETE') {
      tabel.remove(row);
      return _json(200, {'success': true, 'message': 'Berhasil dihapus'});
    }
    return _json(405, {'message': 'Method Not Allowed'});
  }

  http.Response _mahasiswa(
      String method, int? id, Map<String, dynamic> body, Map<String, dynamic> user) {
    final daftar = users.where((u) => u['role'] == 'mahasiswa').toList();
    if (method == 'GET') {
      if (id == null) return _ok(_terbaru(daftar).map(_mahasiswaJson).toList());
      final row = _cari(daftar, (u) => u['id'] == id);
      return row == null ? _tidakAda('Mahasiswa tidak ditemukan') : _ok(_mahasiswaJson(row));
    }
    if (user['role'] != 'admin') {
      return _json(403, {
        'success': false,
        'message': 'Hanya admin yang boleh mengubah data mahasiswa',
      });
    }
    final row = id == null ? null : _cari(daftar, (u) => u['id'] == id);
    if (method == 'POST') {
      final error = _validMahasiswa(body, null);
      if (error != null) return _invalid(error);
      final baru = {
        'id': _maxId(users) + 1,
        'name': body['name'],
        'email': body['email'],
        'role': 'mahasiswa',
        'nim': body['nim'],
        'prodi': body['prodi'],
        'created_at': _waktuBaru(),
      };
      users.add(baru);
      return _json(201, {'success': true, 'data': _mahasiswaJson(baru)});
    }
    if (row == null) return _tidakAda('Mahasiswa tidak ditemukan');
    if (method == 'PUT') {
      final error = _validMahasiswa({...row, ...body}, row['id'] as int);
      if (error != null) return _invalid(error);
      for (final k in ['name', 'email', 'nim', 'prodi']) {
        if (body.containsKey(k)) row[k] = body[k];
      }
      return _ok(_mahasiswaJson(row));
    }
    // Hapus user ikut menghapus tim dan bimbingannya (cascadeOnDelete).
    users.remove(row);
    team.removeWhere((t) => t['user_id'] == row['id']);
    bimbingan.removeWhere((b) => b['user_id'] == row['id']);
    return _json(200, {'success': true, 'message': 'Mahasiswa berhasil dihapus'});
  }

  http.Response _team(
      String method, int? id, Map<String, dynamic> body, Map<String, dynamic>? user) {
    if (method == 'GET') {
      if (id == null) return _ok(_terbaru(team).map(_teamJson).toList());
      final row = _cari(team, (t) => t['id'] == id);
      return row == null ? _tidakAda('Tim tidak ditemukan') : _ok(_teamJson(row));
    }
    if (method == 'POST') {
      final error = _validTeam(body);
      if (error != null) return _invalid(error);
      final row = {
        ...body,
        'id': _maxId(team) + 1,
        'user_id': user!['id'],
        'created_at': _waktuBaru(),
      };
      team.add(row);
      return _json(201, {'success': true, 'message': 'Tim berhasil dibuat', 'data': row});
    }
    final row = id == null ? null : _cari(team, (t) => t['id'] == id);
    if (row == null) return _tidakAda('Tim tidak ditemukan');
    if (row['user_id'] != user!['id'] && user['role'] != 'admin') {
      return _json(403, {'success': false, 'message': 'Anda bukan pemilik tim ini'});
    }
    if (method == 'PUT') {
      final error = _validTeam({...row, ...body});
      if (error != null) return _invalid(error);
      row.addAll(body);
      return _ok(row);
    }
    team.remove(row);
    return _json(200, {'success': true, 'message': 'Tim berhasil dihapus'});
  }

  http.Response _bimbingan(
      String method, int? id, Map<String, dynamic> body, Map<String, dynamic> user) {
    final pemroses = user['role'] == 'admin' || user['role'] == 'mentor';
    if (method == 'GET' && id == null) {
      final daftar = pemroses
          ? bimbingan
          : bimbingan.where((b) => b['user_id'] == user['id']).toList();
      return _ok(_terbaru(daftar).map(_bimbinganJson).toList());
    }
    if (method == 'POST') {
      final error = _validBimbingan(body);
      if (error != null) return _invalid(error);
      final row = tambahBimbingan(
        userId: user['id'] as int,
        mentorId: body['mentor_id'] as int,
        topik: body['topik'] as String,
        catatan: body['catatan'] as String,
      );
      return _json(201, {'success': true, 'data': row});
    }
    final row = id == null ? null : _cari(bimbingan, (b) => b['id'] == id);
    if (row == null) return _tidakAda('Pengajuan bimbingan tidak ditemukan');
    if (method == 'GET') return _ok(_bimbinganJson(row));
    if (method == 'PUT') {
      if (pemroses) {
        final status = body['status'];
        if (status != 'disetujui' && status != 'ditolak') {
          return _invalid('The selected status is invalid.');
        }
        row['status'] = status;
        return _ok(row);
      }
      if (row['user_id'] != user['id']) {
        return _json(403, {'success': false, 'message': 'Anda tidak berhak mengubah pengajuan ini'});
      }
      if (row['status'] != 'menunggu') {
        return _json(403, {
          'success': false,
          'message': 'Pengajuan yang sudah diproses tidak bisa diubah',
        });
      }
      final error = _validBimbingan({...row, ...body});
      if (error != null) return _invalid(error);
      row.addAll(body);
      return _ok(row);
    }
    if (user['role'] != 'admin') {
      if (row['user_id'] != user['id']) {
        return _json(403, {'success': false, 'message': 'Anda tidak berhak menghapus pengajuan ini'});
      }
      if (row['status'] != 'menunggu') {
        return _json(403, {
          'success': false,
          'message': 'Pengajuan yang sudah diproses tidak bisa dibatalkan',
        });
      }
    }
    bimbingan.remove(row);
    return _json(200, {'success': true, 'message': 'Pengajuan bimbingan berhasil dibatalkan'});
  }

  // --------------------------------------------------------------- validasi

  static bool _kosong(Object? v) => v is! String || v.trim().isEmpty;

  String? _validLomba(Map<String, dynamic> b) {
    if (_kosong(b['nama_lomba'])) return 'The nama lomba field is required.';
    if (!kategori.any((k) => k['id'] == b['kategori_id'])) {
      return 'The selected kategori id is invalid.';
    }
    return null;
  }

  String? _validMentor(Map<String, dynamic> b) {
    if (_kosong(b['nama_mentor'])) return 'The nama mentor field is required.';
    if (_kosong(b['spesialisasi'])) return 'The spesialisasi field is required.';
    return null;
  }

  String? _validNotifikasi(Map<String, dynamic> b) {
    if (_kosong(b['pesan'])) return 'The pesan field is required.';
    if (_kosong(b['tipe'])) return 'The tipe field is required.';
    return null;
  }

  String? _validMahasiswa(Map<String, dynamic> b, int? kecuali) {
    if (_kosong(b['name'])) return 'The name field is required.';
    if (_kosong(b['email'])) return 'The email field is required.';
    if (users.any((u) => u['email'] == b['email'] && u['id'] != kecuali)) {
      return 'The email has already been taken.';
    }
    return null;
  }

  String? _validTeam(Map<String, dynamic> b) {
    for (final k in ['nama_team', 'bidang', 'kebutuhan_skill', 'deskripsi']) {
      if (_kosong(b[k])) return 'The $k field is required.';
    }
    return null;
  }

  String? _validBimbingan(Map<String, dynamic> b) {
    if (!mentor.any((m) => m['id'] == b['mentor_id'])) {
      return 'The selected mentor id is invalid.';
    }
    if (_kosong(b['topik'])) return 'The topik field is required.';
    if (_kosong(b['catatan'])) return 'The catatan field is required.';
    return null;
  }

  // ------------------------------------------------------------- bentuk JSON

  Map<String, dynamic> _userJson(Map<String, dynamic> u) => {
        'id': u['id'],
        'name': u['name'],
        'email': u['email'],
        'role': u['role'],
        'nim': u['nim'],
        'prodi': u['prodi'],
      };

  /// /api/mahasiswa tidak mengirim role dan password.
  Map<String, dynamic> _mahasiswaJson(Map<String, dynamic> u) => {
        'id': u['id'],
        'name': u['name'],
        'email': u['email'],
        'nim': u['nim'],
        'prodi': u['prodi'],
        'keahlian': null,
        'created_at': u['created_at'],
      };

  Map<String, dynamic> _lombaJson(Map<String, dynamic> l) => {
        ...l,
        'kategori': _cari(kategori, (k) => k['id'] == l['kategori_id']),
      };

  Map<String, dynamic> _teamJson(Map<String, dynamic> t) {
    final pemilik = _cari(users, (u) => u['id'] == t['user_id']);
    return {
      ...t,
      'user': pemilik == null ? null : {'id': pemilik['id'], 'name': pemilik['name']},
    };
  }

  Map<String, dynamic> _bimbinganJson(Map<String, dynamic> b) {
    final m = _cari(mentor, (x) => x['id'] == b['mentor_id']);
    final u = _cari(users, (x) => x['id'] == b['user_id']);
    return {
      ...b,
      'mentor': m == null
          ? null
          : {'id': m['id'], 'nama_mentor': m['nama_mentor'], 'spesialisasi': m['spesialisasi']},
      'user': u == null
          ? null
          : {'id': u['id'], 'name': u['name'], 'nim': u['nim'], 'prodi': u['prodi']},
    };
  }

  // ---------------------------------------------------------------- pembantu

  /// Seperti ->latest(): yang paling baru dibuat di atas.
  List<Map<String, dynamic>> _terbaru(List<Map<String, dynamic>> tabel) {
    final salinan = [...tabel];
    salinan.sort((a, b) {
      final banding = (b['created_at'] as String).compareTo(a['created_at'] as String);
      return banding != 0 ? banding : (b['id'] as int).compareTo(a['id'] as int);
    });
    return salinan;
  }

  int _maxId(List<Map<String, dynamic>> tabel) =>
      tabel.fold<int>(0, (m, r) => (r['id'] as int) > m ? r['id'] as int : m);

  static Map<String, dynamic>? _cari(
      List<Map<String, dynamic>> tabel, bool Function(Map<String, dynamic>) cocok) {
    for (final row in tabel) {
      if (cocok(row)) return row;
    }
    return null;
  }

  String? _token(http.Request r) {
    final header = r.headers['Authorization'] ?? r.headers['authorization'];
    if (header == null || !header.startsWith('Bearer ')) return null;
    return header.substring(7);
  }

  Map<String, dynamic>? _userDariToken(http.Request r) {
    final id = tokens[_token(r)];
    return id == null ? null : _cari(users, (u) => u['id'] == id);
  }

  http.Response _ok(Object data) => _json(200, {'success': true, 'data': data});

  http.Response _unauthenticated() => _json(401, {'message': 'Unauthenticated.'});

  http.Response _tidakAda(String pesan) =>
      _json(404, {'success': false, 'message': pesan});

  http.Response _invalid(String pesan) => _json(422, {
        'message': pesan,
        'errors': {
          'field': [pesan],
        },
      });

  http.Response _json(int code, Object body) => http.Response(
        jsonEncode(body),
        code,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
}
