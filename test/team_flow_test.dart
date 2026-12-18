import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/team_card.dart';

import 'helpers.dart';

const _mhs = 'mahasiswa@lombify.com';
const _big = Size(1000, 1600);

Finder _inCard(String teamName, String text) => find.descendant(
      of: find.ancestor(
        of: find.text(teamName),
        matching: find.byType(TeamCard),
      ),
      matching: find.text(text),
    );

Future<void> _fillForm(WidgetTester tester,
    {required String nama, String skill = 'Flutter'}) async {
  await tester.enterText(find.byKey(const Key('team-name')), nama);
  // Bidang dipilih dari kategori lomba (/api/kategori-lomba).
  await tester.tap(find.byKey(const Key('team-bidang')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Teknologi').last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('team-skill')), skill);
  await tester.enterText(find.byKey(const Key('team-deskripsi')), 'Cari anggota');
}

void main() {
  testWidgets('hanya pemilik yang melihat Edit dan Hapus', (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    expect(_inCard('Garuda Tech Dev', 'Edit'), findsOneWidget);
    expect(_inCard('Pixel Prodigy', 'Hapus'), findsOneWidget);
    expect(_inCard('Byte Breakers', 'Edit'), findsNothing);
    expect(_inCard('Byte Breakers', 'Ajukan Gabung'), findsOneWidget);
  });

  testWidgets('form kosong menampilkan validasi', (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    await tester.tap(find.byKey(const Key('team-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('team-save')));
    await tester.pumpAndSettle();
    expect(find.text('Nama tim wajib diisi.'), findsOneWidget);
    expect(find.text('Bidang wajib diisi.'), findsOneWidget);
    expect(find.text('Kebutuhan skill wajib diisi.'), findsOneWidget);
  });

  testWidgets('skill yang hanya koma dianggap kosong', (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    await tester.tap(find.byKey(const Key('team-add')));
    await tester.pumpAndSettle();
    await _fillForm(tester, nama: 'Tim baru', skill: ' , ,');
    await tester.tap(find.byKey(const Key('team-save')));
    await tester.pumpAndSettle();
    expect(find.text('Kebutuhan skill wajib diisi.'), findsOneWidget);
  });

  testWidgets('buat tim mengembalikan data lewat Navigator.pop',
      (tester) async {
    final api = await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    await tester.tap(find.byKey(const Key('team-add')));
    await tester.pumpAndSettle();
    await _fillForm(tester, nama: 'Tim baru', skill: ' Flutter, ,Dart,');
    await tester.tap(find.byKey(const Key('team-save')));
    await tester.pumpAndSettle();

    expect(find.text('Tim berhasil dibuat!'), findsOneWidget);
    expect(find.text('Tim baru'), findsOneWidget);
    expect(_inCard('Tim baru', 'Flutter'), findsOneWidget);
    expect(_inCard('Tim baru', 'Dart'), findsOneWidget);
    expect(DataStore.instance.teamList.first.namaTeam, 'Tim baru');
    expect(DataStore.instance.teamList.first.ownerName, 'Budi Mahasiswa');
    // Body POST /api/team: skill digabung koma, pemilik tidak dikirim.
    expect(api.bodyTerakhir('POST', '/team'), {
      'nama_team': 'Tim baru',
      'bidang': 'Teknologi',
      'kebutuhan_skill': 'Flutter, Dart',
      'deskripsi': 'Cari anggota',
    });
  });

  testWidgets('edit mengirim data tim ke form lewat arguments',
      (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    await tester.tap(_inCard('Garuda Tech Dev', 'Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Tim'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Garuda Tech Dev'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('team-name')), 'Garuda Baru');
    await tester.tap(find.byKey(const Key('team-save')));
    await tester.pumpAndSettle();
    expect(find.text('Tim berhasil diperbarui!'), findsOneWidget);
    expect(find.text('Garuda Baru'), findsOneWidget);
    expect(DataStore.instance.teamList.length, 3);
  });

  testWidgets('hapus dengan konfirmasi lalu BATAL mengembalikan tim',
      (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    final idsAwal = DataStore.instance.teamList.map((t) => t.id).toList();

    await tester.tap(_inCard('Pixel Prodigy', 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Yakin ingin menghapus tim ini?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Hapus').last);
    await tester.pumpAndSettle();
    expect(find.text('Pixel Prodigy'), findsNothing);
    expect(find.text('Tim berhasil dihapus!'), findsOneWidget);

    await tester.tap(find.text('BATAL'));
    await tester.tap(find.text('BATAL'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Pixel Prodigy'), findsOneWidget);
    expect(DataStore.instance.teamList.map((t) => t.id).toList(), idsAwal);
  });

  testWidgets('batal di dialog tidak menghapus', (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    await tester.tap(_inCard('Pixel Prodigy', 'Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Pixel Prodigy'), findsOneWidget);
  });

  testWidgets('daftar kosong menampilkan empty state', (tester) async {
    await pumpApp(
      tester,
      route: Routes.team,
      asEmail: _mhs,
      arrange: (api) => api.team.clear(),
    );
    expect(
      find.text('Belum ada tim yang tersedia. Jadilah yang pertama membuat tim.'),
      findsOneWidget,
    );
  });
}
