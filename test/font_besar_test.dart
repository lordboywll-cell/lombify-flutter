import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/utils/routes.dart';

import 'helpers.dart';

// Font HP diperbesar (pengaturan aksesibilitas) di layar sempit, tepat
// di breakpoint 600 px, dan di beberapa ukuran HP landscape.
const _admin = 'admin@lombify.com';
const _mhs = 'mahasiswa@lombify.com';
const _mentor = 'mentor@lombify.com';

const _sizes = <String, Size>{
  'HP kecil portrait 320x568': Size(320, 568),
  'HP portrait 360x640': Size(360, 640),
  'breakpoint 600x800': Size(600, 800),
  'HP landscape 640x360': Size(640, 360),
  'HP landscape 780x360': Size(780, 360),
  'HP landscape 844x390': Size(844, 390),
};

const _screens = <String, String?>{
  Routes.login: null,
  Routes.beranda: _mhs,
  Routes.team: _mhs,
  Routes.teamForm: _mhs,
  Routes.adminDashboard: _admin,
  Routes.adminLomba: _admin,
  Routes.adminMentor: _admin,
  Routes.adminMahasiswa: _admin,
  Routes.adminNotifikasi: _admin,
  Routes.notifikasi: _mhs,
  Routes.bimbingan: _mhs,
  Routes.mentorBimbingan: _mentor,
};

void main() {
  for (final scale in [1.3, 1.5]) {
    for (final size in _sizes.entries) {
      for (final screen in _screens.entries) {
        testWidgets('font ${scale}x tanpa overflow: ${screen.key} @ ${size.key}',
            (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpApp(
            tester,
            route: screen.key,
            asEmail: screen.value,
            size: size.value,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
