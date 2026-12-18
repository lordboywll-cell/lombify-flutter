# Checklist Syarat Tugas Besar DPBB — LOMBIFY Flutter

Peta syarat tugas besar DPBB ke lokasi kodenya, buat ditunjukkan pas presentasi.
Format lokasi: `file:baris`.

## Aturan kelompok

| Aturan | Status |
|---|---|
| 1. Kelompok didaftarkan ke dosen (nama, NIM, ketua, judul studi kasus) paling lambat akhir minggu ke-12 | Dikerjakan kelompok sendiri ke dosen, bukan di kode |
| 2. Tiap anggota pegang minimal satu fitur/halaman, ditulis di tabel pembagian tugas README. Revisi dosen: tiap orang pegang 2 CRUD | Tabel "Anggota Kelompok dan Pembagian Tugas" di README.md. Rincian 6 CRUD ada di bagian "Revisi: 2 CRUD per orang" di bawah |
| 3. Peran (ketua/integrator, UI & layout, koneksi HTTP & model data, penguji & dokumentasi) | Kolom "Peran" di tabel README.md |
| 4. Kode di satu repositori Git, dosen jadi collaborator atau repo publik | Dikerjakan kelompok sendiri di GitHub/GitLab |

## Syarat aplikasi

Aplikasi punya 16 halaman (named route) di lib/main.dart:24-41: Splash, Login, Beranda, Detail Lomba, Team Matching, Form Tim, Cari Rekan Tim, Detail Rekan, Bimbingan Mentor, Notifikasi (mahasiswa), Dashboard Admin, Manajemen Lomba, Manajemen Mentor, Manajemen Mahasiswa, Notifikasi & Pengumuman (admin), Pengajuan Masuk (mentor).

| Syarat | Bukti |
|---|---|
| 1. ListView & GridView, data min. 20 item dari API | Halaman Cari Rekan Tim (lib/screens/rekan_screen.dart): tab Daftar pakai `ListView.separated` (:157), tab Galeri pakai `GridView.builder` (:165). Datanya 30 mahasiswa dari API, `fetchRekan({int limit = 30})` di lib/services/rekan_service.dart:24. Halaman lain juga pakai `ListView.builder` / `GridView.builder` lewat lib/widgets/responsive_list.dart:41 dan :52 |
| 2. HTTP (REST API) | **API Laravel tubes PABW (wajib):** login `POST /api/login` di lib/services/auth_http.dart:56, token disimpan di `flutter_secure_storage` dengan key `access_token` (:16), dicek lagi lewat `GET /api/me` (:31), logout `POST /api/logout` (:91). Semua request lain kirim header `Authorization: Bearer <token>` (lib/services/api_helper.dart:49-54), JSON `data` dibaca `bacaData`/`bacaList` (:60, :89) lalu jadi objek lewat `fromJson` di tiap model. 401 dilempar sebagai `UnauthorizedException` (:21). Satu service per CRUD: lib/services/lomba_http.dart, notifikasi_http.dart, mentor_http.dart, mahasiswa_http.dart, team_http.dart, bimbingan_http.dart. Loading + error tiap halaman CRUD lewat custom widget `ApiLoader` (lib/widgets/api_loader.dart:11): `CircularProgressIndicator` + "Mengambil data dari server..." (:44-46), gagal muncul pesan + tombol Coba Lagi (:105) atau Login Lagi kalau token habis (:100). Error aksi simpan/hapus muncul di SnackBar `tampilkanErrorApi` (lib/utils/api_feedback.dart:13). **API publik:** Request GET `_client.get(url)` di lib/services/rekan_service.dart:30 ke `https://dummyjson.com/users`. JSON diubah jadi objek pakai `jsonDecode` (:34) dan `Rekan.fromJson` (lib/models/rekan.dart:30). Loading: `CircularProgressIndicator` + teks "Mengambil data dari server..." (lib/screens/rekan_screen.dart:125-127). Gagal: pesan error + tombol Coba Lagi (:47, :145-148) dan SnackBar (:51-54) |
| 3. Widget dasar + min. 2 custom widget dipakai ulang | Scaffold + AppBar (lib/widgets/app_shell.dart:117-119, lib/screens/rekan_detail_screen.dart:29-31), Card (lib/widgets/rekan_tile.dart:16, :51), ListTile (lib/widgets/rekan_tile.dart:19, lib/screens/rekan_detail_screen.dart:68), Image.network (lib/widgets/rekan_avatar.dart:42), Text, Icon, ElevatedButton/IconButton (lib/screens/rekan_screen.dart:97-100, :145). Custom widget dipakai ulang: `RekanAvatar` (dipakai di RekanTile lib/widgets/rekan_tile.dart:21, RekanGridCard lib/widgets/rekan_tile.dart:62, dan Detail Rekan lib/screens/rekan_detail_screen.dart:51), `LombaCard`, `ResponsiveList`, `AppShell` (lihat docs/checklist-syarat.md bagian 1) |
| 4. Layout, nggak overflow di HP | Row + Expanded (lib/screens/rekan_screen.dart:83-85), Column (:80), Stack (lib/screens/beranda_screen.dart:94), Padding di banyak widget. Tes overflow: test/layout_overflow_test.dart, test/font_besar_test.dart, dan test/rekan_test.dart (HP 320x568 sampai 844x390, portrait dan landscape, font 1x dan 1,5x) |
| 5. Navigasi + kirim data + menu navigasi | Named route di lib/main.dart:24-41. Kirim data daftar ke detail: `Navigator.pushNamed(..., arguments: rekan)` lib/screens/rekan_screen.dart:60-64, diterima di lib/screens/rekan_detail_screen.dart:26. Data balik: `Navigator.pop(context, rekan)` :21. Menu navigasi: `Drawer` (lib/widgets/app_shell.dart:130) di layar sempit dan `TabBar` (lib/screens/rekan_screen.dart:104) |
| 6. Alert | AlertDialog konfirmasi lewat `showConfirmDialog` (lib/utils/dialogs.dart:7): sebelum hapus tim (lib/screens/team_screen.dart:48), hapus pengumuman (lib/screens/admin_notifikasi_screen.dart:49), hapus mahasiswa (lib/screens/admin_mahasiswa_screen.dart:49), hapus pengajuan bimbingan (lib/screens/bimbingan_screen.dart:52), keluar (lib/widgets/app_shell.dart:46), dan ajak rekan (lib/screens/rekan_detail_screen.dart:15). SnackBar hasil aksi: lib/screens/team_screen.dart:27, ajak rekan lib/screens/rekan_screen.dart:68. SnackBar error jaringan: lib/screens/rekan_screen.dart:51-54 |

## Revisi: 2 CRUD per orang

Semua data CRUD disimpan di database MySQL lewat API Laravel tubes PABW (lihat syarat 2). lib/services/data_store.dart jadi cache: nyimpen hasil GET di `List` (:38-43) dan manggil service HTTP tiap kali tambah/edit/hapus. Polanya sama semua: tambah/edit lewat form, hapus pakai AlertDialog konfirmasi, abis hapus muncul SnackBar dengan tombol BATAL. Data langsung hilang dari layar, tapi `DELETE` baru dikirim ke server kalau SnackBar tertutup tanpa BATAL (`tampilkanHapusDenganBatal` lib/utils/api_feedback.dart:31, `tundaHapus` lib/services/data_store.dart:76). Lomba langsung dihapus setelah konfirmasi.

| CRUD | Endpoint Laravel | Service Flutter |
|---|---|---|
| Lomba | `GET/POST /api/lomba`, `PUT/DELETE /api/lomba/{id}`, kategori dari `GET /api/kategori-lomba` | lib/services/lomba_http.dart |
| Notifikasi | `GET/POST /api/notifikasi`, `PUT/DELETE /api/notifikasi/{id}` | lib/services/notifikasi_http.dart |
| Mentor | `GET/POST /api/mentor`, `PUT/DELETE /api/mentor/{id}` | lib/services/mentor_http.dart |
| Mahasiswa | `GET/POST /api/mahasiswa`, `PUT/DELETE /api/mahasiswa/{id}` | lib/services/mahasiswa_http.dart |
| Team Matching | `GET/POST /api/team`, `PUT/DELETE /api/team/{id}` | lib/services/team_http.dart |
| Pengajuan Bimbingan | `GET/POST /api/bimbingan`, `PUT/DELETE /api/bimbingan/{id}`, status lewat `PUT` | lib/services/bimbingan_http.dart (`ubahStatus` :45) |

| No | CRUD | Pemegang | Halaman | Create / Update | Read | Delete + BATAL |
|---|---|---|---|---|---|---|
| 1 | Manajemen Lomba (admin) | Marcel | lib/screens/admin_lomba_screen.dart | dialog lib/widgets/lomba_form_dialog.dart | daftar lomba + Beranda mahasiswa | `LombaHttp.hapus` lib/services/lomba_http.dart:56 |
| 2 | Notifikasi / pengumuman (admin) | Marcel | lib/screens/admin_notifikasi_screen.dart, sisi mahasiswa lib/screens/notifikasi_screen.dart | dialog lib/widgets/notifikasi_form_dialog.dart | admin lib/screens/admin_notifikasi_screen.dart:107, mahasiswa cuma baca lib/screens/notifikasi_screen.dart:40, isi lengkap di BottomSheet lib/widgets/notifikasi_card.dart:128 | lib/screens/admin_notifikasi_screen.dart:57-68 |
| 3 | Manajemen Mentor (admin) | Angel | lib/screens/admin_mentor_screen.dart | dialog lib/widgets/mentor_form_dialog.dart | daftar mentor + BottomSheet detail | `removeMentor` + `restoreMentor` |
| 4 | Manajemen Mahasiswa (admin) | Angel | lib/screens/admin_mahasiswa_screen.dart | dialog lib/widgets/mahasiswa_form_dialog.dart, NIM wajib angka (lib/utils/validators.dart:22), email nggak boleh kembar (lib/widgets/mahasiswa_form_dialog.dart:43-49). Mahasiswa baru langsung bisa login pakai password 12345678 | lib/screens/admin_mahasiswa_screen.dart:162, detail di BottomSheet :75 | lib/screens/admin_mahasiswa_screen.dart:57-68 (akun admin nggak ikut bisa dihapus) |
| 5 | Team Matching (mahasiswa) | Nevi | lib/screens/team_screen.dart | form lib/screens/team_form_screen.dart | daftar tim | `removeTeam` + `restoreTeam` |
| 6 | Pengajuan Bimbingan ke Mentor (mahasiswa) | Nevi | lib/screens/bimbingan_screen.dart | dialog lib/widgets/pengajuan_form_dialog.dart, mentor dipilih pakai `DropdownButtonFormField` (:94) dari data Manajemen Mentor, catatan wajib diisi (aturan Laravel) | cuma pengajuan milik sendiri, ada status Menunggu / Diterima / Ditolak (lib/models/pengajuan_bimbingan.dart) | lib/screens/bimbingan_screen.dart:59-70. Yang statusnya udah bukan Menunggu nggak bisa diedit/dihapus (lib/screens/bimbingan_screen.dart:155). Status diubah mentor lewat akun mentor (lihat di bawah) |

### Akun mentor (pelengkap CRUD Pengajuan Bimbingan)

Biar status pengajuan bisa berubah, ada role ketiga: mentor. Ini bukan CRUD tambahan, cuma sisi lain dari CRUD 6, jadi Nevi yang jelasin.

- Akun demo `mentor@lombify.com` / `12345678` (dari seeder Laravel) nyambung ke data mentor Siti Aminah lewat kolom `user_id` di tabel mentor. Habis login, Flutter nyari mentor yang `user_id`-nya sama lewat `GET /api/mentor` (`_lengkapiMentor` lib/services/auth_http.dart:114).
- Habis login mentor langsung masuk ke halaman Pengajuan Masuk, menunya beda sendiri (lib/widgets/app_shell.dart).
- Halaman lib/screens/mentor_bimbingan_screen.dart cuma nampilin pengajuan yang ditujukan ke mentor itu (`pengajuanUntukMentor` lib/services/data_store.dart:282). Tombol Terima langsung ngubah status, tombol Tolak pakai AlertDialog dulu.
- Status dikirim ke Laravel lewat `BimbinganHttp.ubahStatus` (lib/services/bimbingan_http.dart:45) dengan nilai `disetujui` / `ditolak`, cuma bisa sekali selama masih Menunggu. Hasilnya langsung kelihatan di halaman Bimbingan Mentor punya mahasiswa.

Tesnya ada di test/admin_notifikasi_test.dart, test/admin_mahasiswa_test.dart, test/bimbingan_test.dart, test/mentor_bimbingan_test.dart, dan test/api_http_test.dart. Tes nggak butuh server asli: request HTTP dijawab server Laravel tiruan pakai `MockClient` (test/fake_laravel.dart). Halaman barunya juga ikut dicek overflow di test/layout_overflow_test.dart dan test/font_besar_test.dart.

## Cara ngecek sendiri

```
flutter analyze
flutter test
```

Buat nyoba ke API Laravel asli: nyalain MySQL di XAMPP, jalanin `php artisan serve` di folder Laravel tubes PABW, terus jalanin aplikasi (cara lengkap di README). Buat nyoba tampilan error: matiin `php artisan serve`, buka halaman CRUD mana aja, nanti muncul pesan gagal + tombol Coba Lagi. Buat Cari Rekan Tim: matiin internet, terus tekan Coba Lagi setelah internet nyala.
