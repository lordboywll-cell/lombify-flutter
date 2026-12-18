import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/team_card.dart';

import 'helpers.dart';

const _mhs = 'mahasiswa@lombify.com';
const _admin = 'admin@lombify.com';
const _big = Size(1000, 1600);

Finder _inCard(String teamName, String text) => find.descendant(
      of: find.ancestor(of: find.text(teamName), matching: find.byType(TeamCard)),
      matching: find.text(text),
    );

Future<void> _deletePixel(WidgetTester tester) async {
  await tester.tap(_inCard('Pixel Prodigy', 'Hapus'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(TextButton, 'Hapus').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('setelah logout tidak ada halaman lama di back stack',
      (tester) async {
    await pumpApp(tester, route: Routes.beranda, asEmail: _mhs, size: _big);
    await tester.tap(find.text('Hackathon Web & AI 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bentuk Tim Lomba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Keluar'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login-email')), findsOneWidget);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    expect(nav.canPop(), isFalse);
  });

  testWidgets('SnackBar BATAL hilang sendiri setelah beberapa detik',
      (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    await _deletePixel(tester);
    expect(find.text('Tim berhasil dihapus!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Tim berhasil dihapus!'), findsNothing);
  });

  testWidgets('SnackBar tidak ikut ke halaman lain saat pindah menu',
      (tester) async {
    await pumpApp(tester, route: Routes.team, asEmail: _mhs, size: _big);
    await _deletePixel(tester);
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Tim berhasil dihapus!'), findsNothing);
  });

  testWidgets('membuka route halaman dalam tanpa login diarahkan ke login',
      (tester) async {
    await pumpApp(tester, route: Routes.team);
    expect(find.byKey(const Key('login-email')), findsOneWidget);
  });

  testWidgets('route detail tanpa login (refresh web) tidak crash',
      (tester) async {
    await pumpApp(tester, route: Routes.lombaDetail);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('login-email')), findsOneWidget);
  });

  testWidgets('kartu mentor tidak overflow dengan font besar (1.5x)',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in const [Size(1100, 700), Size(800, 360)]) {
      await pumpApp(tester, route: Routes.adminMentor, asEmail: _admin, size: size);
      expect(tester.takeException(), isNull, reason: 'ukuran $size');
    }
  });

  test('removeTeam dengan id tidak ada mengembalikan null', () async {
    await siapkanApi(asEmail: 'mahasiswa@lombify.com');
    await DataStore.instance.muatTeam();
    expect(DataStore.instance.removeTeam(999), isNull);
    expect(DataStore.instance.teamList.length, 3);
  });
}
