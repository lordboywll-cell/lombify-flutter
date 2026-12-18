import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/main.dart';
import 'package:lombify_app/services/data_store.dart';
import 'package:lombify_app/utils/routes.dart';

/// Menjalankan LombifyApp pada ukuran layar tertentu.
Future<void> pumpApp(
  WidgetTester tester, {
  String route = Routes.login,
  String? asEmail,
  Size size = const Size(900, 700),
  bool settle = true,
  void Function(DataStore store)? arrange,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  DataStore.instance.reset();
  if (asEmail != null) {
    DataStore.instance.login(asEmail, '12345678');
  }
  arrange?.call(DataStore.instance);
  await tester.pumpWidget(
    LombifyApp(initialRoute: route, useGoogleFonts: false),
  );
  if (settle) await tester.pumpAndSettle();
}
