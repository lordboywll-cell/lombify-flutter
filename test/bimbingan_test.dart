import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/models/pengajuan_bimbingan.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/pengajuan_card.dart';

import 'helpers.dart';

const _mhs = 'mahasiswa@lombify.com';
const _big = Size(1000, 1600);

Future<void> _pilihMentor(WidgetTester tester, String nama) async {
  await tester.tap(find.byKey(const Key('pengajuan-mentor')));
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining(nama).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hanya menampilkan pengajuan milik sendiri', (tester) async {
    await pumpApp(tester,
        route: Routes.bimbingan,
        asEmail: _mhs,
        size: _big,
        arrange: (api) => api.tambahBimbingan(
              userId: 3, // Siti, bukan user yang login
              mentorId: 1,
              topik: 'Punya Siti',
            ));
    expect(find.byType(PengajuanCard), findsNWidgets(2));
    expect(find.text('Punya Siti'), findsNothing);
    expect(find.text('2 pengajuan, 1 menunggu'), findsOneWidget);
  });

  testWidgets('pengajuan yang sudah diterima tidak bisa diubah',
      (tester) async {
    await pumpApp(tester, route: Routes.bimbingan, asEmail: _mhs, size: _big);
    final kartuDiterima = find.ancestor(
      of: find.text('Review desain UI lomba UI/UX'),
      matching: find.byType(PengajuanCard),
    );
    expect(
      find.descendant(of: kartuDiterima, matching: find.text('Edit')),
      findsNothing,
    );
    expect(find.text('Sudah diproses mentor, tidak bisa diubah.'),
        findsOneWidget);
  });

  testWidgets('ajukan tanpa pilih mentor dan topik ditolak', (tester) async {
    await pumpApp(tester, route: Routes.bimbingan, asEmail: _mhs, size: _big);
    await tester.tap(find.byKey(const Key('pengajuan-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.text('Mentor wajib dipilih.'), findsOneWidget);
    expect(find.text('Topik wajib diisi.'), findsOneWidget);
    expect(find.text('Catatan wajib diisi.'), findsOneWidget);
  });

  testWidgets('ajukan bimbingan baru', (tester) async {
    await pumpApp(tester, route: Routes.bimbingan, asEmail: _mhs, size: _big);
    await tester.tap(find.byKey(const Key('pengajuan-add')));
    await tester.pumpAndSettle();
    await _pilihMentor(tester, 'Budi Santoso');
    await tester.enterText(
        find.byKey(const Key('pengajuan-topik')), 'Deploy web ke cloud');
    await tester.enterText(
        find.byKey(const Key('pengajuan-catatan')), 'Pakai Laravel Forge.');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.text('Pengajuan bimbingan berhasil dikirim.'), findsOneWidget);
    expect(find.text('Deploy web ke cloud'), findsOneWidget);
    final baru = DataStore.instance.pengajuanMilik(2).first;
    expect(baru.mentorId, 1);
    expect(baru.status, PengajuanBimbingan.statusMenunggu);
  });

  testWidgets('edit pengajuan yang masih menunggu', (tester) async {
    await pumpApp(tester, route: Routes.bimbingan, asEmail: _mhs, size: _big);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Persiapan Hackathon AI'),
        findsOneWidget);
    await _pilihMentor(tester, 'Siti Aminah');
    await tester.enterText(
        find.byKey(const Key('pengajuan-topik')), 'Hackathon: desain UI');
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(
        find.text('Pengajuan bimbingan berhasil diperbarui.'), findsOneWidget);
    expect(find.text('Siti Aminah, S.Ds'), findsNWidgets(2));
    final edit = DataStore.instance.pengajuanMilik(2)
        .firstWhere((p) => p.topik == 'Hackathon: desain UI');
    expect(edit.mentorId, 2);
    expect(edit.id, 2); // tetap data yang sama, bukan baru
  });

  testWidgets('hapus pengajuan lalu BATAL', (tester) async {
    await pumpApp(tester, route: Routes.bimbingan, asEmail: _mhs, size: _big);
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    // .last = tombol di AlertDialog (paling atas), bukan tombol di kartu.
    await tester.tap(find.widgetWithText(TextButton, 'Hapus').last);
    await tester.pumpAndSettle();
    expect(find.text('Persiapan Hackathon AI'), findsNothing);
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();
    expect(find.text('Persiapan Hackathon AI'), findsOneWidget);
  });

  testWidgets('mentor yang sudah dihapus admin ditandai', (tester) async {
    await pumpApp(tester,
        route: Routes.bimbingan,
        asEmail: _mhs,
        size: _big,
        // Data mentor hilang dari server (pengajuannya masih ada).
        arrange: (api) => api.mentor.removeWhere((m) => m['id'] == 3));
    expect(find.text('Mentor sudah tidak tersedia'), findsOneWidget);
    // Form edit minta pilih mentor lagi.
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(find.text('Mentor wajib dipilih.'), findsOneWidget);
  });

  testWidgets('belum ada mentor sama sekali', (tester) async {
    await pumpApp(tester,
        route: Routes.bimbingan,
        asEmail: _mhs,
        size: _big,
        arrange: (api) => api.mentor.clear());
    await tester.tap(find.byKey(const Key('pengajuan-add')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada mentor'), findsOneWidget);
    final kirim = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Kirim'));
    expect(kirim.onPressed, isNull);
  });

  testWidgets('belum ada pengajuan', (tester) async {
    await pumpApp(tester,
        route: Routes.bimbingan,
        asEmail: _mhs,
        arrange: (api) => api.bimbingan.removeWhere((b) => b['user_id'] == 2));
    expect(find.textContaining('Belum ada pengajuan'), findsOneWidget);
  });
}
