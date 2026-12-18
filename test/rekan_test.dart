import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lombify_app/models/rekan.dart';
import 'package:lombify_app/services/rekan_service.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/rekan_tile.dart';

import 'helpers.dart';

const _mhs = 'mahasiswa@lombify.com';

/// Bentuk JSON sama seperti GET https://dummyjson.com/users.
String _jsonUsers(int jumlah) => jsonEncode({
      'users': List.generate(
        jumlah,
        (i) => {
          'id': i + 1,
          'firstName': 'Nama${i + 1}',
          'lastName': 'Mahasiswa',
          'email': 'user${i + 1}@x.dummyjson.com',
          'image': 'https://dummyjson.com/icon/user${i + 1}/128',
          'university': 'Universitas Contoh ${i + 1}',
          'company': {'title': 'Mobile Developer'},
          'address': {'city': 'Bandung'},
        },
      ),
      'total': 208,
      'skip': 0,
      'limit': jumlah,
    });

void _pakaiApi(int status, {int jumlah = 30, List<Uri>? catat}) {
  RekanService.instance = RekanService(
    client: MockClient((request) async {
      catat?.add(request.url);
      return http.Response(status == 200 ? _jsonUsers(jumlah) : 'error', status);
    }),
  );
}

void main() {
  tearDown(() => RekanService.instance = RekanService());

  group('RekanService', () {
    test('GET users dan ubah 30 data jadi List<Rekan>', () async {
      final urls = <Uri>[];
      _pakaiApi(200, catat: urls);
      final data = await RekanService.instance.fetchRekan();
      expect(data, hasLength(30));
      expect(data.first.namaLengkap, 'Nama1 Mahasiswa');
      expect(data.first.kampus, 'Universitas Contoh 1');
      expect(data.first.keahlian, 'Mobile Developer');
      expect(urls.single.path, '/users');
      expect(urls.single.queryParameters['limit'], '30');
    });

    test('status selain 200 melempar Exception', () async {
      _pakaiApi(500);
      expect(RekanService.instance.fetchRekan(), throwsException);
    });

    test('Rekan.fromJson menolak data tanpa id', () {
      expect(() => Rekan.fromJson({'firstName': 'A'}),
          throwsA(isA<FormatException>()));
    });
  });

  testWidgets('daftar rekan tampil dari API (ListView.separated)', (t) async {
    _pakaiApi(200);
    await pumpApp(t, route: Routes.rekan, asEmail: _mhs, size: const Size(390, 844));
    expect(find.text('30 mahasiswa dari API'), findsOneWidget);
    expect(find.byType(ListView), findsWidgets);
    expect(find.byType(RekanTile), findsWidgets);
    expect(find.text('Nama1 Mahasiswa'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('tab Galeri pakai GridView.builder', (t) async {
    _pakaiApi(200);
    await pumpApp(t, route: Routes.rekan, asEmail: _mhs, size: const Size(390, 844));
    await t.tap(find.text('Galeri'));
    await t.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(RekanGridCard), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('loading tampil sebelum data datang', (t) async {
    _pakaiApi(200);
    await pumpApp(t,
        route: Routes.rekan, asEmail: _mhs, size: const Size(390, 844), settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Mengambil data dari server...'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('30 mahasiswa dari API'), findsOneWidget);
  });

  testWidgets('API gagal: pesan error + SnackBar, Coba Lagi memuat ulang', (t) async {
    _pakaiApi(500);
    await pumpApp(t, route: Routes.rekan, asEmail: _mhs, size: const Size(390, 844));
    expect(find.text('Gagal memuat data rekan. Cek koneksi internet kamu.'),
        findsOneWidget);
    expect(find.text('Koneksi ke server gagal.'), findsOneWidget);
    expect(find.text('Data belum termuat'), findsOneWidget);
    expect(find.text('COBA LAGI'), findsOneWidget);
    _pakaiApi(200);
    await t.tap(find.text('Coba Lagi'));
    await t.pumpAndSettle();
    expect(find.text('30 mahasiswa dari API'), findsOneWidget);
  });

  testWidgets('tap rekan -> detail (arguments) -> Ajak -> data balik + SnackBar',
      (t) async {
    _pakaiApi(200);
    await pumpApp(t, route: Routes.rekan, asEmail: _mhs, size: const Size(390, 844));
    await t.tap(find.text('Nama2 Mahasiswa'));
    await t.pumpAndSettle();
    expect(find.text('Detail Rekan'), findsOneWidget);
    expect(find.text('Universitas Contoh 2'), findsOneWidget);
    await t.ensureVisible(find.text('Ajak ke Tim'));
    await t.tap(find.text('Ajak ke Tim'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, 'Ajak'));
    await t.pumpAndSettle();
    expect(find.text('Detail Rekan'), findsNothing);
    expect(find.text('Ajakan gabung tim untuk Nama2 Mahasiswa dicatat.'),
        findsOneWidget);
  });

  testWidgets('menu Drawer punya Cari Rekan Tim', (t) async {
    _pakaiApi(200);
    await pumpApp(t, route: Routes.beranda, asEmail: _mhs, size: const Size(390, 844));
    await t.tap(find.byTooltip('Open navigation menu'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cari Rekan Tim'));
    await t.pumpAndSettle();
    expect(find.text('30 mahasiswa dari API'), findsOneWidget);
  });

  // Nggak boleh overflow di HP (portrait/landscape) dan font besar.
  for (final size in const [
    Size(320, 568), Size(360, 640), Size(390, 844),
    Size(640, 360), Size(844, 390), Size(1100, 700),
  ]) {
    for (final scale in [1.0, 1.5]) {
      for (final tab in ['Daftar', 'Galeri', 'Detail', 'Error']) {
        testWidgets(
            'tanpa overflow: rekan $tab @ ${size.width.toInt()}x${size.height.toInt()} font ${scale}x',
            (t) async {
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          _pakaiApi(tab == 'Error' ? 500 : 200);
          await pumpApp(t, route: Routes.rekan, asEmail: _mhs, size: size);
          if (tab == 'Galeri') {
            await t.tap(find.text('Galeri'));
            await t.pumpAndSettle();
          }
          if (tab == 'Detail') {
            await t.tap(find.text('Nama1 Mahasiswa'));
            await t.pumpAndSettle();
          }
          expect(t.takeException(), isNull);
        });
      }
    }
  }
}
