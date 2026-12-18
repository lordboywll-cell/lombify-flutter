import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/mentor_card.dart';

import 'fake_laravel.dart';
import 'helpers.dart';

const _admin = 'admin@lombify.com';
const _mhs = 'mahasiswa@lombify.com';
const _mentor = 'mentor@lombify.com';

const _sizes = <String, Size>{
  'HP portrait 360x640': Size(360, 640),
  'HP landscape 640x360': Size(640, 360),
  'HP landscape 800x360': Size(800, 360),
  'tablet/desktop 1100x700': Size(1100, 700),
};

const _screens = <String, String?>{
  Routes.login: null,
  Routes.splash: null,
  Routes.beranda: _mhs,
  Routes.team: _mhs,
  Routes.teamForm: _mhs,
  Routes.adminDashboard: _admin,
  Routes.adminLomba: _admin,
  Routes.adminMentor: _admin,
  Routes.adminMahasiswa: _admin,
  Routes.adminNotifikasi: _admin,
  Routes.notifikasi: _mhs,
  Routes.bimbingan: _mhs,
  Routes.mentorBimbingan: _mentor,
};

final _long = List.filled(30, 'Panjang sekali ').join(); // 450 karakter

/// Data dengan teks sangat panjang, dimasukkan ke server tiruan.
void _addLongData(FakeLaravel api) {
  final kategori = {'id': 99, 'nama': _long, 'deskripsi': null};
  api.kategori.add(kategori);
  api.tambahLomba(_long, kategoriId: 99, deskripsi: _long);
  final mentor = api.tambahMentor(_long, _long);
  final skill = List.generate(12, (i) => 'Skill panjang nomor $i').join(', ');
  api.tambahTeam(
      userId: 2, nama: _long, bidang: _long, skill: skill, deskripsi: _long);
  api.tambahNotifikasi(_long, _long);
  final mhs = api.tambahUser(
    name: _long,
    email: 'panjang@lombify.com',
    nim: List.filled(40, '9').join(),
    prodi: _long,
  );
  // Tim milik mahasiswa bernama panjang (nama pemilik ikut panjang).
  api.tambahTeam(
      userId: mhs['id'] as int, nama: _long, bidang: _long, skill: skill);
  // Pengajuan dari mahasiswa bernama panjang ke akun demo mentor (id 3).
  api.tambahBimbingan(
      userId: mhs['id'] as int, mentorId: 3, topik: _long, catatan: _long);
  // Pengajuan ke mentor bernama panjang yang baru ditambah di atas.
  api.tambahBimbingan(
      userId: 2, mentorId: mentor['id'] as int, topik: _long, catatan: _long);
}

void main() {
  for (final size in _sizes.entries) {
    for (final screen in _screens.entries) {
      for (final longData in [false, true]) {
        final label = '${screen.key} @ ${size.key}${longData ? ' (data panjang)' : ''}';
        testWidgets('tanpa overflow: $label', (tester) async {
          await pumpApp(
            tester,
            route: screen.key,
            asEmail: screen.value,
            size: size.value,
            settle: screen.key != Routes.splash,
            arrange: longData ? _addLongData : null,
          );
          if (screen.key == Routes.splash) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(tester.takeException(), isNull);
          if (screen.key == Routes.splash) {
            await tester.pump(const Duration(milliseconds: 1600));
            await tester.pumpAndSettle();
          }
        });
      }
    }

    testWidgets('tanpa overflow: detail lomba @ ${size.key}', (tester) async {
      await pumpApp(tester,
          route: Routes.beranda,
          asEmail: _mhs,
          size: size.value,
          arrange: _addLongData);
      tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(
            Routes.lombaDetail,
            arguments: DataStore.instance.lombaList.first,
          );
      await tester.pumpAndSettle();
      expect(find.text('Detail Lomba'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tanpa overflow: BottomSheet mentor @ ${size.key}',
        (tester) async {
      await pumpApp(tester,
          route: Routes.adminMentor, asEmail: _admin, size: size.value);
      await tester.tap(find.byType(MentorCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tanpa overflow: dialog ajukan bimbingan @ ${size.key}',
        (tester) async {
      await pumpApp(tester,
          route: Routes.bimbingan,
          asEmail: _mhs,
          size: size.value,
          arrange: _addLongData);
      await tester.tap(find.byKey(const Key('pengajuan-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pengajuan-mentor')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('tanpa overflow: dialog mahasiswa & pengumuman @ ${size.key}',
        (tester) async {
      await pumpApp(tester,
          route: Routes.adminMahasiswa, asEmail: _admin, size: size.value);
      await tester.tap(find.text('Tambah Mahasiswa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacementNamed(Routes.adminNotifikasi);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buat Pengumuman'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('tanpa overflow: dialog tambah lomba @ ${size.key}',
        (tester) async {
      await pumpApp(tester,
          route: Routes.adminLomba, asEmail: _admin, size: size.value);
      await tester.tap(find.text('Tambah Lomba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Nama lomba wajib diisi.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
