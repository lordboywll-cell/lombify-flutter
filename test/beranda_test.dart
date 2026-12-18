import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/utils/routes.dart';

import 'helpers.dart';

const _mhs = 'mahasiswa@lombify.com';

void main() {
  testWidgets('beranda menampilkan sambutan dan lomba per kategori',
      (tester) async {
    await pumpApp(tester,
        route: Routes.beranda, asEmail: _mhs, size: const Size(1000, 2400));
    expect(find.text('Selamat Datang Mahasiswa! 🚀'), findsOneWidget);
    expect(find.text('Desain (1)'), findsOneWidget);
    expect(find.text('Teknologi (2)'), findsOneWidget);
    expect(find.text('Bisnis (1)'), findsOneWidget);
  });

  testWidgets('tap kartu lomba membuka detail dengan data lomba',
      (tester) async {
    await pumpApp(tester,
        route: Routes.beranda, asEmail: _mhs, size: const Size(1000, 2400));
    await tester.tap(find.text('Hackathon Web & AI 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Lomba'), findsOneWidget);
    expect(find.text('Hackathon Web & AI 2026'), findsOneWidget);
    expect(find.text('Bentuk Tim Lomba'), findsOneWidget);
  });

  testWidgets('Bentuk Tim Lomba membuka Team Matching', (tester) async {
    await pumpApp(tester,
        route: Routes.beranda, asEmail: _mhs, size: const Size(1000, 2400));
    await tester.tap(find.text('Hackathon Web & AI 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bentuk Tim Lomba'));
    await tester.pumpAndSettle();
    expect(find.text('+ Buat Tim'), findsOneWidget);
  });
}
