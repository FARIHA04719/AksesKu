import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import '../data/json_mapper.dart';
import '../data/models.dart';
import '../data/picked_photo.dart';
import 'repository.dart';

/// Sumber data nyata: backend Node.js + PostgreSQL (lihat folder aksesku_backend).
class ApiRepository implements AksesKuRepository {
  static const _tokenKey = 'aksesku_token';
  static const _timeout = Duration(seconds: 12);

  final String base = AppConfig.apiUrl;
  String? _token;

  @override
  bool get isRemote => true;

  // ---------- HTTP dasar ----------
  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() call) async {
    http.Response res;
    try {
      res = await call().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('Server tidak menjawab. Pastikan backend sudah berjalan, lalu coba lagi.');
    } catch (_) {
      throw ApiException('Tidak bisa terhubung ke server ($base). Pastikan backend berjalan dan alamatnya benar.');
    }
    Map<String, dynamic> body = {};
    try {
      final d = jsonDecode(utf8.decode(res.bodyBytes));
      if (d is Map<String, dynamic>) body = d;
    } catch (_) {}
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = (body['message'] ?? 'Terjadi kesalahan (${res.statusCode}). Coba lagi.').toString();
    throw ApiException(msg, status: res.statusCode);
  }

  Future<Map<String, dynamic>> _get(String path) =>
      _send(() => http.get(Uri.parse('$base$path'), headers: _headers));

  Future<Map<String, dynamic>> _json(String method, String path, [Map<String, dynamic>? data]) =>
      _send(() async {
        final req = http.Request(method, Uri.parse('$base$path'))
          ..headers.addAll({..._headers, 'Content-Type': 'application/json'})
          ..body = jsonEncode(data ?? {});
        return http.Response.fromStream(await req.send());
      });

  Future<Map<String, dynamic>> _multipart(String path, Map<String, String> fields, PickedPhoto? photo) =>
      _send(() async {
        final req = http.MultipartRequest('POST', Uri.parse('$base$path'))
          ..headers.addAll(_headers)
          ..fields.addAll(fields);
        if (photo != null) {
          req.files.add(http.MultipartFile.fromBytes('photo', photo.bytes, filename: _safeName(photo.name)));
        }
        return http.Response.fromStream(await req.send());
      });

  // Server menyaring jenis berkas dari ekstensi; pastikan nama berkas punya ekstensi gambar.
  String _safeName(String n) {
    final l = n.toLowerCase();
    return RegExp(r'\.(jpe?g|png|webp|gif)$').hasMatch(l) ? n : '$n.jpg';
  }

  // ---------- Sesi ----------
  Future<AuthResult> _auth(Map<String, dynamic> j) async {
    final u = j['user'] as Map<String, dynamic>;
    _token = j['token'] as String;
    try {
      (await SharedPreferences.getInstance()).setString(_tokenKey, _token!);
    } catch (_) {}
    return AuthResult(
      name: u['name'].toString(),
      email: u['email'].toString(),
      isAdmin: u['role'] == 'admin',
      token: _token!,
    );
  }

  @override
  Future<AuthResult> login(String email, String password, {bool admin = false}) async =>
      _auth(await _json('POST', '/auth/login',
          {'login': email.trim(), 'password': password, 'role': admin ? 'admin' : 'user'}));

  @override
  Future<AuthResult> register(String name, String email, String password) async =>
      _auth(await _json('POST', '/auth/register', {'name': name.trim(), 'email': email.trim(), 'password': password}));

  @override
  Future<AuthResult?> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final t = prefs.getString(_tokenKey);
      if (t == null) return null;
      _token = t;
      final j = await _get('/auth/me');
      final u = j['user'] as Map<String, dynamic>;
      return AuthResult(
          name: u['name'].toString(), email: u['email'].toString(), isAdmin: u['role'] == 'admin', token: t);
    } on ApiException catch (e) {
      // Token kedaluwarsa/ditolak -> hapus. Server mati -> biarkan, bootstrap yang menangani.
      if (e.status == 401 || e.status == 403) await logout();
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    _token = null;
    try {
      (await SharedPreferences.getInstance()).remove(_tokenKey);
    } catch (_) {}
  }

  // ---------- Baca ----------
  @override
  Future<List<Place>> fetchPlaces({double? lat, double? lng}) async {
    // lat/lng hanya dikirim bila lokasi pengguna diketahui (untuk jarak yang akurat).
    final q = (lat != null && lng != null) ? '?lat=$lat&lng=$lng' : '';
    final j = await _get('/places$q');
    return [for (final p in (j['data'] as List)) placeFromJson(p as Map<String, dynamic>)];
  }

  @override
  Future<Place?> fetchPlace(int id) async =>
      placeFromJson((await _get('/places/$id'))['data'] as Map<String, dynamic>);

  @override
  Future<Set<int>> fetchFavorites() async =>
      {for (final i in ((await _get('/favorites'))['place_ids'] as List)) i as int};

  @override
  Future<List<ReportItem>> fetchReports({bool admin = false}) async {
    final j = await _get(admin ? '/admin/reports' : '/my-reports');
    return [for (final r in (j['data'] as List)) reportFromJson(r as Map<String, dynamic>)];
  }

  @override
  Future<List<PendingItem>> fetchPending() async {
    final j = await _get('/admin/facilities/pending');
    return [for (final r in (j['data'] as List)) pendingFromJson(r as Map<String, dynamic>)];
  }

  @override
  Future<AdminStats?> fetchStats() async {
    final j = await _get('/admin/stats');
    return AdminStats(
      (j['places'] ?? 0) as int,
      (j['facilities'] ?? 0) as int,
      (j['pending'] ?? 0) as int,
      (j['open_reports'] ?? 0) as int,
      [
        for (final t in (j['top_reported'] as List? ?? const []))
          ((t['place'] ?? '').toString(), (t['count'] ?? 0) as int)
      ],
    );
  }

  // ---------- Tulis ----------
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
    final j = await _multipart(
      '/places',
      {
        if (lat != null && lng != null) ...{'lat': '$lat', 'lng': '$lng'},
        'name': name,
        'category': category,
        'address': address,
        'needs': needs.map((n) => n.name).join(','),
        'facilities': jsonEncode([
          for (final e in facilityNotes.entries) {'type': e.key, 'note': e.value.trim()}
        ]),
      },
      photo,
    );
    return placeFromJson(j['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> submitFacility(PendingItem item, {PickedPhoto? photo}) async {
    await _multipart(
      '/facilities',
      {
        'place_id': '${item.placeId}',
        'type': item.type,
        'description': item.desc == 'Tanpa keterangan.' ? '' : item.desc,
        'cond': condTo(item.cond),
      },
      photo,
    );
  }

  @override
  Future<ReportItem?> submitReport(ReportItem r, {PickedPhoto? photo}) async {
    final j = await _multipart(
      '/reports',
      {
        'place_id': '${r.placeId}',
        if (r.facilityId != null) 'facility_id': '${r.facilityId}',
        'facility_type': r.facility,
        'problem': r.problem,
        'description': r.desc,
      },
      photo,
    );
    return reportFromJson(j['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> submitReview(Place place, Review review) async {
    await _json('POST', '/places/${place.id}/reviews', {
      'rating': review.rating,
      'comment': review.text == 'Tanpa komentar.' ? '' : review.text,
    });
  }

  @override
  Future<bool> toggleFavorite(int placeId, bool nowFavorite) async =>
      (await _json('POST', '/places/$placeId/favorite'))['is_favorite'] == true;

  @override
  Future<void> verifyFacility(PendingItem item) async {
    await _json('PUT', '/admin/facilities/${item.id}/verify');
  }

  @override
  Future<void> rejectFacility(PendingItem item) async {
    await _json('PUT', '/admin/facilities/${item.id}/reject', {'reason': 'Data belum sesuai.'});
  }

  @override
  Future<void> updateReportStatus(int id, RStatus status, String? note) async {
    await _json('PUT', '/admin/reports/$id/status', {'status': rstatusTo(status), if (note != null) 'note': note});
  }
}
