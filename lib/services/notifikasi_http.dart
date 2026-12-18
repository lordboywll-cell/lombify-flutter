import 'dart:convert';

import '../models/notifikasi.dart';
import 'api_helper.dart';

/// CRUD Notifikasi / pengumuman admin ke /api/notifikasi (Marcel).
/// Mahasiswa cuma memakai getNotifikasiList (baca).
class NotifikasiHttp {
  static final NotifikasiHttp instance = NotifikasiHttp();

  Future<List<Notifikasi>> getNotifikasiList() async {
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/notifikasi'),
        headers: await authHeaders(),
      ),
    );
    return bacaList(response, Notifikasi.fromJson);
  }

  Future<void> tambah(Notifikasi notifikasi) async {
    final response = await ApiClient.kirim(
      ApiClient.client.post(
        ApiClient.uri('/notifikasi'),
        headers: await authHeaders(),
        body: jsonEncode(notifikasi.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> ubah(Notifikasi notifikasi) async {
    final response = await ApiClient.kirim(
      ApiClient.client.put(
        ApiClient.uri('/notifikasi/${notifikasi.id}'),
        headers: await authHeaders(),
        body: jsonEncode(notifikasi.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> hapus(int id) async {
    final response = await ApiClient.kirim(
      ApiClient.client.delete(
        ApiClient.uri('/notifikasi/$id'),
        headers: await authHeaders(),
      ),
    );
    bacaData(response);
  }
}
