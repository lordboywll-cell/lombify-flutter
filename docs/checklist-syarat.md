# Checklist Syarat DPBB Assessment 3 — LOMBIFY Flutter

Tabel ini memetakan tiap kriteria wajib Assessment 3 ke lokasi kodenya, buat ditunjukkan pas presentasi.
Format lokasi: `file:baris`.

## Akun demo

| Role | Email | Password |
|---|---|---|
| Admin | `admin@lombify.com` | `12345678` |
| Mahasiswa | `mahasiswa@lombify.com` | `12345678` |
| Mentor | `mentor@lombify.com` | `12345678` |

## 1. Widget Dasar (Stateless dan Stateful)

| Syarat | Bukti |
|---|---|
| Min. 2 StatelessWidget buatan sendiri (bukan MyApp) | `BerandaScreen` (lib/screens/beranda_screen.dart:12), `LombaDetailScreen` (lib/screens/lomba_detail_screen.dart:9), `AdminDashboardScreen` (lib/screens/admin_dashboard_screen.dart:9), `LombaCard` (lib/widgets/lomba_card.dart:8), `TeamCard` (lib/widgets/team_card.dart:17), `NotifikasiScreen` (lib/screens/notifikasi_screen.dart:11), `NotifikasiCard` (lib/widgets/notifikasi_card.dart:21) |
| Min. 2 StatefulWidget buatan sendiri | `SplashScreen` (lib/screens/splash_screen.dart:11), `LoginScreen` (lib/screens/login_screen.dart:10), `TeamScreen` (lib/screens/team_screen.dart:13), `TeamFormScreen` (lib/screens/team_form_screen.dart:11), `AdminLombaScreen` (lib/screens/admin_lomba_screen.dart:14), `AdminMentorScreen` (lib/screens/admin_mentor_screen.dart:14), `AdminNotifikasiScreen` (lib/screens/admin_notifikasi_screen.dart:15), `AdminMahasiswaScreen` (lib/screens/admin_mahasiswa_screen.dart:15), `BimbinganScreen` (lib/screens/bimbingan_screen.dart:15), `MentorBimbinganScreen` (lib/screens/mentor_bimbingan_screen.dart:15) |
| Min. 1 form TextField + TextEditingController yang datanya dipakai | Login: controller di lib/screens/login_screen.dart:19-20, isinya dipakai buat login di `_submit()` baris 31-35. Form tim: controller di lib/screens/team_form_screen.dart:20-23, isinya dijadiin objek `Team` di `_save()` baris 57-73 |
| Min. 1 perubahan tampilan pakai setState | Tambah/edit tim lib/screens/team_screen.dart:43, hapus tim :58, BATAL :65. Lihat/sembunyikan password lib/screens/login_screen.dart:138 |
| Min. 2 custom widget dipakai ulang di lebih dari satu tempat | `LombaCard` dipakai di lib/screens/beranda_screen.dart:60 dan lib/screens/admin_lomba_screen.dart:98. `ResponsiveList` dipakai di Beranda (lib/screens/beranda_screen.dart:54), Team (lib/screens/team_screen.dart:115), Admin Lomba (lib/screens/admin_lomba_screen.dart:92), Admin Mentor (lib/screens/admin_mentor_screen.dart:158). `AppShell` dipakai di 10 layar (Beranda, Team, Bimbingan, Notifikasi, Dashboard, Admin Lomba, Admin Mentor, Admin Mahasiswa, Admin Notifikasi, Pengajuan Masuk mentor). `PengajuanCard` dipakai di halaman mahasiswa (lib/screens/bimbingan_screen.dart) dan mentor (lib/screens/mentor_bimbingan_screen.dart). `NotifikasiCard` dipakai di sisi admin (lib/screens/admin_notifikasi_screen.dart:113) dan mahasiswa (lib/screens/notifikasi_screen.dart:46). `GradientBackground` dipakai di Splash, Login, Detail Lomba, Form Tim, dan AppShell |

## 2. Layout dan Adaptive Layout

| Syarat | Bukti |
|---|---|
| Kombinasi Row, Column, Stack/Expanded, ListView/GridView | Stack: lib/screens/beranda_screen.dart:94 (lingkaran hiasan di belakang teks sambutan). Row + Expanded: lib/widgets/app_shell.dart:89-104, lib/screens/admin_dashboard_screen.dart:93-99. ListView.builder lib/widgets/responsive_list.dart:41, GridView.builder :52 |
| Tampilan beda layar sempit dan lebar (LayoutBuilder / MediaQuery) | `LayoutBuilder` lib/widgets/app_shell.dart:79-81: di bawah 600 px pakai AppBar + Drawer, 600 px ke atas pakai sidebar tetap (dua panel). `MediaQuery` lib/widgets/responsive_list.dart:30: di bawah 600 px list satu kolom, 600 px ke atas grid. Dashboard juga pakai `LayoutBuilder` (lib/screens/admin_dashboard_screen.dart:82) buat kartu statistik |
| Tidak ada overflow pas landscape | test/layout_overflow_test.dart ngecek semua layar di 360x640, 640x360, 800x360, 1100x700, termasuk data yang panjang banget. test/font_besar_test.dart ngecek lagi dengan font HP diperbesar 1,3x dan 1,5x di 320x568, 360x640, 600x800, 640x360, 780x360, 844x390. Header Admin Lomba dan Admin Mentor pakai `Wrap` (lib/screens/admin_lomba_screen.dart:67, lib/screens/admin_mentor_screen.dart:133), jadi kalau nggak muat satu baris tombol "Tambah" turun ke bawah judul, bukan overflow |

## 3. Navigasi

| Syarat | Bukti |
|---|---|
| Min. 4 screen named route di MaterialApp | Map `appRoutes` (16 route) di lib/main.dart:24-41, dipasang lewat `routes: appRoutes` baris 62. Nama route ada di lib/utils/routes.dart |
| Kirim data ke screen tujuan (konstruktor / arguments) | `arguments: lomba` lib/screens/beranda_screen.dart:62-66, diterima di lib/screens/lomba_detail_screen.dart:14. Edit tim: `arguments: team` lib/screens/team_screen.dart:37-41, diterima di lib/screens/team_form_screen.dart:32 |
| Terima data balik pakai `Navigator.pop(context, data)` | lib/screens/team_form_screen.dart:73 ngirim objek `Team`, diterima di lib/screens/team_screen.dart:37-43 |
| `pushReplacementNamed` buat alur yang nggak boleh balik | Splash ke Login lib/screens/splash_screen.dart:25. Login ke Dashboard/Beranda/halaman mentor lib/screens/login_screen.dart:42-47. Pindah menu sidebar lib/widgets/app_shell.dart:180. Logout pakai `pushNamedAndRemoveUntil` (lib/widgets/app_shell.dart:55) biar semua halaman lama kebuang |

## 4. Alert dan Pemberitahuan

| Syarat | Bukti |
|---|---|
| SnackBar min. 2 kejadian, salah satunya ada aksi | Simpan tim lib/screens/team_screen.dart:44. Hapus tim dengan aksi **BATAL** :59-68. Simpan/hapus lomba lib/screens/admin_lomba_screen.dart:37, :51. Hapus mentor dengan BATAL lib/screens/admin_mentor_screen.dart:59-69. Hapus pengumuman, mahasiswa, dan pengajuan bimbingan juga pakai BATAL (lib/screens/admin_notifikasi_screen.dart:60, lib/screens/admin_mahasiswa_screen.dart:60, lib/screens/bimbingan_screen.dart:62) |
| AlertDialog buat konfirmasi aksi penting | `showConfirmDialog` lib/utils/dialogs.dart:7, dipakai pas hapus tim (lib/screens/team_screen.dart:48), hapus lomba (lib/screens/admin_lomba_screen.dart:43), hapus mentor (lib/screens/admin_mentor_screen.dart:49), hapus pengumuman (lib/screens/admin_notifikasi_screen.dart:49), hapus mahasiswa (lib/screens/admin_mahasiswa_screen.dart:49), hapus pengajuan bimbingan (lib/screens/bimbingan_screen.dart:52), mentor nolak pengajuan (lib/screens/mentor_bimbingan_screen.dart:40), dan logout (lib/widgets/app_shell.dart:46) |
| Min. 1 BottomSheet | Detail singkat mentor pakai `showModalBottomSheet`, lib/screens/admin_mentor_screen.dart:74 (muncul pas kartu mentor di-tap). Detail mahasiswa lib/screens/admin_mahasiswa_screen.dart:75, isi lengkap pengumuman lib/widgets/notifikasi_card.dart:130 |
| Validasi input, pesan jelas kalau kosong / nggak valid | lib/utils/validators.dart: `validateRequired` (:2), `validateEmail` (:9, cek kosong + format email), `validatePassword` (:16). Dipakai di login (lib/screens/login_screen.dart:121, :141), form tim (lib/screens/team_form_screen.dart:108, :117, :127, :135), form lomba (lib/widgets/lomba_form_dialog.dart:71, :81), form mentor (lib/widgets/mentor_form_dialog.dart:64, :74), form pengumuman (lib/widgets/notifikasi_form_dialog.dart:74, :98), form mahasiswa (lib/widgets/mahasiswa_form_dialog.dart:83, :91, :102, :112; `validateNim` lib/utils/validators.dart:22 ngecek NIM cuma angka, email dicek nggak boleh kembar), form pengajuan bimbingan (lib/widgets/pengajuan_form_dialog.dart:110, :120) |

## 5. Ekspresi, Modularitas, dan Struktur Data

| Syarat | Bukti |
|---|---|
| Operator perbandingan / logika | `team.userId == userId` lib/screens/team_screen.dart:122. `!ok \|\| !mounted` lib/screens/team_screen.dart:54. `constraints.maxWidth >= 600` lib/widgets/app_shell.dart:81 |
| Ekspresi kondisional (`? :` atau `if` di list widget) | `? :` di lib/screens/team_screen.dart:44 dan lib/screens/login_screen.dart:42-47. `if` di dalam list widget: lib/screens/beranda_screen.dart:37, lib/screens/login_screen.dart:95 |
| Interpolasi string | `'${entry.key} (${entry.value.length})'` lib/screens/beranda_screen.dart:46, `'${teams.length} tim tersedia'` lib/screens/team_screen.dart:99, `'Kategori: ${lomba.kategori}'` lib/screens/lomba_detail_screen.dart:49 |
| Modular (models/, screens/, widgets/, utils/) | lib/models, lib/screens, lib/widgets, lib/utils, ditambah lib/services buat penyimpanan data. lib/main.dart cuma isi daftar route dan MaterialApp |
| Struktur data linear | `List<Lomba>`, `List<Mentor>`, `List<Team>`, `List<Notifikasi>`, `List<AppUser>`, `List<PengajuanBimbingan>` di lib/services/data_store.dart:38-43, diisi dari API Laravel. Ditampilkan pakai `ListView.builder` / `GridView.builder` (lib/widgets/responsive_list.dart). Hapus sementara di layar: `removeAt` lib/services/data_store.dart:153, :186, :212, :258, :307, dibalikin ke indeks semula kalau BATAL |
| Struktur data non-linear | `Map<String, List<Lomba>> lombaByKategori()` lib/services/data_store.dart:126, dipakai di Beranda buat ngelompokkin lomba per kategori (lib/screens/beranda_screen.dart:17, :42). Objek `Team` juga punya list di dalamnya: `List<String> kebutuhanSkill` lib/models/team.dart:19 |

## Buat tanya jawab

**Linear vs non-linear**
- **Linear (`List<Team>`)**: data dijejer satu-satu dan diakses lewat indeks (`teamList[0]`, `teamList[1]`, dst). Pas tim dihapus terus BATAL, tim balik lagi ke indeks yang sama lewat `restoreTeam(index, team)` (lib/services/data_store.dart:189).
- **Non-linear (`Map<String, List<Lomba>>`)**: data dikelompokkan pasangan **kunci → nilai**. Kuncinya kategori (misal `'Teknologi'`), nilainya list lomba di kategori itu. Diaksesnya lewat kunci (`map['Teknologi']`), bukan indeks. Bentuknya bersarang karena tiap nilainya list lagi.

**Kenapa pakai TextFormField, bukan TextField?**
`TextFormField` itu `TextField` yang dibungkus `FormField`, jadi tetap pakai `TextEditingController` dan nambah `validator` buat pesan error. Dengan `Form` + `_formKey.currentState!.validate()` semua field bisa dicek sekaligus pas tombol simpan ditekan.

## Cara ngecek sendiri

```
flutter analyze
flutter test
```
