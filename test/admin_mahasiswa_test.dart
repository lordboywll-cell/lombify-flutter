import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/auth_http.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/mahasiswa_card.dart';

import 'helpers.dart';

const _admin = 'admin@lombify.com';
const _big = Size(1000, 1600);

Finder _cardButton(String nama, String tooltip) => find.descendant(
      of: find.ancestor(
          of: find.text(nama), matching: find.byType(MahasiswaCard)),
      matching: find.byTooltip(tooltip),
    );

Future<void> _isiForm(
  WidgetTester tester, {
  String nama = 'Andi Pratama',
  String nim = '1202230099',
  String email = 'andi@lombify.com',
  String prodi = 'Informatika',
}) async {
  await tester.enterText(find.byKey(const Key('mahasiswa-nama')), nama);
  await tester.enterText(find.byKey(const Key('mahasiswa-nim')), nim);
  await tester.enterText(find.byKey(const Key('mahasiswa-email')), email);
  await tester.enterText(find.byKey(const Key('mahasiswa-prodi')), prodi);
}

void main() {
  testWidgets('menampilkan mahasiswa saja, admin tidak ikut', (tester) async {
    await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    expect(find.byType(MahasiswaCard), findsNWidgets(2));
    expect(find.text('Daftar Mahasiswa (2)'), findsOneWidget);
    expect(find.text('Administrator'), findsNothing);
  });

  testWidgets('tambah mahasiswa kosong menampilkan validasi', (tester) async {
    await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    await tester.tap(find.text('Tambah Mahasiswa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('NIM wajib diisi.'), findsOneWidget);
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Program studi wajib diisi.'), findsOneWidget);
  });

  testWidgets('NIM huruf dan email kembar ditolak', (tester) async {
    await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    await tester.tap(find.text('Tambah Mahasiswa'));
    await tester.pumpAndSettle();
    await _isiForm(tester, nim: '12A', email: 'Mahasiswa@Lombify.com');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('NIM hanya boleh angka.'), findsOneWidget);
    expect(find.text('Email sudah dipakai akun lain.'), findsOneWidget);
  });

  testWidgets('tambah mahasiswa lalu akunnya bisa login', (tester) async {
    final api = await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    await tester.tap(find.text('Tambah Mahasiswa'));
    await tester.pumpAndSettle();
    await _isiForm(tester, email: 'Andi@Lombify.com');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Mahasiswa berhasil ditambahkan.'), findsOneWidget);
    expect(find.text('Andi Pratama'), findsOneWidget);

    // Tersimpan di server (POST /api/mahasiswa) dengan email huruf kecil.
    final baris = api.userByEmail('andi@lombify.com');
    expect(baris, isNotNull);
    expect(baris!['role'], 'mahasiswa');
    expect(api.bodyTerakhir('POST', '/mahasiswa')!.containsKey('password'),
        isFalse);

    final user = await AuthService.instance
        .login('andi@lombify.com', DataStore.defaultPassword);
    expect(user, isNotNull);
    expect(user!.isAdmin, isFalse);
    expect(user.nim, '1202230099');
  });

  testWidgets('edit mahasiswa ikut mengganti nama pemilik tim',
      (tester) async {
    await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    await tester.tap(_cardButton('Budi Mahasiswa', 'Edit'));
    await tester.pumpAndSettle();
    // Email sendiri boleh dipakai lagi waktu edit.
    await tester.enterText(
        find.byKey(const Key('mahasiswa-nama')), 'Budi Santoso');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Data mahasiswa berhasil diperbarui.'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    // Nama pemilik tim diambil server dari relasi user.
    await DataStore.instance.muatTeam();
    final timBudi = DataStore.instance.teamList.where((t) => t.userId == 2);
    expect(timBudi.every((t) => t.ownerName == 'Budi Santoso'), isTrue);
  });

  testWidgets('hapus mahasiswa lalu BATAL', (tester) async {
    final api = await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    await tester.tap(_cardButton('Siti Mahasiswa', 'Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Siti Mahasiswa'), findsNothing);
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();
    expect(find.text('Siti Mahasiswa'), findsOneWidget);
    // BATAL: DELETE tidak pernah dikirim, akun tetap ada di server.
    await tester.pump(const Duration(seconds: 5));
    expect(api.requests.where((r) => r.method == 'DELETE'), isEmpty);
    expect(api.userByEmail('siti@lombify.com'), isNotNull);
  });

  testWidgets('hapus mahasiswa tanpa BATAL dikirim ke server', (tester) async {
    final api = await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    await tester.tap(_cardButton('Siti Mahasiswa', 'Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(api.userByEmail('siti@lombify.com'), isNull);
    expect(api.requests.last.method, 'DELETE');
    expect(api.requests.last.url.path, endsWith('/api/mahasiswa/3'));
  });

  testWidgets('tap kartu membuka BottomSheet detail', (tester) async {
    await pumpApp(tester,
        route: Routes.adminMahasiswa, asEmail: _admin, size: _big);
    await tester.tap(find.text('Budi Mahasiswa'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Tim yang dibuat: 2'), findsOneWidget);
  });

  testWidgets('daftar mahasiswa kosong', (tester) async {
    await pumpApp(tester,
        route: Routes.adminMahasiswa,
        asEmail: _admin,
        arrange: (api) =>
            api.users.removeWhere((u) => u['role'] == 'mahasiswa'));
    expect(find.text('Belum ada data mahasiswa.'), findsOneWidget);
  });
}
