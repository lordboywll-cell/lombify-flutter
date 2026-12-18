import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/dialogs.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/app_shell.dart';
import 'package:lombify_app/widgets/responsive_list.dart';

Future<void> _pump(WidgetTester tester, Widget home, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: home,
    onGenerateRoute: (settings) => MaterialPageRoute(
      builder: (_) => Scaffold(body: Text('PAGE ${settings.name}')),
      settings: settings,
    ),
  ));
  await tester.pumpAndSettle();
}

Widget _shell() => const AppShell(
      title: 'Portal Mahasiswa',
      currentRoute: Routes.beranda,
      body: Text('ISI'),
    );

Widget _list(int count) => Scaffold(
      body: ResponsiveList(
        itemCount: count,
        emptyMessage: 'Kosong nih',
        itemBuilder: (_, i) => Text('item $i'),
      ),
    );

void main() {
  setUp(() {
    DataStore.instance.reset();
    DataStore.instance.login('mahasiswa@lombify.com', '12345678');
  });

  group('AppShell', () {
    testWidgets('layar lebar menampilkan sidebar tanpa Drawer', (tester) async {
      await _pump(tester, _shell(), const Size(900, 700));
      expect(find.text('Team Matching'), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
      expect(find.text('ISI'), findsOneWidget);
    });

    testWidgets('layar sempit menyembunyikan menu di Drawer', (tester) async {
      await _pump(tester, _shell(), const Size(400, 800));
      expect(find.text('Team Matching'), findsNothing);
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.text('Team Matching'), findsOneWidget);
    });

    testWidgets('menu admin berbeda dengan menu mahasiswa', (tester) async {
      DataStore.instance.login('admin@lombify.com', '12345678');
      await _pump(tester, _shell(), const Size(900, 700));
      expect(find.text('Manajemen Lomba'), findsOneWidget);
      expect(find.text('Team Matching'), findsNothing);
    });

    testWidgets('pilih menu pindah ke route tujuan', (tester) async {
      await _pump(tester, _shell(), const Size(900, 700));
      await tester.tap(find.text('Team Matching'));
      await tester.pumpAndSettle();
      expect(find.text('PAGE ${Routes.team}'), findsOneWidget);
    });

    testWidgets('Keluar meminta konfirmasi lalu logout', (tester) async {
      await _pump(tester, _shell(), const Size(900, 700));
      await tester.tap(find.text('Keluar').first);
      await tester.pumpAndSettle();
      expect(find.text('Yakin ingin keluar dari akun?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Keluar'));
      await tester.pumpAndSettle();
      expect(DataStore.instance.currentUser, isNull);
      expect(find.text('PAGE ${Routes.login}'), findsOneWidget);
    });
  });

  group('ResponsiveList', () {
    testWidgets('sempit = ListView satu kolom', (tester) async {
      await _pump(tester, _list(3), const Size(400, 800));
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(GridView), findsNothing);
    });

    testWidgets('lebar = GridView', (tester) async {
      await _pump(tester, _list(3), const Size(900, 700));
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('kosong menampilkan pesan empty state', (tester) async {
      await _pump(tester, _list(0), const Size(400, 800));
      expect(find.text('Kosong nih'), findsOneWidget);
    });
  });

  group('showConfirmDialog', () {
    Future<bool?> open(WidgetTester tester, String tapLabel) async {
      bool? result;
      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showConfirmDialog(
                  context,
                  title: 'Hapus',
                  message: 'Yakin?',
                  confirmLabel: 'Hapus',
                );
              },
              child: const Text('buka'),
            ),
          ),
        ),
        const Size(400, 800),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, tapLabel).last);
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('konfirmasi mengembalikan true', (tester) async {
      expect(await open(tester, 'Hapus'), isTrue);
    });

    testWidgets('Batal mengembalikan false', (tester) async {
      expect(await open(tester, 'Batal'), isFalse);
    });
  });
}
