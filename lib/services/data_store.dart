import '../models/app_user.dart';
import '../models/lomba.dart';
import '../models/mentor.dart';
import '../models/notifikasi.dart';
import '../models/pengajuan_bimbingan.dart';
import '../models/team.dart';

/// Penyimpanan data di memori (pengganti database PABW).
/// Semua data utama disimpan dalam List objek model (struktur data linear).
/// Bila nanti memakai REST API, cukup file ini yang diganti.
class DataStore {
  DataStore._() {
    reset();
  }

  static final DataStore instance = DataStore._();

  /// Semua akun pakai password yang sama, termasuk mahasiswa yang
  /// ditambahkan admin (password default, sama seperti di PABW).
  static const String defaultPassword = '12345678';

  AppUser? currentUser;

  final List<AppUser> _users = [];
  final List<Lomba> _lomba = [];
  final List<Mentor> _mentor = [];
  final List<Team> _team = [];
  final List<Notifikasi> _notifikasi = [];
  final List<PengajuanBimbingan> _pengajuan = [];
  int _nextUserId = 1;
  int _nextLombaId = 1;
  int _nextMentorId = 1;
  int _nextTeamId = 1;
  int _nextNotifikasiId = 1;
  int _nextPengajuanId = 1;

  List<Lomba> get lombaList => _lomba;
  List<Mentor> get mentorList => _mentor;
  List<Team> get teamList => _team;
  List<Notifikasi> get notifikasiList => _notifikasi;

  /// Hanya user ber-role mahasiswa (admin dan mentor tidak ikut dikelola).
  List<AppUser> get mahasiswaList =>
      _users.where((u) => u.isMahasiswa).toList();

  /// Mengembalikan semua data ke data contoh awal (dari seeder PABW).
  void reset() {
    currentUser = null;
    _users
      ..clear()
      ..addAll(const [
        AppUser(
          id: 1,
          name: 'Administrator',
          email: 'admin@lombify.com',
          role: 'admin',
        ),
        AppUser(
          id: 2,
          name: 'Budi Mahasiswa',
          email: 'mahasiswa@lombify.com',
          role: 'mahasiswa',
          nim: '1202230001',
          prodi: 'Sistem Informasi',
        ),
        AppUser(
          id: 3,
          name: 'Siti Mahasiswa',
          email: 'siti@lombify.com',
          role: 'mahasiswa',
          nim: '1202230002',
          prodi: 'Teknik Informatika',
        ),
        // Akun demo mentor, nyambung ke mentor id 3 (Rizky Pratama).
        AppUser(
          id: 4,
          name: 'Rizky Pratama, M.T',
          email: 'mentor@lombify.com',
          role: 'mentor',
          mentorId: 3,
        ),
      ]);
    _lomba
      ..clear()
      ..addAll(const [
        Lomba(
          id: 1,
          namaLomba: 'Lomba Desain UI/UX Nasional',
          kategori: 'Desain',
          deskripsi:
              'Kompetisi desain produk digital dan pengalaman pengguna tingkat nasional.',
        ),
        Lomba(
          id: 2,
          namaLomba: 'Hackathon Web & AI 2026',
          kategori: 'Teknologi',
          deskripsi:
              'Ajang inovasi pembuatan aplikasi berbasis AI dan web modern.',
        ),
        Lomba(
          id: 3,
          namaLomba: 'Cyber Security CTF',
          kategori: 'Teknologi',
          deskripsi:
              'Kompetisi capture the flag untuk menguji kemampuan keamanan siber.',
        ),
        Lomba(
          id: 4,
          namaLomba: 'Business Plan Competition',
          kategori: 'Bisnis',
          deskripsi:
              'Lomba rencana bisnis untuk startup mahasiswa tingkat nasional.',
        ),
      ]);
    _mentor
      ..clear()
      ..addAll(const [
        Mentor(
          id: 1,
          namaMentor: 'Budi Santoso, M.Kom',
          spesialisasi: 'Web Developer & Cloud',
        ),
        Mentor(
          id: 2,
          namaMentor: 'Siti Aminah, S.Ds',
          spesialisasi: 'UI/UX Designer',
        ),
        Mentor(
          id: 3,
          namaMentor: 'Rizky Pratama, M.T',
          spesialisasi: 'Data Science & AI',
        ),
      ]);
    _team
      ..clear()
      ..addAll(const [
        Team(
          id: 1,
          userId: 2,
          ownerName: 'Budi Mahasiswa',
          namaTeam: 'Garuda Tech Dev',
          bidang: 'Web Development',
          kebutuhanSkill: ['Vue.js', 'Tailwind CSS', 'Figma'],
          deskripsi:
              'Mencari rekan frontend engineer & UI designer untuk proyek hackathon pembuatan web AI.',
        ),
        Team(
          id: 2,
          userId: 2,
          ownerName: 'Budi Mahasiswa',
          namaTeam: 'Pixel Prodigy',
          bidang: 'UI/UX Design',
          kebutuhanSkill: ['Figma', 'User Research', 'Prototyping'],
          deskripsi:
              'Tim fokus pada riset UX dan prototyping mobile apps kesehatan mental.',
        ),
        Team(
          id: 3,
          userId: 3,
          ownerName: 'Siti Mahasiswa',
          namaTeam: 'Byte Breakers',
          bidang: 'Cyber Security',
          kebutuhanSkill: ['Linux', 'Networking', 'Python'],
          deskripsi: 'Mencari anggota untuk ikut Cyber Security CTF.',
        ),
      ]);
    _notifikasi
      ..clear()
      ..addAll([
        Notifikasi(
          id: 1,
          judul: 'Maintenance Server',
          isi: 'LOMBIFY tidak bisa diakses Sabtu pukul 22.00 - 24.00 WIB '
              'karena ada perbaikan server.',
          kategori: 'Maintenance',
          tanggal: DateTime(2026, 12, 15),
        ),
        Notifikasi(
          id: 2,
          judul: 'Pendaftaran Hackathon Dibuka',
          isi: 'Pendaftaran Hackathon Web & AI 2026 sudah dibuka. '
              'Segera bentuk tim lewat menu Team Matching.',
          kategori: 'Lomba',
          tanggal: DateTime(2026, 12, 10),
        ),
      ]);
    _pengajuan
      ..clear()
      ..addAll([
        PengajuanBimbingan(
          id: 1,
          userId: 2,
          mentorId: 2,
          topik: 'Review desain UI lomba UI/UX',
          catatan: 'Minta masukan soal alur onboarding aplikasi.',
          tanggal: DateTime(2026, 12, 12),
          status: PengajuanBimbingan.statusDiterima,
        ),
        PengajuanBimbingan(
          id: 2,
          userId: 2,
          mentorId: 3,
          topik: 'Persiapan Hackathon AI',
          catatan: 'Mau diskusi pilihan model dan dataset.',
          tanggal: DateTime(2026, 12, 16),
        ),
      ]);
    _nextUserId = 5;
    _nextLombaId = 5;
    _nextMentorId = 4;
    _nextTeamId = 4;
    _nextNotifikasiId = 3;
    _nextPengajuanId = 3;
  }

  // ---------------- Auth ----------------

  AppUser? login(String email, String password) {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email == normalized && password == defaultPassword) {
        currentUser = user;
        return user;
      }
    }
    return null;
  }

  void logout() {
    currentUser = null;
  }

  // ---------------- Lomba ----------------

  Lomba saveLomba(Lomba lomba) {
    final index = _lomba.indexWhere((l) => l.id == lomba.id);
    if (lomba.id != 0 && index >= 0) {
      _lomba[index] = lomba;
      return lomba;
    }
    final saved = lomba.copyWith(id: _nextLombaId++);
    _lomba.insert(0, saved);
    return saved;
  }

  void removeLomba(int id) => _lomba.removeWhere((l) => l.id == id);

  /// Struktur data non-linear: Map kategori -> List lomba.
  Map<String, List<Lomba>> lombaByKategori() {
    final Map<String, List<Lomba>> result = {};
    for (final lomba in _lomba) {
      result.putIfAbsent(lomba.kategori, () => []).add(lomba);
    }
    return result;
  }

  // ---------------- Mentor ----------------

  /// id 0 = tambah baru. id lama yang sudah dihapus = dikembalikan (BATAL).
  Mentor saveMentor(Mentor mentor) {
    final index = _mentor.indexWhere((m) => m.id == mentor.id);
    if (mentor.id != 0 && index >= 0) {
      _mentor[index] = mentor;
      return mentor;
    }
    if (mentor.id != 0) {
      _mentor.insert(0, mentor);
      return mentor;
    }
    final saved = mentor.copyWith(id: _nextMentorId++);
    _mentor.insert(0, saved);
    return saved;
  }

  /// Mengembalikan posisi + data mentor yang dihapus (untuk tombol BATAL),
  /// atau null bila mentor dengan id itu tidak ada.
  ({int index, Mentor mentor})? removeMentor(int id) {
    final index = _mentor.indexWhere((m) => m.id == id);
    if (index < 0) return null;
    return (index: index, mentor: _mentor.removeAt(index));
  }

  /// Dipakai tombol BATAL. Diabaikan bila mentor sudah ada.
  void restoreMentor(int index, Mentor mentor) {
    if (_mentor.any((m) => m.id == mentor.id)) return;
    _mentor.insert(index.clamp(0, _mentor.length), mentor);
  }

  // ---------------- Team ----------------

  Team saveTeam(Team team) {
    final index = _team.indexWhere((t) => t.id == team.id);
    if (team.id != 0 && index >= 0) {
      _team[index] = team;
      return team;
    }
    final saved = team.copyWith(id: _nextTeamId++);
    _team.insert(0, saved);
    return saved;
  }

  /// Mengembalikan null bila tim dengan id itu tidak ada.
  ({int index, Team team})? removeTeam(int id) {
    final index = _team.indexWhere((t) => t.id == id);
    if (index < 0) return null;
    final team = _team.removeAt(index);
    return (index: index, team: team);
  }

  /// Dipakai tombol BATAL di SnackBar. Diabaikan bila tim sudah ada.
  void restoreTeam(int index, Team team) {
    if (_team.any((t) => t.id == team.id)) return;
    _team.insert(index.clamp(0, _team.length), team);
  }

  // ---------------- Notifikasi (pengumuman admin) ----------------

  /// id 0 = tambah baru, selain itu edit.
  Notifikasi saveNotifikasi(Notifikasi notifikasi) {
    final index = _notifikasi.indexWhere((n) => n.id == notifikasi.id);
    if (notifikasi.id != 0 && index >= 0) {
      _notifikasi[index] = notifikasi;
      return notifikasi;
    }
    final saved = notifikasi.copyWith(id: _nextNotifikasiId++);
    _notifikasi.insert(0, saved);
    return saved;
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

  /// Dipakai validasi form: email nggak boleh sama dengan user lain.
  bool emailDipakai(String email, {int exceptId = 0}) {
    final normalized = email.trim().toLowerCase();
    return _users.any((u) => u.email == normalized && u.id != exceptId);
  }

  AppUser? userById(int id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  /// Simpan mahasiswa baru/edit. Email disimpan huruf kecil supaya
  /// mahasiswa baru langsung bisa login pakai password default.
  AppUser saveMahasiswa(AppUser mahasiswa) {
    final data = mahasiswa.copyWith(
      role: 'mahasiswa',
      email: mahasiswa.email.trim().toLowerCase(),
    );
    final index = _users.indexWhere((u) => u.id == data.id);
    if (data.id != 0 && index >= 0) {
      _users[index] = data;
      // Nama pemilik di kartu tim ikut berubah.
      for (var i = 0; i < _team.length; i++) {
        if (_team[i].userId == data.id) {
          _team[i] = _team[i].copyWith(ownerName: data.name);
        }
      }
      if (currentUser?.id == data.id) currentUser = data;
      return data;
    }
    final saved = data.copyWith(id: _nextUserId++);
    _users.add(saved);
    return saved;
  }

  /// Admin dan mentor tidak bisa dihapus lewat sini.
  ({int index, AppUser mahasiswa})? removeMahasiswa(int id) {
    final index = _users.indexWhere((u) => u.id == id && u.isMahasiswa);
    if (index < 0) return null;
    return (index: index, mahasiswa: _users.removeAt(index));
  }

  void restoreMahasiswa(int index, AppUser mahasiswa) {
    if (_users.any((u) => u.id == mahasiswa.id)) return;
    _users.insert(index.clamp(0, _users.length), mahasiswa);
  }

  // ---------------- Pengajuan bimbingan ----------------

  /// Pengajuan milik satu mahasiswa saja.
  List<PengajuanBimbingan> pengajuanMilik(int userId) =>
      _pengajuan.where((p) => p.userId == userId).toList();

  /// Pengajuan yang masuk ke satu mentor (dipakai halaman akun mentor).
  List<PengajuanBimbingan> pengajuanUntukMentor(int mentorId) =>
      _pengajuan.where((p) => p.mentorId == mentorId).toList();

  /// Mentor menerima/menolak pengajuan. Cuma yang masih Menunggu yang bisa
  /// diubah, hasilnya true kalau berhasil.
  bool ubahStatusPengajuan(int id, String status) {
    final index = _pengajuan.indexWhere((p) => p.id == id);
    if (index < 0 || !_pengajuan[index].bisaDiubah) return false;
    _pengajuan[index] = _pengajuan[index].copyWith(status: status);
    return true;
  }

  Mentor? mentorById(int id) {
    for (final mentor in _mentor) {
      if (mentor.id == id) return mentor;
    }
    return null;
  }

  PengajuanBimbingan savePengajuan(PengajuanBimbingan pengajuan) {
    final index = _pengajuan.indexWhere((p) => p.id == pengajuan.id);
    if (pengajuan.id != 0 && index >= 0) {
      _pengajuan[index] = pengajuan;
      return pengajuan;
    }
    final saved = pengajuan.copyWith(id: _nextPengajuanId++);
    _pengajuan.insert(0, saved);
    return saved;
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
}
