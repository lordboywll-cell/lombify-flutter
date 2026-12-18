# LOMBIFY

Aplikasi Flutter untuk mencari lomba, membentuk tim lomba (Team Matching), mengajukan bimbingan ke mentor, dan mengelola data lomba, mentor, mahasiswa, serta pengumuman.
Tugas besar mata kuliah DPBB (Assessment 3).

Judul studi kasus: **LOMBIFY**

Repositori: https://github.com/lordboywll-cell/lombify-flutter

## Fitur

- Login dengan tiga role: admin, mahasiswa, dan mentor.
- Mahasiswa: beranda rekomendasi lomba per kategori, detail lomba, Team Matching (tambah, edit, hapus tim), Cari Rekan Tim (data dari REST API), Bimbingan Mentor (ajukan, edit, batalkan pengajuan ke mentor), dan Notifikasi (baca pengumuman dari admin).
- Admin: dashboard, manajemen lomba, manajemen mentor, manajemen mahasiswa, dan notifikasi (broadcast pengumuman, misalnya info maintenance).
- Mentor: lihat pengajuan bimbingan yang masuk, terus Terima atau Tolak. Statusnya langsung berubah di sisi mahasiswa.
- Tampilan adaptif: layar < 600 px memakai menu Drawer dan list satu kolom, layar >= 600 px memakai sidebar dan grid.

## Anggota Kelompok dan Pembagian Tugas

| Nama | NIM | Peran | Fitur / halaman yang dipegang |
|---|---|---|---|
| Marcel Agustinus Hutahaean | 607012500076 | Ketua / integrator | CRUD Manajemen Lomba (admin), CRUD Notifikasi / pengumuman (admin), Beranda dan Detail Lomba, Login dan Splash |
| Angel Junifa | 607012500014 | Pengembang koneksi HTTP dan model data | CRUD Manajemen Mentor (admin), CRUD Manajemen Mahasiswa (admin), Cari Rekan Tim (REST API, tab Daftar dan Galeri), Detail Rekan |
| Nevi Suryani | 607012500008 | Pengembang UI dan layout, penguji dan penyusun dokumentasi | CRUD Team Matching (daftar, form tim), CRUD Pengajuan Bimbingan ke Mentor (mahasiswa) plus halaman mentor buat Terima/Tolak, Dashboard admin |

Sesuai revisi dosen, tiap anggota pegang 2 CRUD. Rinciannya ada di `docs/checklist-tubes-dpbb.md` bagian "Revisi: 2 CRUD per orang".

## REST API

Aplikasi memakai dua REST API, keduanya lewat package `http`:

1. **API Laravel tubes PABW** (`routes/api.php`, Laravel Sanctum, database MySQL) untuk login dan 6 CRUD.
2. **dummyjson.com** untuk halaman **Cari Rekan Tim** (30 data mahasiswa, ListView.separated + GridView.builder).

Pola koneksi mengikuti contoh dosen (`auth_http.dart` dan `product_http.dart`):

- `lib/services/auth_http.dart`: `AuthService` (ChangeNotifier). `POST /api/login`, token disimpan di `flutter_secure_storage` dengan key `access_token`. `isUserLoggedIn()` dipakai splash (`GET /api/me`), `logout()` memanggil `POST /api/logout`.
- `lib/services/api_helper.dart`: header `Authorization: Bearer <token>`, membaca `data` dari balasan Laravel, 401 jadi `Unauthorized`, 422/403 jadi pesan dari server.
- Satu service per fitur: `lomba_http.dart` dan `notifikasi_http.dart` (Marcel), `mentor_http.dart` dan `mahasiswa_http.dart` (Angel), `team_http.dart` dan `bimbingan_http.dart` (Nevi).

| CRUD | Endpoint Laravel |
|---|---|
| Manajemen Lomba | `GET/POST /api/lomba`, `PUT/DELETE /api/lomba/{id}`, kategori dari `GET /api/kategori-lomba` |
| Notifikasi | `GET/POST /api/notifikasi`, `PUT/DELETE /api/notifikasi/{id}` |
| Manajemen Mentor | `GET/POST /api/mentor`, `PUT/DELETE /api/mentor/{id}` |
| Manajemen Mahasiswa | `GET/POST /api/mahasiswa`, `PUT/DELETE /api/mahasiswa/{id}` (khusus admin) |
| Team Matching | `GET/POST /api/team`, `PUT/DELETE /api/team/{id}` (khusus pemilik tim) |
| Pengajuan Bimbingan | `GET/POST /api/bimbingan`, `PUT/DELETE /api/bimbingan/{id}`, mentor Terima/Tolak lewat `PUT` status |

Setiap halaman menampilkan indikator loading selama data dimuat. Kalau gagal (server mati, internet putus), muncul pesan error dan tombol Coba Lagi; aksi tambah/edit/hapus yang gagal ditampilkan lewat SnackBar.

Catatan: tabel `notifikasi` di Laravel cuma punya kolom `pesan` dan `tipe`, jadi judul pengumuman disimpan sebagai baris pertama `pesan`.

## Akun Demo

| Role | Email | Password |
|---|---|---|
| Admin | admin@lombify.com | 12345678 |
| Mahasiswa | mahasiswa@lombify.com | 12345678 |
| Mahasiswa | siti@lombify.com | 12345678 |
| Mahasiswa | dewi@student.ac.id | 12345678 |
| Mentor | mentor@lombify.com | 12345678 |

Akun di atas berasal dari seeder Laravel tubes PABW. Akun mentor terhubung ke salah satu data mentor lewat kolom `mentor.user_id`, jadi halaman mentor cuma menampilkan pengajuan ke mentor itu.
Mahasiswa yang ditambah admin lewat Manajemen Mahasiswa bisa langsung login pakai password `12345678`.
Data tersimpan di database MySQL lewat API, jadi perubahan dari aplikasi ini juga kelihatan di web PABW.

## Cara Menjalankan

1. Nyalakan **MySQL** di XAMPP Control Panel (database `tubes-pawb`).
2. Jalankan server Laravel tubes PABW:

```
cd C:\xampp\htdocs\tubes-pawb
php artisan serve
```

3. Jalankan aplikasi Flutter:

```
flutter pub get
flutter run -d chrome
```

Alamat API bawaan: `http://127.0.0.1:8000/api` (Chrome/Windows) dan `http://10.0.2.2:8000/api` (emulator Android).
Untuk HP asli, jalankan `php artisan serve --host=0.0.0.0` lalu:

```
flutter run --dart-define=LARAVEL_API_URL=http://IP-LAPTOP:8000/api
```

## Struktur Folder

- `lib/models/` — model data (Lomba, Mentor, Team, AppUser, Rekan, Notifikasi, PengajuanBimbingan)
- `lib/screens/` — halaman aplikasi
- `lib/widgets/` — widget kartu, sidebar, dan dialog form
- `lib/utils/` — tema, nama route, validator, dialog konfirmasi, format tanggal
- `lib/services/` — koneksi REST API: `auth_http.dart` (login + token), service HTTP per fitur, `data_store.dart` (data dari API disimpan di List dan Map untuk ditampilkan), `rekan_service.dart` (dummyjson)
- `test/` — pengujian otomatis; `test/fake_laravel.dart` adalah server Laravel tiruan (MockClient) supaya test jalan tanpa server asli
- `docs/checklist-syarat.md` — peta kriteria Assessment 3 ke lokasi kode
- `docs/checklist-tubes-dpbb.md` — peta syarat tugas besar DPBB ke lokasi kode
