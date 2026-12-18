import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/models/pengajuan_bimbingan.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/pengajuan_card.dart';

import 'helpers.dart';

const _mentor = 'mentor@lombify.com';
const _big = Size(1000, 1600);

void main() {
  testWidgets('cuma menampilkan pengajuan untuk mentor ini', (tester) async {
    await pumpApp(tester,
        route: Routes.mentorBimbingan, asEmail: _mentor, size: _big);
    // Data awal: 1 pengajuan ke Rizky (mentor 3), 1 lagi ke Siti (mentor 2).
    expect(find.byType(PengajuanCard), findsOneWidget);
    expect(find.text('Persiapan Hackathon AI'), findsOneWidget);
    expect(find.text('Review desain UI lomba UI/UX'), findsNothing);
    expect(find.text('Budi Mahasiswa'), findsOneWidget);
    expect(find.text('1 menunggu jawaban dari 1 pengajuan'), findsOneWidget);
  });

  testWidgets('menu mentor cuma Pengajuan Masuk dan Keluar', (tester) async {
    await pumpApp(tester,
        route: Routes.mentorBimbingan, asEmail: _mentor, size: _big);
    expect(find.text('Manajemen Lomba'), findsNothing);
    expect(find.text('Team Matching'), findsNothing);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('terima pengajuan, status di sisi mahasiswa ikut berubah',
      (tester) async {
    await pumpApp(tester,
        route: Routes.mentorBimbingan, asEmail: _mentor, size: _big);
    await tester.tap(find.text('Terima'));
    await tester.pumpAndSettle();
    expect(find.text('Pengajuan "Persiapan Hackathon AI" diterima.'),
        findsOneWidget);
    expect(find.text('Terima'), findsNothing);
    expect(find.text('Sudah kamu terima.'), findsOneWidget);

    final punyaBudi = DataStore.instance
        .pengajuanMilik(2)
        .firstWhere((p) => p.topik == 'Persiapan Hackathon AI');
    expect(punyaBudi.status, PengajuanBimbingan.statusDiterima);
    expect(punyaBudi.bisaDiubah, isFalse);
  });

  testWidgets('tolak pengajuan pakai konfirmasi', (tester) async {
    await pumpApp(tester,
        route: Routes.mentorBimbingan, asEmail: _mentor, size: _big);
    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yakin ingin menolak'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Tolak').last);
    await tester.pumpAndSettle();
    expect(find.text('Sudah kamu tolak.'), findsOneWidget);
    expect(find.text('Ditolak'), findsOneWidget);
  });

  testWidgets('batal menolak tidak mengubah status', (tester) async {
    await pumpApp(tester,
        route: Routes.mentorBimbingan, asEmail: _mentor, size: _big);
    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Menunggu'), findsOneWidget);
    expect(find.text('Terima'), findsOneWidget);
  });

  testWidgets('pengajuan baru mahasiswa langsung masuk ke mentor',
      (tester) async {
    await pumpApp(tester,
        route: Routes.mentorBimbingan,
        asEmail: _mentor,
        size: _big,
        arrange: (store) => store.savePengajuan(PengajuanBimbingan(
              id: 0,
              userId: 3,
              mentorId: 3,
              topik: 'Dataset untuk lomba data science',
              catatan: '',
              tanggal: DateTime(2026, 12, 18),
            )));
    expect(find.text('Dataset untuk lomba data science'), findsOneWidget);
    expect(find.text('Siti Mahasiswa'), findsOneWidget);
    expect(find.text('Terima'), findsNWidgets(2));
  });

  testWidgets('belum ada pengajuan masuk', (tester) async {
    await pumpApp(tester,
        route: Routes.mentorBimbingan,
        asEmail: _mentor,
        arrange: (store) {
          for (final p in store.pengajuanUntukMentor(3)) {
            store.removePengajuan(p.id);
          }
        });
    expect(find.text('Belum ada mahasiswa yang mengajukan bimbingan.'),
        findsOneWidget);
  });
}
