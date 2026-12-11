import 'dart:async';

import 'package:flutter/material.dart';

import '../core/config.dart';
import '../data/mock_data.dart';
import '../data/models.dart';
import '../data/picked_photo.dart';
import '../services/api_repository.dart';
import '../services/repository.dart';

// ======================= STATE =======================

class AppState extends ChangeNotifier {
  /// Sumber data. Default: server (ApiRepository). Jika server tidak bisa dihubungi,
  /// `bootstrap()` otomatis pindah ke MockRepository (demo offline).
  AksesKuRepository repo = AppConfig.useMock ? MockRepository() : ApiRepository();

  bool loggedIn = false, isAdmin = false;
  String name = 'Pengguna Demo', email = 'user@aksesku.test';
  ThemeMode themeMode = ThemeMode.system;

  /// true setelah `bootstrap()` selesai (berhasil atau pindah ke demo).
  bool ready = false;

  /// true bila server tidak terjangkau dan aplikasi memakai data demo lokal.
  bool offline = false;
  String? connectionError;

  /// Lokasi pengguna (null = belum diketahui; tidak dikirim ke server).
  double? userLat, userLng;

  /// Pesan galat terakhir saat memuat data akun/admin dari server (null = lancar).
  String? loadError;
  bool _booting = false;

  final Set<int> favorites = {2, 3, 4};
  int verifiedBase = 128;
  AdminStats? stats;
  int _nextId = 130;

  final List<ReportItem> reports = [
    ReportItem(id: 129, facility: 'Ramp', place: 'RSUD Dr. Soetomo', desc: 'Permukaan ramp IGD retak dan licin saat hujan.', date: '25 Nov', by: 'Dimas', status: RStatus.dikirim),
    ReportItem(id: 128, facility: 'Toilet khusus difabel', place: 'Tunjungan Plaza', desc: 'Pintu geser macet, tidak bisa dibuka dari dalam.', date: '12 Nov', by: 'Pengguna Demo', status: RStatus.diteruskan),
    ReportItem(id: 120, facility: 'Guiding block', place: 'Taman Bungkul', desc: 'Ubin pemandu patah di dekat pintu masuk.', date: '2 Nov', by: 'Pengguna Demo', status: RStatus.selesai),
    ReportItem(id: 115, facility: 'Ramp', place: 'RSUD Dr. Soetomo', desc: 'Permukaan ramp retak.', date: '28 Okt', by: 'Pengguna Demo', status: RStatus.ditolak, note: 'Foto kurang jelas. Silakan kirim ulang dengan foto yang lebih terang.'),
    ReportItem(id: 126, facility: 'Lift', place: 'Stasiun Gubeng', desc: 'Lift ke peron 3 berhenti di antara lantai, butuh dicek petugas.', date: '9 Nov', by: 'Pengguna Demo', status: RStatus.diverifikasi),
  ];

  final List<PendingItem> pending = [
    PendingItem(id: 1, placeId: 4, type: 'Ramp', place: 'Kampus Unesa Ketintang', by: 'Rina', date: '20 Nov', desc: 'Ramp di pintu utara gedung, kemiringan landai, ada pegangan di sisi kiri.', cond: Cond.baik),
    PendingItem(id: 2, placeId: 2, type: 'Guiding block', place: 'Taman Bungkul', by: 'Dimas', date: '19 Nov', desc: 'Jalur pemandu sepanjang jalur utama dari gerbang selatan sampai area tengah.', cond: Cond.baik),
    PendingItem(id: 3, placeId: 8, type: 'Pintu lebar', place: 'Perpustakaan C2O', by: 'Sari', date: '18 Nov', desc: 'Pintu masuk utama lebar sekitar 110 cm, tanpa ambang.', cond: Cond.baik),
  ];

  int get openReports => repo.isRemote && stats != null
      ? stats!.openReports
      : reports.where((r) => r.status != RStatus.selesai && r.status != RStatus.ditolak).length;

  /// Jumlah fasilitas terverifikasi (dari server bila tersedia).
  int get verifiedCount => stats?.facilities ?? verifiedBase;

  // ---------- Memulai & sinkron ----------
  /// Dipanggil sekali di layar pembuka: ambil data dari server dan pulihkan sesi.
  Future<void> bootstrap() async {
    if (ready || _booting) return;
    _booting = true;
    try {
      if (repo.isRemote) {
        try {
          final places = await repo.fetchPlaces(lat: userLat, lng: userLng);
          kPlaces
            ..clear()
            ..addAll(places);
          favorites.clear();
          reports.clear();
          pending.clear();
          offline = false;
          connectionError = null;
        } on ApiException catch (e) {
          _goOffline(e.message);
        }
        if (repo.isRemote) {
          final session = await repo.restoreSession();
          if (session != null) {
            _applyUser(session);
            await _loadUserData();
          }
        }
      }
    } finally {
      ready = true;
      _booting = false;
      notifyListeners();
    }
  }

  void _goOffline(String msg) {
    repo = MockRepository();
    offline = true;
    connectionError = msg;
  }

  /// Coba hubungi server lagi (tombol "Coba sambungkan lagi" di layar pembuka).
  Future<void> reconnect() async {
    repo = ApiRepository();
    offline = false;
    ready = false;
    notifyListeners();
    await bootstrap();
  }

  Future<void> reloadPlaces() async {
    if (!repo.isRemote) return;
    try {
      final fresh = await repo.fetchPlaces(lat: userLat, lng: userLng);
      // Perbarui objek yang sudah ada (bukan mengganti), supaya pin terpilih dan layar detail tetap valid.
      final byId = {for (final p in kPlaces) p.id: p};
      final merged = <Place>[];
      for (final f in fresh) {
        final old = byId[f.id];
        if (old != null) {
          old.applyFrom(f);
          merged.add(old);
        } else {
          merged.add(f);
        }
      }
      kPlaces
        ..clear()
        ..addAll(merged);
    } catch (_) {}
  }

  /// Simpan lokasi pengguna lalu muat ulang tempat agar jarak (km) dihitung server dari titik itu.
  Future<void> updateUserLocation(double lat, double lng) async {
    userLat = lat;
    userLng = lng;
    await reloadPlaces();
    notifyListeners();
  }

  Future<void> _loadUserData() async {
    if (!repo.isRemote || !loggedIn) return;
    // Tiap bagian dimuat sendiri-sendiri supaya satu kegagalan tidak menyembunyikan yang lain.
    loadError = null;
    Future<void> safe(String what, Future<void> Function() f) async {
      try {
        await f();
      } catch (e) {
        loadError = 'Gagal memuat $what: ${e is ApiException ? e.message : e}';
      }
    }

    if (isAdmin) {
      await safe('laporan', () async {
        final r = await repo.fetchReports(admin: true);
        reports
          ..clear()
          ..addAll(r);
      });
      await safe('antrean verifikasi', () async {
        final p = await repo.fetchPending();
        pending
          ..clear()
          ..addAll(p);
      });
      await safe('ringkasan', () async => stats = await repo.fetchStats());
    } else {
      await safe('favorit', () async {
        final f = await repo.fetchFavorites();
        favorites
          ..clear()
          ..addAll(f);
      });
      await safe('laporan', () async {
        final r = await repo.fetchReports();
        reports
          ..clear()
          ..addAll(r);
      });
    }
  }

  /// Muat ulang semua data dari server (dipakai setelah aksi admin dan saat login).
  Future<void> refresh() async {
    await reloadPlaces();
    await _loadUserData();
    notifyListeners();
  }

  // ---------- Sesi ----------
  void _applyUser(AuthResult r) {
    loggedIn = true;
    isAdmin = r.isAdmin;
    name = r.name;
    email = r.email;
  }

  Future<void> _afterLogin(AuthResult r) async {
    _applyUser(r);
    if (repo.isRemote) {
      favorites.clear();
      reports.clear();
      pending.clear();
      stats = null;
      await reloadPlaces();
      await _loadUserData();
    }
    notifyListeners();
  }

  /// Masuk. [admin] = true untuk jalur Admin. Melempar [ApiException] jika gagal.
  Future<void> signIn(String mail, String password, {bool admin = false}) async {
    await _afterLogin(await repo.login(mail, password, admin: admin));
  }

  /// Daftar akun baru (selalu akun pengguna), langsung masuk.
  Future<void> register(String userName, String mail, String password) async {
    await _afterLogin(await repo.register(userName, mail, password));
  }

  void guest() {
    loggedIn = false;
    isAdmin = false;
    if (repo.isRemote) {
      unawaited(repo.logout());
      favorites.clear();
      reports.clear();
      pending.clear();
      stats = null;
    }
    notifyListeners();
  }

  void logout() => guest();

  void setTheme(ThemeMode m) {
    themeMode = m;
    notifyListeners();
  }

  int newId() => _nextId++;

  // ---------- Favorit ----------
  /// Mengembalikan false jika gagal disimpan ke server (tampilan dikembalikan).
  Future<bool> toggleFav(int id) async {
    final now = !favorites.contains(id);
    now ? favorites.add(id) : favorites.remove(id);
    notifyListeners();
    try {
      final server = await repo.toggleFavorite(id, now);
      if (server != now) {
        server ? favorites.add(id) : favorites.remove(id);
        notifyListeners();
      }
      return true;
    } catch (_) {
      now ? favorites.remove(id) : favorites.add(id);
      notifyListeners();
      return false;
    }
  }

  // ---------- Laporan ----------
  /// Laporan milik pengguna yang sedang masuk.
  List<ReportItem> get myReports =>
      repo.isRemote ? List.of(reports) : reports.where((r) => r.by == name).toList();

  Future<void> submitReport(ReportItem r, {PickedPhoto? photo}) async {
    final saved = await repo.submitReport(r, photo: photo);
    reports.insert(0, saved ?? r);
    notifyListeners();
  }

  Future<void> updateReport(int id, RStatus s, String? note) async {
    final r = reports.firstWhere((x) => x.id == id);
    final n = (note == null || note.trim().isEmpty) ? r.note : note.trim();
    await repo.updateReportStatus(id, s, n);
    r.status = s;
    r.note = n;
    if (repo.isRemote) {
      await _refreshPlace(r.placeId);
      try {
        stats = await repo.fetchStats();
      } catch (_) {}
    }
    notifyListeners();
  }

  // ---------- Fasilitas dan tempat ----------
  Future<void> _refreshPlace(int? id) async {
    if (id == null || !repo.isRemote) return;
    try {
      final fresh = await repo.fetchPlace(id);
      if (fresh == null) return;
      final i = kPlaces.indexWhere((x) => x.id == id);
      i >= 0 ? kPlaces[i].applyFrom(fresh) : kPlaces.add(fresh);
    } catch (_) {}
  }

  Future<void> submitFacility(PendingItem p, {PickedPhoto? photo}) async {
    await repo.submitFacility(p, photo: photo);
    if (repo.isRemote) {
      if (isAdmin) await _loadUserData();
    } else {
      pending.insert(0, p);
    }
    notifyListeners();
  }

  /// Usul tempat baru: tempat tampil "Menunggu" dan tiap fasilitas masuk antrean admin.
  Future<Place> addPlace({
    required String placeName,
    required String category,
    required String address,
    required Set<Need> needs,
    required Map<String, String> facilityNotes,
    PickedPhoto? photo,
    double? lat,
    double? lng,
  }) async {
    final place = await repo.createPlace(
      name: placeName,
      category: category,
      address: address,
      needs: needs,
      facilityNotes: facilityNotes,
      by: name,
      photo: photo,
      lat: lat,
      lng: lng,
    );
    if (repo.isRemote) {
      if (!kPlaces.any((x) => x.id == place.id)) kPlaces.add(place);
      if (isAdmin) await _loadUserData();
    } else {
      for (final e in facilityNotes.entries) {
        pending.insert(
          0,
          PendingItem(
            id: newId(),
            placeId: place.id,
            type: e.key,
            place: place.name,
            by: name,
            date: fmtDate(DateTime.now()),
            desc: e.value.trim().isEmpty ? 'Tanpa keterangan.' : e.value.trim(),
            cond: Cond.baik,
          ),
        );
      }
    }
    notifyListeners();
    return place;
  }

  Future<void> approve(PendingItem p) async {
    await repo.verifyFacility(p);
    pending.remove(p);
    if (repo.isRemote) {
      await _refreshPlace(p.placeId);
      try {
        stats = await repo.fetchStats();
      } catch (_) {}
    } else {
      verifiedBase++;
      final place = kPlaces.where((x) => x.id == p.placeId);
      if (place.isNotEmpty) {
        place.first.facilities.add(Facility(p.type, p.desc, p.cond));
        place.first.verified = true;
        place.first.checked = 'hari ini';
      }
    }
    notifyListeners();
  }

  Future<void> reject(PendingItem p) async {
    await repo.rejectFacility(p);
    pending.remove(p);
    if (repo.isRemote) {
      try {
        stats = await repo.fetchStats();
      } catch (_) {}
    }
    notifyListeners();
  }

  // ---------- Ulasan ----------
  Future<void> submitReview(Place p, Review r) async {
    await repo.submitReview(p, r);
    if (repo.isRemote) {
      await _refreshPlace(p.id);
    } else {
      p.rating = (p.rating * p.reviewCount + r.rating) / (p.reviewCount + 1);
      p.reviewCount++;
      p.reviews.insert(0, r);
    }
    notifyListeners();
  }
}

final app = AppState();
