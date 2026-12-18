import 'package:flutter/material.dart';

import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_lomba_screen.dart';
import 'screens/admin_mahasiswa_screen.dart';
import 'screens/admin_mentor_screen.dart';
import 'screens/admin_notifikasi_screen.dart';
import 'screens/beranda_screen.dart';
import 'screens/bimbingan_screen.dart';
import 'screens/login_screen.dart';
import 'screens/lomba_detail_screen.dart';
import 'screens/mentor_bimbingan_screen.dart';
import 'screens/notifikasi_screen.dart';
import 'screens/rekan_detail_screen.dart';
import 'screens/rekan_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/team_form_screen.dart';
import 'screens/team_screen.dart';
import 'services/data_store.dart';
import 'utils/app_theme.dart';
import 'utils/routes.dart';

/// Semua named route yang didaftarkan di MaterialApp.
final Map<String, WidgetBuilder> appRoutes = {
  Routes.splash: (_) => const SplashScreen(),
  Routes.login: (_) => const LoginScreen(),
  Routes.beranda: (_) => const BerandaScreen(),
  Routes.lombaDetail: (_) => const LombaDetailScreen(),
  Routes.team: (_) => const TeamScreen(),
  Routes.teamForm: (_) => const TeamFormScreen(),
  Routes.rekan: (_) => const RekanScreen(),
  Routes.rekanDetail: (_) => const RekanDetailScreen(),
  Routes.adminDashboard: (_) => const AdminDashboardScreen(),
  Routes.adminLomba: (_) => const AdminLombaScreen(),
  Routes.adminMentor: (_) => const AdminMentorScreen(),
  Routes.adminMahasiswa: (_) => const AdminMahasiswaScreen(),
  Routes.adminNotifikasi: (_) => const AdminNotifikasiScreen(),
  Routes.notifikasi: (_) => const NotifikasiScreen(),
  Routes.bimbingan: (_) => const BimbinganScreen(),
  Routes.mentorBimbingan: (_) => const MentorBimbinganScreen(),
};

void main() => runApp(const LombifyApp());

class LombifyApp extends StatelessWidget {
  const LombifyApp({
    super.key,
    this.initialRoute = Routes.splash,
    this.useGoogleFonts = true,
  });

  final String initialRoute;
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LOMBIFY',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(useGoogleFonts: useGoogleFonts),
      initialRoute: initialRoute,
      routes: appRoutes,
      // Hanya membuka satu route awal (tanpa mencoba '/' lebih dulu).
      // Belum login (mis. halaman web di-refresh) -> diarahkan ke login.
      onGenerateInitialRoutes: (name) {
        final isPublic = name == Routes.splash || name == Routes.login;
        final loggedIn = DataStore.instance.currentUser != null;
        final target = !appRoutes.containsKey(name)
            ? Routes.splash
            : (isPublic || loggedIn ? name : Routes.login);
        return [
          MaterialPageRoute(
            settings: RouteSettings(name: target),
            builder: appRoutes[target]!,
          ),
        ];
      },
    );
  }
}
