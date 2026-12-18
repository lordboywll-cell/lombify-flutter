import 'dart:convert';

import '../models/kategori_lomba.dart';
import '../models/lomba.dart';
import 'api_helper.dart';

/// CRUD Manajemen Lomba ke /api/lomba (Marcel).
/// Pola sama dengan product_http.dart dosen: header Bearer token,
/// data diambil dari list['data'] lalu diubah pakai fromJson.
class LombaHttp {
  static final LombaHttp instance = LombaHttp();

  Future<List<Lomba>> getLombaList() async {
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/lomba'),
        headers: await authHeaders(),
      ),
    );
    return bacaList(response, Lomba.fromJson);
  }

  /// Dipakai dropdown kategori di form lomba dan bidang di form tim.
  Future<List<KategoriLomba>> getKategoriList() async {
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/kategori-lomba'),
        headers: await authHeaders(),
      ),
    );
    return bacaList(response, KategoriLomba.fromJson);
  }

  Future<void> tambah(Lomba lomba) async {
    final response = await ApiClient.kirim(
      ApiClient.client.post(
        ApiClient.uri('/lomba'),
        headers: await authHeaders(),
        body: jsonEncode(lomba.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> ubah(Lomba lomba) async {
    final response = await ApiClient.kirim(
      ApiClient.client.put(
        ApiClient.uri('/lomba/${lomba.id}'),
        headers: await authHeaders(),
        body: jsonEncode(lomba.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> hapus(int id) async {
    final response = await ApiClient.kirim(
      ApiClient.client.delete(
        ApiClient.uri('/lomba/$id'),
        headers: await authHeaders(),
      ),
    );
    bacaData(response);
  }
}
