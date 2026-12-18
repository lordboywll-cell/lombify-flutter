import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';
import 'package:lombify_app/widgets/notifikasi_card.dart';

import 'helpers.dart';

const _admin = 'admin@lombify.com';
const _mhs = 'mahasiswa@lombify.com';
const _big = Size(1000, 1600);

Finder _cardButton(String judul, String tooltip) => find.descendant(
      of: find.ancestor(
          of: find.text(judul), matching: find.byType(NotifikasiCard)),
      matching: find.byTooltip(tooltip),
    );

void main() {
  testWidgets('menampilkan 2 pengumuman awal', (tester) async {
    await pumpApp(tester,
        route: Routes.adminNotifikasi, asEmail: _admin, size: _big);
    expect(find.text('Daftar Pengumuman'), findsOneWidget);
    expect(find.byType(NotifikasiCard), findsNWidgets(2));
  });

  testWidgets('buat pengumuman kosong menampilkan validasi', (tester) async {
    await pumpApp(tester,
        route: Routes.adminNotifikasi, asEmail: _admin, size: _big);
    await tester.tap(find.text('Buat Pengumuman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Judul wajib diisi.'), findsOneWidget);
    expect(find.text('Isi pengumuman wajib diisi.'), findsOneWidget);
  });

  testWidgets('buat pengumuman kategori Maintenance', (tester) async {
    await pumpApp(tester,
        route: Routes.adminNotifikasi, asEmail: _admin, size: _big);
    await tester.tap(find.text('Buat Pengumuman'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('notifikasi-judul')), 'Update Aplikasi');
    await tester.enterText(
        find.byKey(const Key('notifikasi-isi')), 'Ada fitur baru minggu ini.');
    await tester.tap(find.byKey(const Key('notifikasi-kategori')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintenance').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman berhasil dikirim ke semua mahasiswa.'),
        findsOneWidget);
    expect(find.text('Update Aplikasi'), findsOneWidget);
    final baru = DataStore.instance.notifikasiList.first;
    expect(baru.judul, 'Update Aplikasi');
    expect(baru.kategori, 'Maintenance');
    // Laravel cuma punya kolom pesan + tipe: judul jadi baris pertama pesan.
    expect(DataStore.instance.notifikasiList.length, 3);
  });

  testWidgets('edit pengumuman', (tester) async {
    await pumpApp(tester,
        route: Routes.adminNotifikasi, asEmail: _admin, size: _big);
    final tanggalAwal = DataStore.instance.notifikasiList.first.tanggal;
    await tester.tap(_cardButton('Maintenance Server', 'Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('notifikasi-judul')), 'Maintenance Diundur');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman berhasil diperbarui.'), findsOneWidget);
    expect(find.text('Maintenance Diundur'), findsOneWidget);
    // Tanggal broadcast nggak berubah waktu diedit.
    expect(DataStore.instance.notifikasiList.first.tanggal, tanggalAwal);
  });

  testWidgets('hapus pengumuman lalu BATAL', (tester) async {
    await pumpApp(tester,
        route: Routes.adminNotifikasi, asEmail: _admin, size: _big);
    final idsAwal =
        DataStore.instance.notifikasiList.map((n) => n.id).toList();
    await tester.tap(_cardButton('Maintenance Server', 'Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Maintenance Server'), findsNothing);
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();
    expect(find.text('Maintenance Server'), findsOneWidget);
    expect(
        DataStore.instance.notifikasiList.map((n) => n.id).toList(), idsAwal);
  });

  testWidgets('tap pengumuman membuka BottomSheet isi lengkap',
      (tester) async {
    await pumpApp(tester,
        route: Routes.adminNotifikasi, asEmail: _admin, size: _big);
    await tester.tap(find.text('Maintenance Server'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);
  });

  group('sisi mahasiswa', () {
    testWidgets('pengumuman dari admin muncul tanpa tombol Edit/Hapus',
        (tester) async {
      await pumpApp(tester, route: Routes.notifikasi, asEmail: _mhs, size: _big);
      expect(find.byType(NotifikasiCard), findsNWidgets(2));
      expect(find.text('2 pengumuman dari admin'), findsOneWidget);
      expect(find.byTooltip('Edit'), findsNothing);
      expect(find.byTooltip('Hapus'), findsNothing);
    });

    testWidgets('pengumuman baru admin langsung kelihatan', (tester) async {
      await pumpApp(tester,
          route: Routes.notifikasi,
          asEmail: _mhs,
          size: _big,
          arrange: (api) =>
              api.tambahNotifikasi('Libur Semester', 'Kampus libur.'));
      expect(find.text('Libur Semester'), findsOneWidget);
    });

    testWidgets('belum ada pengumuman', (tester) async {
      await pumpApp(tester,
          route: Routes.notifikasi,
          asEmail: _mhs,
          arrange: (api) => api.notifikasi.clear());
      expect(find.text('Belum ada pengumuman dari admin.'), findsOneWidget);
    });
  });
}
