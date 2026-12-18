import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/mentor_card.dart';

import 'helpers.dart';

const _admin = 'admin@lombify.com';
const _big = Size(1000, 1600);

Finder _cardButton(String nama, String tooltip) => find.descendant(
      of: find.ancestor(of: find.text(nama), matching: find.byType(MentorCard)),
      matching: find.byTooltip(tooltip),
    );

void main() {
  testWidgets('menampilkan 3 mentor awal', (tester) async {
    await pumpApp(tester, route: Routes.adminMentor, asEmail: _admin, size: _big);
    expect(find.text('Daftar Mentor'), findsOneWidget);
    expect(find.byType(MentorCard), findsNWidgets(3));
  });

  testWidgets('tap mentor membuka BottomSheet detail', (tester) async {
    await pumpApp(tester, route: Routes.adminMentor, asEmail: _admin, size: _big);
    await tester.tap(find.text('Siti Aminah, S.Ds'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Mentor ID: 2'), findsOneWidget);
    expect(find.text('UI/UX Designer'), findsNWidgets(2)); // kartu + sheet
  });

  testWidgets('tambah mentor kosong menampilkan validasi', (tester) async {
    await pumpApp(tester, route: Routes.adminMentor, asEmail: _admin, size: _big);
    await tester.tap(find.text('Tambah Mentor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama mentor wajib diisi.'), findsOneWidget);
    expect(find.text('Spesialisasi wajib diisi.'), findsOneWidget);
  });

  testWidgets('tambah mentor valid', (tester) async {
    await pumpApp(tester, route: Routes.adminMentor, asEmail: _admin, size: _big);
    await tester.tap(find.text('Tambah Mentor'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('mentor-nama')), 'Andi, S.Kom');
    await tester.enterText(find.byKey(const Key('mentor-spesialisasi')), 'Mobile');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Mentor berhasil ditambahkan.'), findsOneWidget);
    expect(find.text('Andi, S.Kom'), findsOneWidget);
  });

  testWidgets('edit mentor', (tester) async {
    await pumpApp(tester, route: Routes.adminMentor, asEmail: _admin, size: _big);
    await tester.tap(_cardButton('Siti Aminah, S.Ds', 'Edit'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Siti Aminah, S.Ds'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('mentor-nama')), 'Siti Baru');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Data mentor berhasil diperbarui.'), findsOneWidget);
    expect(find.text('Siti Baru'), findsOneWidget);
  });

  testWidgets('hapus mentor lalu BATAL', (tester) async {
    await pumpApp(tester, route: Routes.adminMentor, asEmail: _admin, size: _big);
    final idsAwal = DataStore.instance.mentorList.map((m) => m.id).toList();
    await tester.tap(_cardButton('Siti Aminah, S.Ds', 'Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Siti Aminah, S.Ds'), findsNothing);
    expect(find.text('Mentor berhasil dihapus.'), findsOneWidget);
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();
    expect(find.text('Siti Aminah, S.Ds'), findsOneWidget);
    // Kembali ke posisi semula, bukan ke urutan paling atas.
    expect(DataStore.instance.mentorList.map((m) => m.id).toList(), idsAwal);
  });

  testWidgets('daftar mentor kosong', (tester) async {
    await pumpApp(tester,
        route: Routes.adminMentor,
        asEmail: _admin,
        arrange: (store) => store.mentorList.clear());
    expect(find.text('Belum ada data mentor.'), findsOneWidget);
  });
}
