import 'package:flutter/material.dart';

import '../models/rekan.dart';
import '../services/rekan_service.dart';
import '../utils/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/app_shell.dart';
import '../widgets/rekan_tile.dart';

/// Cari Rekan Tim: data mahasiswa diambil dari REST API (GET).
/// Tab Daftar pakai ListView.separated, tab Galeri pakai GridView.builder.
class RekanScreen extends StatefulWidget {
  const RekanScreen({super.key});

  @override
  State<RekanScreen> createState() => _RekanScreenState();
}

class _RekanScreenState extends State<RekanScreen> {
  List<Rekan> _rekan = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await RekanService.instance.fetchRekan();
      if (!mounted) return;
      setState(() {
        _rekan = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _rekan = [];
        _loading = false;
        _error = 'Gagal memuat data rekan. Cek koneksi internet kamu.';
      });
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: const Text('Koneksi ke server gagal.'),
        action: SnackBarAction(label: 'COBA LAGI', onPressed: _muatData),
      ));
    }
  }

  /// Kirim data rekan ke detail, terima balik kalau user menekan Ajak ke Tim.
  Future<void> _bukaDetail(Rekan rekan) async {
    final hasil = await Navigator.pushNamed(
      context,
      Routes.rekanDetail,
      arguments: rekan,
    );
    if (hasil is! Rekan || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text('Ajakan gabung tim untuk ${hasil.namaLengkap} dicatat.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Cari Rekan Tim',
      currentRoute: Routes.rekan,
      body: DefaultTabController(
        length: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _loading
                        ? 'Memuat data...'
                        : _error != null
                            ? 'Data belum termuat'
                            : '${_rekan.length} mahasiswa dari API',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
                IconButton(
                  tooltip: 'Muat ulang',
                  onPressed: _loading ? null : _muatData,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.view_list_rounded), text: 'Daftar'),
                Tab(icon: Icon(Icons.grid_view_rounded), text: 'Galeri'),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(child: _isi()),
          ],
        ),
      ),
    );
  }

  Widget _isi() {
    if (_loading) {
      return const Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Mengambil data dari server...'),
            ],
          ),
        ),
      );
    }
    if (_error != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  size: 48, color: AppColors.danger),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _muatData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    return TabBarView(
      children: [
        ListView.separated(
          itemCount: _rekan.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) => RekanTile(
            rekan: _rekan[index],
            onTap: () => _bukaDetail(_rekan[index]),
          ),
        ),
        GridView.builder(
          itemCount: _rekan.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisExtent: 190,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) => RekanGridCard(
            rekan: _rekan[index],
            onTap: () => _bukaDetail(_rekan[index]),
          ),
        ),
      ],
    );
  }
}
