import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';

import 'helpers.dart';

Future<void> _login(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byKey(const Key('login-email')), email);
  await tester.enterText(find.byKey(const Key('login-password')), password);
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('submit kosong menampilkan pesan wajib diisi', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });

  testWidgets('subjudul login hanya menyebut role yang ada akunnya',
      (tester) async {
    await pumpApp(tester);
    expect(find.text('Masuk ke Akun Anda (Admin, Mahasiswa, Mentor)'), findsOneWidget);
  });

  testWidgets('format email salah', (tester) async {
    await pumpApp(tester);
    await _login(tester, 'abc', '12345678');
    expect(find.text('Format email tidak valid.'), findsOneWidget);
  });

  testWidgets('password salah tetap di layar login', (tester) async {
    await pumpApp(tester);
    await _login(tester, 'admin@lombify.com', 'salah123');
    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(find.byKey(const Key('login-email')), findsOneWidget);
    expect(DataStore.instance.currentUser, isNull);
  });

  testWidgets('admin masuk ke dashboard admin', (tester) async {
    await pumpApp(tester);
    await _login(tester, '  Admin@Lombify.COM ', '12345678');
    expect(find.text('Manajemen Lomba'), findsOneWidget);
    expect(find.byKey(const Key('login-email')), findsNothing);
  });

  testWidgets('mahasiswa masuk ke beranda', (tester) async {
    await pumpApp(tester);
    await _login(tester, 'mahasiswa@lombify.com', '12345678');
    expect(find.text('Team Matching'), findsOneWidget);
    expect(find.byKey(const Key('login-email')), findsNothing);
  });

  testWidgets('mentor masuk ke halaman pengajuan masuk', (tester) async {
    await pumpApp(tester);
    await _login(tester, 'mentor@lombify.com', '12345678');
    expect(find.text('Pengajuan Masuk'), findsWidgets);
    expect(find.text('Team Matching'), findsNothing);
    expect(find.text('Manajemen Lomba'), findsNothing);
  });

  testWidgets('splash pindah ke login lewat pushReplacementNamed',
      (tester) async {
    await pumpApp(tester, route: Routes.splash, settle: false);
    await tester.pump();
    expect(find.text('LOMBIFY.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-email')), findsOneWidget);
  });
}
