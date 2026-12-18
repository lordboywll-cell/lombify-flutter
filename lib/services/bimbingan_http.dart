import 'dart:convert';

import '../models/pengajuan_bimbingan.dart';
import 'api_helper.dart';

/// CRUD Pengajuan Bimbingan ke /api/bimbingan (Nevi).
/// Mahasiswa: server cuma mengirim pengajuan miliknya sendiri.
/// Mentor: menerima/menolak lewat [ubahStatus].
class BimbinganHttp {
  static final BimbinganHttp instance = BimbinganHttp();

  Future<List<PengajuanBimbingan>> getPengajuanList() async {
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/bimbingan'),
        headers: await authHeaders(),
      ),
    );
    return bacaList(response, PengajuanBimbingan.fromJson);
  }

  Future<void> tambah(PengajuanBimbingan pengajuan) async {
    final response = await ApiClient.kirim(
      ApiClient.client.post(
        ApiClient.uri('/bimbingan'),
        headers: await authHeaders(),
        body: jsonEncode(pengajuan.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> ubah(PengajuanBimbingan pengajuan) async {
    final response = await ApiClient.kirim(
      ApiClient.client.put(
        ApiClient.uri('/bimbingan/${pengajuan.id}'),
        headers: await authHeaders(),
        body: jsonEncode(pengajuan.toJson()),
      ),
    );
    bacaData(response);
  }

  /// Mentor menerima (Diterima) atau menolak (Ditolak) pengajuan.
  Future<void> ubahStatus(int id, String status) async {
    final response = await ApiClient.kirim(
      ApiClient.client.put(
        ApiClient.uri('/bimbingan/$id'),
        headers: await authHeaders(),
        body: jsonEncode({'status': PengajuanBimbingan.statusKeServer(status)}),
      ),
    );
    bacaData(response);
  }

  Future<void> hapus(int id) async {
    final response = await ApiClient.kirim(
      ApiClient.client.delete(
        ApiClient.uri('/bimbingan/$id'),
        headers: await authHeaders(),
      ),
    );
    bacaData(response);
  }
}
