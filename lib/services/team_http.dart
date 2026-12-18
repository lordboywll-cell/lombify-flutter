import 'dart:convert';

import '../models/team.dart';
import 'api_helper.dart';

/// CRUD Team Matching ke /api/team (Nevi).
/// Server cuma mengizinkan pemilik tim (atau admin) mengubah/menghapus.
class TeamHttp {
  static final TeamHttp instance = TeamHttp();

  Future<List<Team>> getTeamList() async {
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/team'),
        headers: await authHeaders(),
      ),
    );
    return bacaList(response, Team.fromJson);
  }

  Future<void> tambah(Team team) async {
    final response = await ApiClient.kirim(
      ApiClient.client.post(
        ApiClient.uri('/team'),
        headers: await authHeaders(),
        body: jsonEncode(team.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> ubah(Team team) async {
    final response = await ApiClient.kirim(
      ApiClient.client.put(
        ApiClient.uri('/team/${team.id}'),
        headers: await authHeaders(),
        body: jsonEncode(team.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> hapus(int id) async {
    final response = await ApiClient.kirim(
      ApiClient.client.delete(
        ApiClient.uri('/team/$id'),
        headers: await authHeaders(),
      ),
    );
    bacaData(response);
  }
}
