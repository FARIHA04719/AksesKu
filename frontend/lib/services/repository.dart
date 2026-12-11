import '../data/mock_data.dart';
import '../data/models.dart';
import '../data/picked_photo.dart';

/// Kesalahan dari sumber data (jaringan, validasi server, dsb).
class ApiException implements Exception {
  final String message;
  final int? status;
  const ApiException(this.message, {this.status});
  @override
  String toString() => message;
}

class AuthResult {
  final String name, email, token;
  final bool isAdmin;
  const AuthResult(
      {required this.name,
      required this.email,
      required this.isAdmin,
      this.token = ''});
}

class AdminStats {
  final int places, facilities, pending, openReports;
  final List<(String, int)> top;
  const AdminStats(this.places, this.facilities, this.pending, this.openReports, this.top);
}

/// Satu-satunya pintu antara UI dan sumber data.
///
/// [ApiRepository] bicara ke backend Node.js + PostgreSQL; [MockRepository] adalah data lokal
/// untuk demo offline. Pilihannya diatur di `AppState.bootstrap()`.
abstract class AksesKuRepository {
  /// true jika data berasal dari server (bukan demo lokal).
  bool get isRemote;

  /// Pulihkan sesi dari token tersimpan. null jika belum/tidak valid.
  Future<AuthResult?> restoreSession();

  /// Hapus token tersimpan.
  Future<void> logout();

  /// GET /places/:id
  Future<Place?> fetchPlace(int id);

  /// GET /favorites
  Future<Set<int>> fetchFavorites();

  /// GET /my-reports (atau GET /admin/reports bila [admin])
  Future<List<ReportItem>> fetchReports({bool admin = false});

  /// GET /admin/facilities/pending
  Future<List<PendingItem>> fetchPending();

  /// GET /admin/stats
  Future<AdminStats?> fetchStats();

  /// POST /auth/login  -> {user, token}. [admin] memilih jalur masuk Admin.
  Future<AuthResult> login(String email, String password, {bool admin = false});

  /// POST /register
  Future<AuthResult> register(String name, String email, String password);

  /// GET /places?q=&need=&lat=&lng=&radius=
  /// GET /places. [lat]/[lng] opsional: bila ada, server menghitung jarak (km) dari titik itu.
  Future<List<Place>> fetchPlaces({double? lat, double? lng});

  /// POST /places  (+ POST /facilities untuk tiap fasilitas awal)
  Future<Place> createPlace({
    required String name,
    required String category,
    required String address,
    required Set<Need> needs,
    required Map<String, String> facilityNotes, // jenis fasilitas -> keterangan
    required String by,
    PickedPhoto? photo,
    double? lat,
    double? lng,
  });

  /// POST /facilities (status awal pending)
  Future<void> submitFacility(PendingItem item, {PickedPhoto? photo});

  /// POST /reports
  Future<ReportItem?> submitReport(ReportItem report, {PickedPhoto? photo});

  /// POST /places/{id}/reviews
  Future<void> submitReview(Place place, Review review);

  /// POST /places/{id}/favorite  -> is_favorite
  Future<bool> toggleFavorite(int placeId, bool nowFavorite);

  /// PUT /admin/facilities/{id}/verify
  Future<void> verifyFacility(PendingItem item);

  /// PUT /admin/facilities/{id}/reject
  Future<void> rejectFacility(PendingItem item);

  /// PUT /admin/reports/{id}/status
  Future<void> updateReportStatus(int id, RStatus status, String? note);
}

/// Implementasi data lokal (dummy) dengan jeda kecil agar status "loading" terlihat.
class MockRepository implements AksesKuRepository {
  Future<void> _lag([int ms = 600]) => Future<void>.delayed(Duration(milliseconds: ms));

  @override
  bool get isRemote => false;
  @override
  Future<AuthResult?> restoreSession() async => null;
  @override
  Future<void> logout() async {}
  @override
  Future<Place?> fetchPlace(int id) async => null;
  @override
  Future<Set<int>> fetchFavorites() async => {};
  @override
  Future<List<ReportItem>> fetchReports({bool admin = false}) async => [];
  @override
  Future<List<PendingItem>> fetchPending() async => [];
  @override
  Future<AdminStats?> fetchStats() async => null;

  @override
  Future<AuthResult> login(String email, String password, {bool admin = false}) async {
    await _lag();
    if (email.trim().length < 3 || password.length < 8) {
      throw const ApiException('Email/username atau kata sandi salah. Periksa lagi, lalu coba masuk.');
    }
    final isAdmin = email.toLowerCase().contains('admin');
    if (admin && !isAdmin) throw const ApiException('Akun ini bukan akun admin. Masuk lewat tab Pengguna.');
    if (!admin && isAdmin) throw const ApiException('Ini akun admin. Masuk lewat tab Admin.');
    return AuthResult(
      name: isAdmin ? 'Admin AksesKu' : 'Pengguna Demo',
      email: email,
      isAdmin: isAdmin,
      token: 'mock-token',
    );
  }

  @override
  Future<AuthResult> register(String name, String email, String password) async {
    await _lag();
    if (!email.contains('@') || password.length < 8) {
      throw const ApiException('Data pendaftaran belum benar.');
    }
    return AuthResult(
      name: name.trim().isEmpty ? 'Pengguna Baru' : name.trim(),
      email: email,
      isAdmin: false,
      token: 'mock-token',
    );
  }

  @override
  Future<List<Place>> fetchPlaces({double? lat, double? lng}) async => kPlaces;

  @override
  Future<Place> createPlace({
    required String name,
    required String category,
    required String address,
    required Set<Need> needs,
    required Map<String, String> facilityNotes,
    required String by,
    PickedPhoto? photo,
    double? lat,
    double? lng,
  }) async {
    await _lag(800);
    final id = kPlaces.length + 1;
    final place = Place(
      id: id,
      name: name,
      category: category,
      address: address,
      catIcon: categoryIcon(category),
      km: 1.0 + (id % 7) * 0.6,
      dx: 0.12 + ((id * 37) % 76) / 100,
      dy: 0.08 + ((id * 53) % 84) / 100,
      rating: 0,
      reviewCount: 0,
      verified: false,
      checked: 'belum dicek',
      needs: needs,
      facilities: [],
      reviews: [],
    );
    kPlaces.add(place);
    return place;
  }

  @override
  Future<void> submitFacility(PendingItem item, {PickedPhoto? photo}) => _lag(800);

  @override
  Future<ReportItem?> submitReport(ReportItem report, {PickedPhoto? photo}) async {
    await _lag(800);
    return null;
  }

  @override
  Future<void> submitReview(Place place, Review review) => _lag(400);

  @override
  Future<bool> toggleFavorite(int placeId, bool nowFavorite) async => nowFavorite;

  @override
  Future<void> verifyFacility(PendingItem item) => _lag(300);

  @override
  Future<void> rejectFacility(PendingItem item) => _lag(300);

  @override
  Future<void> updateReportStatus(int id, RStatus status, String? note) => _lag(500);
}
