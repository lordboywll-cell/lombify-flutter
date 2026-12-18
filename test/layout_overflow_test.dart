import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/models/app_user.dart';
import 'package:lombify_app/models/lomba.dart';
import 'package:lombify_app/models/mentor.dart';
import 'package:lombify_app/models/notifikasi.dart';
import 'package:lombify_app/models/pengajuan_bimbingan.dart';
import 'package:lombify_app/models/team.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/mentor_card.dart';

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

void _addLongData(DataStore store) {
  store.saveLomba(Lomba(
    id: 0,
    namaLomba: _long,
    kategori: _long,
    deskripsi: _long,
  ));
  store.saveMentor(Mentor(id: 0, namaMentor: _long, spesialisasi: _long));
  store.saveTeam(Team(
    id: 0,
    userId: 2,
    ownerName: _long,
    namaTeam: _long,
    bidang: _long,
    kebutuhanSkill: List.generate(12, (i) => 'Skill panjang nomor $i'),
    deskripsi: _long,
  ));
  store.saveNotifikasi(Notifikasi(
    id: 0,
    judul: _long,
    isi: _long,
    kategori: 'Informasi',
    tanggal: DateTime(2026, 12, 18),
  ));
  store.saveMahasiswa(AppUser(
    id: 0,
    name: _long,
    email: 'panjang@lombify.com',
    role: 'mahasiswa',
    nim: List.filled(40, '9').join(),
    prodi: _long,
  ));
  // Pengajuan dari mahasiswa bernama panjang ke akun demo mentor (id 3).
  store.savePengajuan(PengajuanBimbingan(
    id: 0,
    userId: store.mahasiswaList.last.id,
    mentorId: 3,
    topik: _long,
    catatan: _long,
    tanggal: DateTime(2026, 12, 18),
  ));
  // Pengajuan ke mentor bernama panjang yang baru ditambah di atas.
  store.savePengajuan(PengajuanBimbingan(
    id: 0,
    userId: 2,
    mentorId: store.mentorList.first.id,
    topik: _long,
    catatan: _long,
    tanggal: DateTime(2026, 12, 18),
  ));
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
