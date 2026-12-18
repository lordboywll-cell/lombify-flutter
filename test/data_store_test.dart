import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/models/app_user.dart';
import 'package:lombify_app/models/lomba.dart';
import 'package:lombify_app/models/mentor.dart';
import 'package:lombify_app/models/notifikasi.dart';
import 'package:lombify_app/models/pengajuan_bimbingan.dart';
import 'package:lombify_app/models/team.dart';
import 'package:lombify_app/services/data_store.dart';

void main() {
  final store = DataStore.instance;

  setUp(store.reset);

  group('login', () {
    test('akun demo mentor nyambung ke data mentor', () {
      final user = store.login('mentor@lombify.com', '12345678')!;
      expect(user.isMentor, isTrue);
      expect(store.mentorById(user.mentorId!)!.namaMentor, user.name);
    });

    test('email berspasi dan huruf besar tetap diterima', () {
      final user = store.login('  Admin@Lombify.COM ', '12345678');
      expect(user, isNotNull);
      expect(user!.isAdmin, isTrue);
      expect(store.currentUser, same(user));
    });

    test('password salah mengembalikan null', () {
      expect(store.login('admin@lombify.com', 'salah'), isNull);
      expect(store.currentUser, isNull);
    });

    test('logout mengosongkan currentUser', () {
      store.login('mahasiswa@lombify.com', '12345678');
      store.logout();
      expect(store.currentUser, isNull);
    });
  });

  group('lomba', () {
    test('saveLomba id 0 menambah di indeks 0 dengan id baru', () {
      final before = store.lombaList.length;
      final saved = store.saveLomba(
        const Lomba(id: 0, namaLomba: 'Baru', kategori: 'Seni', deskripsi: ''),
      );
      expect(store.lombaList.length, before + 1);
      expect(saved.id, greaterThan(0));
      expect(store.lombaList.first.namaLomba, 'Baru');
    });

    test('saveLomba dengan id lama mengganti tanpa menambah', () {
      final first = store.lombaList.first;
      final before = store.lombaList.length;
      store.saveLomba(first.copyWith(namaLomba: 'Ganti'));
      expect(store.lombaList.length, before);
      expect(store.lombaList.first.namaLomba, 'Ganti');
    });

    test('removeLomba menghapus item', () {
      final id = store.lombaList.first.id;
      store.removeLomba(id);
      expect(store.lombaList.any((l) => l.id == id), isFalse);
    });

    test('lombaByKategori mengelompokkan per kategori', () {
      final map = store.lombaByKategori();
      expect(map.keys.toList(), ['Desain', 'Teknologi', 'Bisnis']);
      expect(map['Teknologi']!.length, 2);
    });
  });

  group('team', () {
    test('removeTeam lalu restoreTeam memulihkan urutan', () {
      final original = store.teamList.map((t) => t.id).toList();
      final removed = store.removeTeam(original[1])!;
      expect(removed.index, 1);
      expect(store.teamList.length, original.length - 1);
      store.restoreTeam(removed.index, removed.team);
      expect(store.teamList.map((t) => t.id).toList(), original);
    });

    test('restoreTeam dua kali tidak menggandakan tim', () {
      final removed = store.removeTeam(store.teamList.first.id)!;
      store.restoreTeam(removed.index, removed.team);
      store.restoreTeam(removed.index, removed.team);
      expect(store.teamList.where((t) => t.id == removed.team.id).length, 1);
    });

    test('saveTeam id 0 menambah tim baru di atas', () {
      final saved = store.saveTeam(const Team(
        id: 0,
        userId: 2,
        ownerName: 'Budi Mahasiswa',
        namaTeam: 'Tim Baru',
        bidang: 'Mobile',
        kebutuhanSkill: ['Flutter'],
        deskripsi: 'x',
      ));
      expect(saved.id, greaterThan(0));
      expect(store.teamList.first.namaTeam, 'Tim Baru');
    });

    test('parseSkills membuang spasi dan item kosong', () {
      expect(Team.parseSkills(' a, ,b,'), ['a', 'b']);
    });
  });

  group('mentor', () {
    test('saveMentor dan removeMentor', () {
      final saved = store.saveMentor(
        const Mentor(id: 0, namaMentor: 'Andi', spesialisasi: 'AI'),
      );
      expect(store.mentorList.first.id, saved.id);
      store.removeMentor(saved.id);
      expect(store.mentorList.any((m) => m.id == saved.id), isFalse);
    });

    test('saveMentor dengan id lama yang sudah dihapus mengembalikan id itu',
        () {
      final siti = store.mentorList.firstWhere((m) => m.id == 2);
      store.removeMentor(2);
      final restored = store.saveMentor(siti);
      expect(restored.id, 2);
      expect(store.mentorList.where((m) => m.id == 2).length, 1);
      expect(store.mentorList.length, 3);
    });
  });

  group('notifikasi', () {
    test('saveNotifikasi id 0 menambah di atas, remove + restore', () {
      final saved = store.saveNotifikasi(Notifikasi(
        id: 0,
        judul: 'Baru',
        isi: 'x',
        kategori: 'Informasi',
        tanggal: DateTime(2026, 12, 18),
      ));
      expect(saved.id, greaterThan(0));
      expect(store.notifikasiList.first.judul, 'Baru');
      final removed = store.removeNotifikasi(saved.id)!;
      expect(store.notifikasiList.any((n) => n.id == saved.id), isFalse);
      store.restoreNotifikasi(removed.index, removed.notifikasi);
      store.restoreNotifikasi(removed.index, removed.notifikasi);
      expect(store.notifikasiList.where((n) => n.id == saved.id).length, 1);
    });
  });

  group('mahasiswa', () {
    test('mahasiswaList tidak memuat admin dan mentor', () {
      expect(store.mahasiswaList.every((u) => u.isMahasiswa), isTrue);
      expect(store.mahasiswaList.length, 2);
    });

    test('mahasiswa baru bisa login, email disimpan huruf kecil', () {
      store.saveMahasiswa(const AppUser(
        id: 0,
        name: 'Rina',
        email: ' Rina@Lombify.com ',
        role: 'admin', // tetap dipaksa jadi mahasiswa
        nim: '123',
        prodi: 'SI',
      ));
      final user = store.login('rina@lombify.com', '12345678');
      expect(user, isNotNull);
      expect(user!.isAdmin, isFalse);
    });

    test('emailDipakai mengabaikan akun yang sedang diedit', () {
      expect(store.emailDipakai('MAHASISWA@lombify.com'), isTrue);
      expect(store.emailDipakai('mahasiswa@lombify.com', exceptId: 2), isFalse);
    });

    test('admin dan mentor tidak bisa dihapus lewat removeMahasiswa', () {
      expect(store.removeMahasiswa(1), isNull);
      expect(store.removeMahasiswa(4), isNull);
      expect(store.login('admin@lombify.com', '12345678'), isNotNull);
    });

    test('removeMahasiswa lalu restore memulihkan login', () {
      final removed = store.removeMahasiswa(3)!;
      expect(store.login('siti@lombify.com', '12345678'), isNull);
      store.restoreMahasiswa(removed.index, removed.mahasiswa);
      expect(store.login('siti@lombify.com', '12345678'), isNotNull);
    });
  });

  group('pengajuan bimbingan', () {
    test('pengajuanMilik hanya milik user itu', () {
      store.savePengajuan(PengajuanBimbingan(
        id: 0,
        userId: 3,
        mentorId: 1,
        topik: 't',
        catatan: '',
        tanggal: DateTime(2026, 12, 18),
      ));
      expect(store.pengajuanMilik(2).every((p) => p.userId == 2), isTrue);
      expect(store.pengajuanMilik(3).length, 1);
    });

    test('status default Menunggu dan bisa diubah', () {
      final p = PengajuanBimbingan(
        id: 0,
        userId: 2,
        mentorId: 1,
        topik: 't',
        catatan: '',
        tanggal: DateTime(2026, 12, 18),
      );
      expect(p.status, PengajuanBimbingan.statusMenunggu);
      expect(p.bisaDiubah, isTrue);
      expect(p.copyWith(status: PengajuanBimbingan.statusDitolak).bisaDiubah,
          isFalse);
    });

    test('mentor terima pengajuan, setelah itu status terkunci', () {
      final masuk = store.pengajuanUntukMentor(3);
      expect(masuk.every((p) => p.mentorId == 3), isTrue);
      final id = masuk.firstWhere((p) => p.bisaDiubah).id;
      expect(store.ubahStatusPengajuan(id, PengajuanBimbingan.statusDiterima),
          isTrue);
      expect(store.ubahStatusPengajuan(id, PengajuanBimbingan.statusDitolak),
          isFalse);
      final hasil = store.pengajuanMilik(2).firstWhere((p) => p.id == id);
      expect(hasil.status, PengajuanBimbingan.statusDiterima);
    });

    test('removePengajuan lalu restore kembali ke posisi semula', () {
      final awal = store.pengajuanMilik(2).map((p) => p.id).toList();
      final removed = store.removePengajuan(awal.last)!;
      store.restorePengajuan(removed.index, removed.pengajuan);
      expect(store.pengajuanMilik(2).map((p) => p.id).toList(), awal);
    });
  });

  test('reset mengembalikan data awal', () {
    store.login('admin@lombify.com', '12345678');
    store.removeLomba(store.lombaList.first.id);
    store.reset();
    expect(store.lombaList.length, 4);
    expect(store.mentorList.length, 3);
    expect(store.teamList.length, 3);
    expect(store.mahasiswaList.length, 2);
    expect(store.notifikasiList.length, 2);
    expect(store.pengajuanMilik(2).length, 2);
    expect(store.currentUser, isNull);
  });
}
