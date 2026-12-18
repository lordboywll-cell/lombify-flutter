import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_http.dart';
import '../utils/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/gradient_background.dart';

/// Splash screen: setelah 1,5 detik cek token (AuthService.isUserLoggedIn).
/// Token masih berlaku -> langsung ke halaman sesuai role, kalau tidak ke
/// login. Pakai pushReplacementNamed supaya back tidak kembali ke splash.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/// Halaman pertama setelah login sesuai role.
String halamanAwal(AppUser user) => user.isAdmin
    ? Routes.adminDashboard
    : user.isMentor
    ? Routes.mentorBimbingan
    : Routes.beranda;

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), _lanjut);
  }

  Future<void> _lanjut() async {
    final auth = AuthService.instance;
    final masuk = await auth.isUserLoggedIn();
    if (!mounted) return;
    final user = auth.currentUser;
    Navigator.pushReplacementNamed(
      context,
      masuk && user != null ? halamanAwal(user) : Routes.login,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: GradientBackground(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
                SizedBox(height: 12),
                Text(
                  'LOMBIFY.',
                  style: TextStyle(
                    color: AppColors.darkPurple,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Temukan lomba, bentuk tim, dapatkan mentor',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
                SizedBox(height: 24),
                CircularProgressIndicator(color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
