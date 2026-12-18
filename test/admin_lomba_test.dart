import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/lomba_card.dart';

import 'helpers.dart';

const _admin = 'admin@lombify.com';
const _big = Size(1000, 1600);

Finder _cardButton(String nama, String tooltip) => find.descendant(
      of: find.ancestor(of: find.text(nama), matching: find.byType(LombaCard)),
      matching: find.byTooltip(tooltip),
    );

void main() {
  testWidgets('menampilkan 4 lomba awal', (tester) async {
    await pumpApp(tester, route: Routes.adminLomba, asEmail: _admin, size: _big);
    expect(find.text('Daftar Kompetisi / Lomba'), findsOneWidget);
    expect(find.byType(LombaCard), findsNWidgets(4));
  });

  testWidgets('tambah lomba kosong menampilkan validasi', (tester) async {
    await pumpApp(tester, route: Routes.adminLomba, asEmail: _admin, size: _big);
    await tester.tap(find.text('Tambah Lomba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama lomba wajib diisi.'), findsOneWidget);
    expect(find.text('Kategori wajib diisi.'), findsOneWidget);
  });

  testWidgets('tambah lomba valid', (tester) async {
    final api =
        await pumpApp(tester, route: Routes.adminLomba, asEmail: _admin, size: _big);
    await tester.tap(find.text('Tambah Lomba'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('lomba-nama')), 'Lomba Baru');
    // Kategori dipilih dari /api/kategori-lomba.
    await tester.tap(find.byKey(const Key('lomba-kategori')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bisnis').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Lomba berhasil ditambahkan.'), findsOneWidget);
    expect(find.text('Lomba Baru'), findsOneWidget);
    expect(DataStore.instance.lombaList.first.namaLomba, 'Lomba Baru');
    expect(DataStore.instance.lombaList.first.kategori, 'Bisnis');
    expect(api.bodyTerakhir('POST', '/lomba')!['kategori_id'], 3);
  });

  testWidgets('edit lomba mengisi form dengan data lama', (tester) async {
    await pumpApp(tester, route: Routes.adminLomba, asEmail: _admin, size: _big);
    await tester.tap(_cardButton('Cyber Security CTF', 'Edit'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Cyber Security CTF'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('lomba-nama')), 'CTF Baru');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Lomba berhasil diperbarui.'), findsOneWidget);
    expect(find.text('CTF Baru'), findsOneWidget);
    expect(DataStore.instance.lombaList.length, 4);
  });

  testWidgets('hapus lomba dengan konfirmasi', (tester) async {
    await pumpApp(tester, route: Routes.adminLomba, asEmail: _admin, size: _big);
    await tester.tap(_cardButton('Cyber Security CTF', 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Yakin ingin menghapus data ini?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Cyber Security CTF'), findsNothing);
    expect(find.text('Lomba berhasil dihapus.'), findsOneWidget);
  });

  testWidgets('daftar lomba kosong', (tester) async {
    await pumpApp(tester,
        route: Routes.adminLomba,
        asEmail: _admin,
        arrange: (api) => api.lomba.clear());
    expect(find.text('Belum ada data lomba.'), findsOneWidget);
  });

  testWidgets('dashboard admin menampilkan statistik', (tester) async {
    await pumpApp(tester,
        route: Routes.adminDashboard, asEmail: _admin, size: _big);
    expect(find.text('Selamat datang, Administrator'), findsOneWidget);
    expect(find.text('4'), findsOneWidget); // lomba
    expect(find.text('3'), findsNWidgets(2)); // mentor dan tim
    expect(find.text('Total Lomba'), findsOneWidget);
  });
}
