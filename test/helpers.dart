import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/main.dart';
import 'package:lombify_app/services/api_helper.dart';
import 'package:lombify_app/services/auth_http.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/services/token_storage.dart';
import 'package:lombify_app/utils/routes.dart';

import 'fake_laravel.dart';

/// Memasang server Laravel tiruan (MockClient) dan sesi kosong.
Future<FakeLaravel> siapkanApi({String? asEmail}) async {
  final api = FakeLaravel();
  ApiClient.client = api.client;
  AuthService.instance.storage = MemoryTokenStorage();
  await AuthService.instance.hapusSesi();
  DataStore.instance.reset();
  if (asEmail != null) {
    final user = await DataStore.instance.login(asEmail, FakeLaravel.password);
    expect(user, isNotNull, reason: 'login $asEmail ke server tiruan gagal');
  }
  return api;
}

/// Menjalankan LombifyApp pada ukuran layar tertentu dengan server tiruan.
/// [arrange] dipakai untuk mengubah data di server sebelum halaman dibuka.
Future<FakeLaravel> pumpApp(
  WidgetTester tester, {
  String route = Routes.login,
  String? asEmail,
  Size size = const Size(900, 700),
  bool settle = true,
  void Function(FakeLaravel api)? arrange,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = await siapkanApi(asEmail: asEmail);
  arrange?.call(api);
  await tester.pumpWidget(
    LombifyApp(initialRoute: route, useGoogleFonts: false),
  );
  if (settle) await tester.pumpAndSettle();
  return api;
}
