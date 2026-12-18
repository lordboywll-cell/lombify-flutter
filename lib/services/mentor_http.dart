import 'dart:convert';

import '../models/mentor.dart';
import 'api_helper.dart';

/// CRUD Manajemen Mentor ke /api/mentor (Angel).
class MentorHttp {
  static final MentorHttp instance = MentorHttp();

  Future<List<Mentor>> getMentorList() async {
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/mentor'),
        headers: await authHeaders(),
      ),
    );
    return bacaList(response, Mentor.fromJson);
  }

  Future<void> tambah(Mentor mentor) async {
    final response = await ApiClient.kirim(
      ApiClient.client.post(
        ApiClient.uri('/mentor'),
        headers: await authHeaders(),
        body: jsonEncode(mentor.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> ubah(Mentor mentor) async {
    final response = await ApiClient.kirim(
      ApiClient.client.put(
        ApiClient.uri('/mentor/${mentor.id}'),
        headers: await authHeaders(),
        body: jsonEncode(mentor.toJson()),
      ),
    );
    bacaData(response);
  }

  Future<void> hapus(int id) async {
    final response = await ApiClient.kirim(
      ApiClient.client.delete(
        ApiClient.uri('/mentor/$id'),
        headers: await authHeaders(),
      ),
    );
    bacaData(response);
  }
}
