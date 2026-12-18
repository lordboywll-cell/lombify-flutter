import 'package:flutter/material.dart';

import '../services/api_helper.dart';
import '../utils/api_feedback.dart';
import '../utils/app_theme.dart';

/// Custom widget pemuat data API yang dipakai ulang di semua halaman CRUD:
/// - selama request berjalan: indikator loading,
/// - kalau gagal: pesan error + tombol Coba Lagi,
/// - kalau berhasil: isi halaman dari [builder].
class ApiLoader extends StatefulWidget {
  const ApiLoader({super.key, required this.muat, required this.builder});

  /// Request GET yang dijalankan saat halaman dibuka.
  final Future<void> Function() muat;
  final WidgetBuilder builder;

  @override
  State<ApiLoader> createState() => _ApiLoaderState();
}

class _ApiLoaderState extends State<ApiLoader> {
  late Future<void> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.muat();
  }

  void _cobaLagi() => setState(() => _future = widget.muat());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(key: Key('api-loading')),
                  SizedBox(height: 12),
                  Text('Mengambil data dari server...'),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return PesanGagal(
            pesan: pesanError(snapshot.error!),
            sesiHabis: snapshot.error is UnauthorizedException,
            onCobaLagi: _cobaLagi,
          );
        }
        return widget.builder(context);
      },
    );
  }
}

/// Tampilan saat data gagal dimuat.
class PesanGagal extends StatelessWidget {
  const PesanGagal({
    super.key,
    required this.pesan,
    required this.onCobaLagi,
    this.sesiHabis = false,
  });

  final String pesan;
  final VoidCallback onCobaLagi;

  /// 401: tombolnya mengarah ke login, bukan Coba Lagi.
  final bool sesiHabis;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              sesiHabis ? Icons.lock_clock_rounded : Icons.wifi_off_rounded,
              size: 48,
              color: AppColors.danger,
            ),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            sesiHabis
                ? ElevatedButton.icon(
                    onPressed: () => keLoginLagi(context),
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Login Lagi'),
                  )
                : ElevatedButton.icon(
                    onPressed: onCobaLagi,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                  ),
          ],
        ),
      ),
    );
  }
}
