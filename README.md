# LOMBIFY

Aplikasi Flutter untuk mencari lomba, membentuk tim lomba (Team Matching), mengajukan bimbingan ke mentor, dan mengelola data lomba, mentor, mahasiswa, serta pengumuman.
Tugas besar mata kuliah DPBB (Assessment 3).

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

Halaman **Cari Rekan Tim** mengambil 30 data mahasiswa dari `https://dummyjson.com/users` pakai package `http` (GET).
Selama data dimuat muncul indikator loading. Kalau gagal (misalnya internet mati), muncul pesan error, tombol Coba Lagi, dan SnackBar.

## Akun Demo

| Role | Email | Password |
|---|---|---|
| Admin | admin@lombify.com | 12345678 |
| Mahasiswa | mahasiswa@lombify.com | 12345678 |
| Mahasiswa | siti@lombify.com | 12345678 |
| Mentor (Rizky Pratama) | mentor@lombify.com | 12345678 |

Mahasiswa yang ditambah admin lewat Manajemen Mahasiswa juga bisa langsung login pakai password `12345678`.
Semua data disimpan di memori, jadi balik ke data awal lagi tiap aplikasi dibuka ulang.

## Cara Menjalankan

```
flutter pub get
flutter run -d chrome
```

## Struktur Folder

- `lib/models/` — model data (Lomba, Mentor, Team, AppUser, Rekan, Notifikasi, PengajuanBimbingan)
- `lib/screens/` — halaman aplikasi
- `lib/widgets/` — widget kartu, sidebar, dan dialog form
- `lib/utils/` — tema, nama route, validator, dialog konfirmasi, format tanggal
- `lib/services/` — penyimpanan data (List dan Map) dan koneksi REST API (`rekan_service.dart`)
- `test/` — pengujian otomatis
- `docs/checklist-syarat.md` — peta kriteria Assessment 3 ke lokasi kode
- `docs/checklist-tubes-dpbb.md` — peta syarat tugas besar DPBB ke lokasi kode
