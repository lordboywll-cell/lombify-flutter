import '../models/app_user.dart';
import '../models/kategori_lomba.dart';
import '../models/lomba.dart';
import '../models/mentor.dart';
import '../models/notifikasi.dart';
import '../models/pengajuan_bimbingan.dart';
import '../models/team.dart';
import 'auth_http.dart';
import 'bimbingan_http.dart';
import 'lomba_http.dart';
import 'mahasiswa_http.dart';
import 'mentor_http.dart';
import 'notifikasi_http.dart';
import 'team_http.dart';

/// Penghubung layar dengan REST API Laravel.
/// Data diambil lewat service HTTP per fitur (lomba_http.dart, dst.),
/// lalu disimpan sementara di List supaya bisa ditampilkan layar.
/// Setiap tambah/ubah dikirim ke server, lalu daftar dimuat ulang.
class DataStore {
  DataStore._();

  static final DataStore instance = DataStore._();

  /// Password bawaan akun mahasiswa baru (diatur server Laravel).
  static const String defaultPassword = '12345678';

  AppUser? get currentUser => AuthService.instance.currentUser;

  List<Lomba> _lomba = [];
  List<KategoriLomba> _kategori = [];
  List<Mentor> _mentor = [];
  List<Team> _team = [];
  List<Notifikasi> _notifikasi = [];
  List<AppUser> _mahasiswa = [];
  List<PengajuanBimbingan> _pengajuan = [];

  List<Lomba> get lombaList => _lomba;
  List<KategoriLomba> get kategoriList => _kategori;
  List<Mentor> get mentorList => _mentor;
  List<Team> get teamList => _team;
  List<Notifikasi> get notifikasiList => _notifikasi;
  List<AppUser> get mahasiswaList => _mahasiswa;

  /// Hapus yang masih bisa dibatalkan lewat tombol BATAL di SnackBar.
  final Map<Object, Future<void> Function()> _hapusTertunda = {};

  /// Mengosongkan data yang tersimpan (dipakai saat logout dan di test).
  void reset() {
    _lomba = [];
    _kategori = [];
    _mentor = [];
    _team = [];
    _notifikasi = [];
    _mahasiswa = [];
    _pengajuan = [];
    _hapusTertunda.clear();
  }

  // ---------------- Auth ----------------

  Future<AppUser?> login(String email, String password) async {
    reset();
    return AuthService.instance.login(email, password);
  }

  /// Hapus yang masih tertunda dikirim dulu, baru token dihapus.
  Future<void> logout() async {
    await jalankanSemuaHapusTertunda();
    reset();
    await AuthService.instance.logout();
  }

  // ---------------- Hapus dengan BATAL ----------------

  void tundaHapus(Object kunci, Future<void> Function() hapusDiServer) {
    _hapusTertunda[kunci] = hapusDiServer;
  }

  void batalHapus(Object kunci) => _hapusTertunda.remove(kunci);

  Future<void> jalankanHapus(Object kunci) async {
    final hapus = _hapusTertunda.remove(kunci);
    if (hapus != null) await hapus();
  }

  Future<void> jalankanSemuaHapusTertunda() async {
    for (final kunci in _hapusTertunda.keys.toList()) {
      try {
        await jalankanHapus(kunci);
      } catch (_) {
        // Gagal saat logout diabaikan; data tetap ada di server.
      }
    }
  }

  // ---------------- Lomba + kategori ----------------

  Future<void> muatLomba() async {
    _lomba = await LombaHttp.instance.getLombaList();
  }

  Future<void> muatKategori() async {
    _kategori = await LombaHttp.instance.getKategoriList();
  }

  Future<void> muatLombaDanKategori() async {
    await Future.wait([muatLomba(), muatKategori()]);
  }

  Future<void> saveLomba(Lomba lomba) async {
    if (lomba.id == 0) {
      await LombaHttp.instance.tambah(lomba);
    } else {
      await LombaHttp.instance.ubah(lomba);
    }
    await muatLomba();
  }

  Future<void> removeLomba(int id) async {
    await LombaHttp.instance.hapus(id);
    await muatLomba();
  }

  /// Struktur data non-linear: Map kategori -> List lomba.
  Map<String, List<Lomba>> lombaByKategori() {
    final Map<String, List<Lomba>> result = {};
    for (final lomba in _lomba) {
      result.putIfAbsent(lomba.kategori, () => []).add(lomba);
    }
    return result;
  }

  // ---------------- Mentor ----------------

  Future<void> muatMentor() async {
    _mentor = await MentorHttp.instance.getMentorList();
  }

  Future<void> saveMentor(Mentor mentor) async {
    if (mentor.id == 0) {
      await MentorHttp.instance.tambah(mentor);
    } else {
      await MentorHttp.instance.ubah(mentor);
    }
    await muatMentor();
  }

  /// Hapus dari daftar di layar dulu (bisa di-BATAL), kirim ke server nanti.
  ({int index, Mentor mentor})? removeMentor(int id) {
    final index = _mentor.indexWhere((m) => m.id == id);
    if (index < 0) return null;
    return (index: index, mentor: _mentor.removeAt(index));
  }

  void restoreMentor(int index, Mentor mentor) {
    if (_mentor.any((m) => m.id == mentor.id)) return;
    _mentor.insert(index.clamp(0, _mentor.length), mentor);
  }

  Mentor? mentorById(int id) {
    for (final mentor in _mentor) {
      if (mentor.id == id) return mentor;
    }
    return null;
  }

  // ---------------- Team ----------------

  Future<void> muatTeam() async {
    _team = await TeamHttp.instance.getTeamList();
  }

  Future<void> saveTeam(Team team) async {
    if (team.id == 0) {
      await TeamHttp.instance.tambah(team);
    } else {
      await TeamHttp.instance.ubah(team);
    }
    await muatTeam();
  }

  ({int index, Team team})? removeTeam(int id) {
    final index = _team.indexWhere((t) => t.id == id);
    if (index < 0) return null;
    return (index: index, team: _team.removeAt(index));
  }

  void restoreTeam(int index, Team team) {
    if (_team.any((t) => t.id == team.id)) return;
    _team.insert(index.clamp(0, _team.length), team);
  }

  // ---------------- Notifikasi (pengumuman admin) ----------------

  Future<void> muatNotifikasi() async {
    _notifikasi = await NotifikasiHttp.instance.getNotifikasiList();
  }

  Future<void> saveNotifikasi(Notifikasi notifikasi) async {
    if (notifikasi.id == 0) {
      await NotifikasiHttp.instance.tambah(notifikasi);
    } else {
      await NotifikasiHttp.instance.ubah(notifikasi);
    }
    await muatNotifikasi();
  }

  ({int index, Notifikasi notifikasi})? removeNotifikasi(int id) {
    final index = _notifikasi.indexWhere((n) => n.id == id);
    if (index < 0) return null;
    return (index: index, notifikasi: _notifikasi.removeAt(index));
  }

  void restoreNotifikasi(int index, Notifikasi notifikasi) {
    if (_notifikasi.any((n) => n.id == notifikasi.id)) return;
    _notifikasi.insert(index.clamp(0, _notifikasi.length), notifikasi);
  }

  // ---------------- Mahasiswa (data user) ----------------

  Future<void> muatMahasiswa() async {
    _mahasiswa = await MahasiswaHttp.instance.getMahasiswaList();
  }

  /// Validasi form: email nggak boleh sama dengan mahasiswa lain.
  /// Email admin/mentor tetap dicek server (balasan 422).
  bool emailDipakai(String email, {int exceptId = 0}) {
    final normalized = email.trim().toLowerCase();
    return _mahasiswa.any(
      (u) => u.email.toLowerCase() == normalized && u.id != exceptId,
    );
  }

  AppUser? userById(int id) {
    for (final user in _mahasiswa) {
      if (user.id == id) return user;
    }
    return null;
  }

  Future<void> saveMahasiswa(AppUser mahasiswa) async {
    final data = mahasiswa.copyWith(
      role: 'mahasiswa',
      email: mahasiswa.email.trim().toLowerCase(),
    );
    if (data.id == 0) {
      await MahasiswaHttp.instance.tambah(data);
    } else {
      await MahasiswaHttp.instance.ubah(data);
    }
    await muatMahasiswa();
  }

  ({int index, AppUser mahasiswa})? removeMahasiswa(int id) {
    final index = _mahasiswa.indexWhere((u) => u.id == id);
    if (index < 0) return null;
    return (index: index, mahasiswa: _mahasiswa.removeAt(index));
  }

  void restoreMahasiswa(int index, AppUser mahasiswa) {
    if (_mahasiswa.any((u) => u.id == mahasiswa.id)) return;
    _mahasiswa.insert(index.clamp(0, _mahasiswa.length), mahasiswa);
  }

  // ---------------- Pengajuan bimbingan ----------------

  /// Mahasiswa menerima pengajuannya sendiri, mentor menerima semua.
  Future<void> muatPengajuan() async {
    _pengajuan = await BimbinganHttp.instance.getPengajuanList();
  }

  Future<void> muatPengajuanDanMentor() async {
    await Future.wait([muatPengajuan(), muatMentor()]);
  }

  /// Pengajuan milik satu mahasiswa saja.
  List<PengajuanBimbingan> pengajuanMilik(int userId) =>
      _pengajuan.where((p) => p.userId == userId).toList();

  /// Pengajuan yang masuk ke satu mentor (dipakai halaman akun mentor).
  List<PengajuanBimbingan> pengajuanUntukMentor(int mentorId) =>
      _pengajuan.where((p) => p.mentorId == mentorId).toList();

  /// Mentor menerima/menolak pengajuan. Cuma yang masih Menunggu yang bisa
  /// diubah, hasilnya true kalau berhasil.
  Future<bool> ubahStatusPengajuan(int id, String status) async {
    final index = _pengajuan.indexWhere((p) => p.id == id);
    if (index < 0 || !_pengajuan[index].bisaDiubah) return false;
    await BimbinganHttp.instance.ubahStatus(id, status);
    await muatPengajuan();
    return true;
  }

  Future<void> savePengajuan(PengajuanBimbingan pengajuan) async {
    if (pengajuan.id == 0) {
      await BimbinganHttp.instance.tambah(pengajuan);
    } else {
      await BimbinganHttp.instance.ubah(pengajuan);
    }
    await muatPengajuan();
  }

  ({int index, PengajuanBimbingan pengajuan})? removePengajuan(int id) {
    final index = _pengajuan.indexWhere((p) => p.id == id);
    if (index < 0) return null;
    return (index: index, pengajuan: _pengajuan.removeAt(index));
  }

  void restorePengajuan(int index, PengajuanBimbingan pengajuan) {
    if (_pengajuan.any((p) => p.id == pengajuan.id)) return;
    _pengajuan.insert(index.clamp(0, _pengajuan.length), pengajuan);
  }

  // ---------------- Dashboard admin ----------------

  Future<void> muatDashboard() async {
    await Future.wait([
      muatLomba(),
      muatMentor(),
      muatTeam(),
      muatMahasiswa(),
      muatNotifikasi(),
    ]);
  }
}
