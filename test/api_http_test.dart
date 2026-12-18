import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lombify_app/models/app_user.dart';
import 'package:lombify_app/models/lomba.dart';
import 'package:lombify_app/models/mentor.dart';
import 'package:lombify_app/models/notifikasi.dart';
import 'package:lombify_app/models/pengajuan_bimbingan.dart';
import 'package:lombify_app/models/team.dart';
import 'package:lombify_app/services/api_helper.dart';
import 'package:lombify_app/services/auth_http.dart';
import 'package:lombify_app/services/bimbingan_http.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/services/lomba_http.dart';
import 'package:lombify_app/services/mahasiswa_http.dart';
import 'package:lombify_app/services/mentor_http.dart';
import 'package:lombify_app/services/notifikasi_http.dart';
import 'package:lombify_app/services/team_http.dart';

import 'fake_laravel.dart';
import 'helpers.dart';

http.Response _json(int code, Object body) => http.Response(
      jsonEncode(body),
      code,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  final auth = AuthService.instance;
  final store = DataStore.instance;

  group('AuthService (auth_http.dart)', () {
    test('login berhasil menyimpan token dengan key access_token', () async {
      final api = await siapkanApi();
      final user = await auth.login('admin@lombify.com', '12345678');
      expect(user, isNotNull);
      expect(user!.isAdmin, isTrue);
      expect(auth.isLoggedIn, isTrue);
      final token = await auth.storage.read(AuthService.tokenKey);
      expect(token, isNotNull);
      expect(api.tokens.containsKey(token), isTrue);
    });

    test('email berspasi dan huruf besar dikirim rapi', () async {
      final api = await siapkanApi();
      final user = await auth.login('  Admin@Lombify.COM ', '12345678');
      expect(user, isNotNull);
      expect(api.bodyTerakhir('POST', '/login')!['email'], 'admin@lombify.com');
    });

    test('password salah (401) mengembalikan null tanpa token', () async {
      await siapkanApi();
      expect(await auth.login('admin@lombify.com', 'salah'), isNull);
      expect(await auth.readToken(), isNull);
      expect(auth.currentUser, isNull);
    });

    test('akun mentor nyambung ke data mentor lewat user_id', () async {
      await siapkanApi();
      final user = await auth.login('mentor@lombify.com', '12345678');
      expect(user!.isMentor, isTrue);
      expect(user.mentorId, 3);
    });

    test('server mati saat login melempar ApiException', () async {
      final api = await siapkanApi();
      api.mati = true;
      expect(
        () => auth.login('admin@lombify.com', '12345678'),
        throwsA(isA<ApiException>().having(
            (e) => e.message, 'message', contains('Tidak bisa terhubung'))),
      );
    });

    test('logout memanggil /logout dengan token lalu menghapus token',
        () async {
      final api = await siapkanApi(asEmail: 'mahasiswa@lombify.com');
      final token = await auth.readToken();
      await auth.logout();
      final req = api.requests.last;
      expect(req.url.path, endsWith('/api/logout'));
      expect(req.headers['Authorization'], 'Bearer $token');
      expect(await auth.readToken(), isNull);
      expect(auth.currentUser, isNull);
      expect(api.tokens, isEmpty);
    });

    test('isUserLoggedIn: tanpa token = false', () async {
      await siapkanApi();
      expect(await auth.isUserLoggedIn(), isFalse);
    });

    test('isUserLoggedIn: token masih berlaku memuat user dari /me',
        () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      final token = (await auth.readToken())!;
      // Aplikasi dibuka ulang: user di memori hilang, token masih tersimpan.
      await siapkanUlangTanpaLogout(api, token);
      expect(await auth.isUserLoggedIn(), isTrue);
      expect(auth.currentUser!.name, 'Administrator');
      expect(api.requests.last.url.path, endsWith('/api/me'));
    });

    test('isUserLoggedIn: token ditolak (401) dihapus', () async {
      final api = await siapkanApi();
      await auth.storage.write(AuthService.tokenKey, 'token-palsu');
      expect(await auth.isUserLoggedIn(), isFalse);
      expect(await auth.readToken(), isNull);
      expect(api.requests.last.url.path, endsWith('/api/me'));
    });

    test('isUserLoggedIn: server mati, token tetap disimpan', () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      api.mati = true;
      expect(await auth.isUserLoggedIn(), isFalse);
      expect(await auth.readToken(), isNotNull);
    });
  });

  group('api_helper.dart', () {
    test('authHeaders tanpa login tidak punya Authorization', () async {
      await siapkanApi();
      final headers = await authHeaders();
      expect(headers['Accept'], 'application/json');
      expect(headers.containsKey('Authorization'), isFalse);
    });

    test('authHeaders setelah login berisi Bearer token', () async {
      await siapkanApi(asEmail: 'admin@lombify.com');
      final token = await auth.readToken();
      expect((await authHeaders())['Authorization'], 'Bearer $token');
    });

    test('bacaData mengambil isi data dari balasan sukses', () {
      expect(
          bacaData(_json(200, {
            'success': true,
            'data': [1, 2],
          })),
          [1, 2]);
    });

    test('401 jadi UnauthorizedException', () {
      expect(() => bacaData(_json(401, {'message': 'Unauthenticated.'})),
          throwsA(isA<UnauthorizedException>()));
    });

    test('422 memakai pesan validasi pertama', () {
      expect(
        () => bacaData(_json(422, {
          'message': 'The given data was invalid.',
          'errors': {
            'email': ['The email has already been taken.'],
          },
        })),
        throwsA(isA<ApiException>().having((e) => e.message, 'message',
            'The email has already been taken.')),
      );
    });

    test('403 memakai message dari server', () {
      expect(
        () => bacaData(_json(403, {
          'success': false,
          'message': 'Anda bukan pemilik tim ini',
        })),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'Anda bukan pemilik tim ini')
            .having((e) => e.statusCode, 'statusCode', 403)),
      );
    });

    test('balasan bukan JSON (misalnya error 500 HTML)', () {
      expect(
        () => bacaData(http.Response('<html>error</html>', 500)),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'Server membalas kode 500.')),
      );
    });

    test('server mati jadi ApiException, bukan crash', () async {
      ApiClient.client = MockClient(
          (req) async => throw http.ClientException('refused', req.url));
      expect(() => LombaHttp.instance.getLombaList(),
          throwsA(isA<ApiException>()));
    });
  });

  group('service HTTP per fitur (pola product_http.dart)', () {
    test('GET lomba mengirim Bearer token dan parse list data', () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      final list = await LombaHttp.instance.getLombaList();
      expect(list.length, 4);
      expect(list.first.namaLomba, 'Lomba Desain UI/UX Nasional');
      expect(list.first.kategori, 'Desain');
      final token = await auth.readToken();
      expect(api.requests.last.headers['Authorization'], 'Bearer $token');
      expect(api.requests.last.url.path, endsWith('/api/lomba'));
    });

    test('tambah lomba tanpa token ditolak 401', () async {
      await siapkanApi();
      expect(
        () => LombaHttp.instance.tambah(const Lomba(
            id: 0,
            namaLomba: 'X',
            kategori: 'Desain',
            kategoriId: 1,
            deskripsi: '')),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('tambah lomba mengirim kategori_id', () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      await LombaHttp.instance.tambah(const Lomba(
          id: 0,
          namaLomba: 'Lomba Baru',
          kategori: 'Bisnis',
          kategoriId: 3,
          deskripsi: 'Deskripsi'));
      expect(api.bodyTerakhir('POST', '/lomba'), {
        'nama_lomba': 'Lomba Baru',
        'kategori_id': 3,
        'deskripsi': 'Deskripsi',
      });
      expect(api.lomba.length, 5);
    });

    test('ubah dan hapus lomba memakai PUT dan DELETE ke /lomba/{id}',
        () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      final lomba = (await LombaHttp.instance.getLombaList()).first;
      await LombaHttp.instance.ubah(lomba.copyWith(namaLomba: 'Ganti'));
      expect(api.requests.last.method, 'PUT');
      expect(api.lomba.first['nama_lomba'], 'Ganti');
      await LombaHttp.instance.hapus(lomba.id);
      expect(api.requests.last.method, 'DELETE');
      expect(api.lomba.length, 3);
    });

    test('kategori lomba dari /kategori-lomba', () async {
      await siapkanApi();
      final kategori = await LombaHttp.instance.getKategoriList();
      expect(kategori.map((k) => k.nama), ['Desain', 'Teknologi', 'Bisnis']);
    });

    test('notifikasi: judul dan isi disimpan di kolom pesan', () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      await NotifikasiHttp.instance.tambah(Notifikasi(
        id: 0,
        judul: 'Libur',
        isi: 'Kampus libur seminggu.',
        kategori: 'Informasi',
        tanggal: DateTime(2026),
      ));
      expect(api.bodyTerakhir('POST', '/notifikasi'), {
        'pesan': 'Libur\nKampus libur seminggu.',
        'tipe': 'Informasi',
      });
      final list = await NotifikasiHttp.instance.getNotifikasiList();
      expect(list.first.judul, 'Libur');
      expect(list.first.isi, 'Kampus libur seminggu.');
    });

    test('mentor: user_id tidak dikirim saat ubah, sambungan akun tetap',
        () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      final rizky = (await MentorHttp.instance.getMentorList())
          .firstWhere((m) => m.id == 3);
      expect(rizky.userId, 4);
      await MentorHttp.instance.ubah(rizky.copyWith(spesialisasi: 'AI'));
      expect(api.bodyTerakhir('PUT', '/mentor/3')!.containsKey('user_id'),
          isFalse);
      expect(api.mentor.firstWhere((m) => m['id'] == 3)['user_id'], 4);
    });

    test('mahasiswa: list wajib login', () async {
      await siapkanApi();
      expect(() => MahasiswaHttp.instance.getMahasiswaList(),
          throwsA(isA<UnauthorizedException>()));
    });

    test('mahasiswa: akun mahasiswa tidak boleh menambah (403)', () async {
      await siapkanApi(asEmail: 'mahasiswa@lombify.com');
      expect(
        () => MahasiswaHttp.instance.tambah(const AppUser(
            id: 0, name: 'A', email: 'a@x.com', role: 'mahasiswa')),
        throwsA(isA<ApiException>().having((e) => e.message, 'message',
            'Hanya admin yang boleh mengubah data mahasiswa')),
      );
    });

    test('mahasiswa: email kembar ditolak server (422)', () async {
      await siapkanApi(asEmail: 'admin@lombify.com');
      expect(
        () => MahasiswaHttp.instance.tambah(const AppUser(
            id: 0, name: 'A', email: 'admin@lombify.com', role: 'mahasiswa')),
        throwsA(isA<ApiException>().having(
            (e) => e.message, 'message', 'The email has already been taken.')),
      );
    });

    test('team: nama pemilik dari relasi user, skill jadi List', () async {
      await siapkanApi();
      final team = (await TeamHttp.instance.getTeamList()).first;
      expect(team.ownerName, 'Budi Mahasiswa');
      expect(team.kebutuhanSkill, ['Vue.js', 'Tailwind CSS', 'Figma']);
    });

    test('team: mengubah tim orang lain ditolak (403)', () async {
      await siapkanApi(asEmail: 'siti@lombify.com');
      final punyaBudi = (await TeamHttp.instance.getTeamList())
          .firstWhere((t) => t.userId == 2);
      expect(
        () => TeamHttp.instance.ubah(punyaBudi.copyWith(namaTeam: 'Rebut')),
        throwsA(isA<ApiException>().having(
            (e) => e.message, 'message', 'Anda bukan pemilik tim ini')),
      );
    });

    test('bimbingan: mahasiswa cuma menerima pengajuannya sendiri', () async {
      final api = await siapkanApi(asEmail: 'siti@lombify.com');
      api.tambahBimbingan(userId: 3, mentorId: 1, topik: 'Punya Siti');
      final list = await BimbinganHttp.instance.getPengajuanList();
      expect(list.map((p) => p.topik), ['Punya Siti']);
    });

    test('bimbingan: relasi mentor dan user ikut terbaca', () async {
      await siapkanApi(asEmail: 'mahasiswa@lombify.com');
      final list = await BimbinganHttp.instance.getPengajuanList();
      final p = list.firstWhere((p) => p.id == 2);
      expect(p.namaMentor, 'Rizky Pratama, M.T');
      expect(p.namaMahasiswa, 'Budi Mahasiswa');
      expect(p.status, PengajuanBimbingan.statusMenunggu);
    });

    test('bimbingan: mentor menolak mengirim status ditolak', () async {
      final api = await siapkanApi(asEmail: 'mentor@lombify.com');
      await BimbinganHttp.instance
          .ubahStatus(2, PengajuanBimbingan.statusDitolak);
      expect(api.bodyTerakhir('PUT', '/bimbingan/2'), {'status': 'ditolak'});
      expect(api.bimbingan.firstWhere((b) => b['id'] == 2)['status'],
          'ditolak');
    });

    test('bimbingan: yang sudah diproses tidak bisa dibatalkan (403)',
        () async {
      await siapkanApi(asEmail: 'mahasiswa@lombify.com');
      expect(() => BimbinganHttp.instance.hapus(1),
          throwsA(isA<ApiException>()));
    });
  });

  group('model fromJson', () {
    test('angka berupa teks tetap terbaca', () {
      final lomba = Lomba.fromJson({
        'id': '7',
        'nama_lomba': 'X',
        'kategori_id': '2',
        'deskripsi': null,
        'kategori': {'id': 2, 'nama': 'Teknologi'},
      });
      expect(lomba.id, 7);
      expect(lomba.kategoriId, 2);
      expect(lomba.deskripsi, '');
    });

    test('lomba tanpa relasi kategori', () {
      final lomba = Lomba.fromJson({'id': 1, 'nama_lomba': 'X'});
      expect(lomba.kategori, 'Tanpa Kategori');
    });

    test('notifikasi satu baris dari web PABW', () {
      final n = Notifikasi.fromJson({
        'id': 1,
        'pesan': 'Server maintenance malam ini',
        'tipe': 'Info',
        'created_at': '2026-12-15T12:00:00.000000Z',
      });
      expect(n.judul, 'Server maintenance malam ini');
      expect(n.isi, 'Server maintenance malam ini');
      expect(n.kategori, 'Info');
      expect(n.tanggal.day, 15);
    });

    test('status bimbingan Laravel dipetakan ke label aplikasi', () {
      expect(PengajuanBimbingan.statusDariServer('disetujui'),
          PengajuanBimbingan.statusDiterima);
      expect(PengajuanBimbingan.statusDariServer('ditolak'),
          PengajuanBimbingan.statusDitolak);
      expect(PengajuanBimbingan.statusDariServer('menunggu'),
          PengajuanBimbingan.statusMenunggu);
      expect(PengajuanBimbingan.statusKeServer(
          PengajuanBimbingan.statusDiterima), 'disetujui');
    });

    test('mahasiswa dari /api/mahasiswa tanpa role dianggap mahasiswa', () {
      final u = AppUser.fromJson({'id': 5, 'name': 'A', 'email': 'a@x.com'});
      expect(u.isMahasiswa, isTrue);
      expect(u.toJson().containsKey('password'), isFalse);
    });

    test('team toJson menggabung skill dengan koma', () {
      const team = Team(
        id: 0,
        userId: 2,
        ownerName: 'B',
        namaTeam: 'T',
        bidang: 'Teknologi',
        kebutuhanSkill: ['Flutter', 'Dart'],
        deskripsi: 'D',
      );
      expect(team.toJson()['kebutuhan_skill'], 'Flutter, Dart');
    });

    test('mentor copyWith tetap membawa userId', () {
      const m = Mentor(id: 1, namaMentor: 'A', spesialisasi: 'B', userId: 9);
      expect(m.copyWith(namaMentor: 'C').userId, 9);
    });
  });

  group('DataStore', () {
    test('lombaByKategori mengelompokkan per nama kategori', () async {
      await siapkanApi(asEmail: 'mahasiswa@lombify.com');
      await store.muatLomba();
      final grouped = store.lombaByKategori();
      expect(grouped.keys, ['Desain', 'Teknologi', 'Bisnis']);
      expect(grouped['Teknologi']!.length, 2);
    });

    test('saveLomba menambah lalu memuat ulang daftar dari server', () async {
      await siapkanApi(asEmail: 'admin@lombify.com');
      await store.saveLomba(const Lomba(
          id: 0,
          namaLomba: 'Baru',
          kategori: 'Desain',
          kategoriId: 1,
          deskripsi: ''));
      expect(store.lombaList.length, 5);
      expect(store.lombaList.first.namaLomba, 'Baru');
    });

    test('muatDashboard mengisi semua daftar', () async {
      await siapkanApi(asEmail: 'admin@lombify.com');
      await store.muatDashboard();
      expect(store.lombaList.length, 4);
      expect(store.mentorList.length, 3);
      expect(store.teamList.length, 3);
      expect(store.mahasiswaList.length, 2);
      expect(store.notifikasiList.length, 2);
    });

    test('pengajuanUntukMentor menyaring per mentor', () async {
      await siapkanApi(asEmail: 'mentor@lombify.com');
      await store.muatPengajuan();
      expect(store.pengajuanUntukMentor(3).map((p) => p.id), [2]);
      expect(store.pengajuanUntukMentor(2).map((p) => p.id), [1]);
    });

    test('ubahStatusPengajuan menolak yang sudah diproses', () async {
      final api = await siapkanApi(asEmail: 'mentor@lombify.com');
      await store.muatPengajuan();
      final jumlah = api.requests.length;
      expect(
          await store.ubahStatusPengajuan(
              1, PengajuanBimbingan.statusDitolak),
          isFalse);
      expect(api.requests.length, jumlah); // tidak ada request
    });

    test('hapus tertunda yang di-BATAL tidak dikirim', () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      await store.muatMentor();
      final removed = store.removeMentor(2)!;
      store.tundaHapus('k', () => MentorHttp.instance.hapus(2));
      store.batalHapus('k');
      store.restoreMentor(removed.index, removed.mentor);
      await store.jalankanHapus('k');
      expect(api.requests.where((r) => r.method == 'DELETE'), isEmpty);
      expect(store.mentorList.map((m) => m.id), [1, 2, 3]);
    });

    test('logout mengirim hapus tertunda sebelum token dihapus', () async {
      final api = await siapkanApi(asEmail: 'admin@lombify.com');
      await store.muatMentor();
      store.removeMentor(2);
      store.tundaHapus('k', () => MentorHttp.instance.hapus(2));
      await store.logout();
      final methods = api.requests.map((r) => r.method).toList();
      expect(methods.sublist(methods.length - 2), ['DELETE', 'POST']);
      expect(api.mentor.any((m) => m['id'] == 2), isFalse);
      expect(store.currentUser, isNull);
    });

    test('removeTeam id tidak ada mengembalikan null', () async {
      await siapkanApi();
      await store.muatTeam();
      expect(store.removeTeam(999), isNull);
    });
  });
}

/// Mensimulasikan aplikasi dibuka ulang: token tetap ada di penyimpanan,
/// user di memori hilang.
Future<void> siapkanUlangTanpaLogout(FakeLaravel api, String token) async {
  final storage = AuthService.instance.storage;
  await AuthService.instance.hapusSesi();
  await storage.write(AuthService.tokenKey, token);
  DataStore.instance.reset();
  ApiClient.client = api.client;
}
