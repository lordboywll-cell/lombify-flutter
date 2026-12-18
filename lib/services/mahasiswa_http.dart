import 'dart:convert';

import '../models/app_user.dart';
import 'api_helper.dart';

/// CRUD Manajemen Mahasiswa ke /api/mahasiswa (Angel).
/// Semua endpoint ini wajib token; tambah/ubah/hapus khusus admin.
class MahasiswaHttp {
  static final MahasiswaHttp instance = MahasiswaHttp();

  Future<List<AppUser>> getMahasiswaList() async {
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/mahasiswa'),
        headers: await authHeaders(),
      ),
    );
    return bacaList(response, AppUser.fromJson);
  }

  Future<void> tambah(AppUser mahasiswa) async {
    final response = await ApiClient.kirim(
      ApiClient.client.post(
        ApiClient.uri('/mahasiswa'),
        headers: await authHeaders(),
        body: jsonEncode(mahasiswa.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> ubah(AppUser mahasiswa) async {
    final response = await ApiClient.kirim(
      ApiClient.client.put(
        ApiClient.uri('/mahasiswa/${mahasiswa.id}'),
        headers: await authHeaders(),
        body: jsonEncode(mahasiswa.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> hapus(int id) async {
    final response = await ApiClient.kirim(
      ApiClient.client.delete(
        ApiClient.uri('/mahasiswa/$id'),
        headers: await authHeaders(),
      ),
    );
    bacaData(response);
  }
}
