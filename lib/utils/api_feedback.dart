import 'package:flutter/material.dart';

import '../services/api_helper.dart';
import '../services/data_store.dart';
import 'routes.dart';

/// Pesan error yang ramah untuk ditampilkan dari exception apa pun.
String pesanError(Object error) =>
    error is ApiException ? error.message : 'Terjadi kesalahan, coba lagi.';

/// SnackBar untuk aksi yang gagal (server mati, validasi 422, 403, dst).
/// Kalau 401 (token habis), sesi dihapus dan pengguna dikirim ke login.
void tampilkanErrorApi(BuildContext context, Object error) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(pesanError(error))));
  if (error is UnauthorizedException) keLoginLagi(context);
}

/// Dipakai saat server membalas 401: token dihapus, kembali ke login.
void keLoginLagi(BuildContext context) {
  final navigator = Navigator.of(context);
  DataStore.instance.reset();
  DataStore.instance.logout();
  navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false);
}

/// Hapus dengan tombol BATAL: data sudah hilang dari layar, tapi DELETE baru
/// dikirim ke server setelah SnackBar tertutup tanpa BATAL ditekan.
/// [kembalikan] memasukkan data lagi ke daftar (dan memanggil setState).
void tampilkanHapusDenganBatal(
  BuildContext context, {
  required String pesan,
  required Future<void> Function() hapusDiServer,
  required VoidCallback kembalikan,
}) {
  final store = DataStore.instance;
  final messenger = ScaffoldMessenger.of(context);
  final kunci = Object();
  store.tundaHapus(kunci, hapusDiServer);

  messenger.hideCurrentSnackBar();
  final controller = messenger.showSnackBar(
    SnackBar(
      content: Text(pesan),
      // persist: false supaya SnackBar ber-aksi tetap hilang sendiri.
      persist: false,
      duration: const Duration(seconds: 4),
      action: SnackBarAction(
        label: 'BATAL',
        onPressed: () {
          store.batalHapus(kunci);
          kembalikan();
        },
      ),
    ),
  );

  controller.closed.then((_) async {
    try {
      await store.jalankanHapus(kunci);
    } catch (error) {
      kembalikan();
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus: ${pesanError(error)}')),
      );
    }
  });
}
