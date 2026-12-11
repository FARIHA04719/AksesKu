import 'dart:math' as math;

import 'mock_data.dart';
import 'models.dart';

// Pemetaan JSON server -> model Flutter (dan sebaliknya untuk kode enum).

const _cLat = -7.2575, _cLng = 112.7521; // pusat Surabaya

Cond condFrom(String? s) => switch (s) {
      'rusak' => Cond.rusak,
      'tidak_ada' => Cond.tidakAda,
      _ => Cond.baik,
    };

String condTo(Cond c) => switch (c) {
      Cond.baik => 'baik',
      Cond.rusak => 'rusak',
      Cond.tidakAda => 'tidak_ada',
    };

RStatus rstatusFrom(String? s) => switch (s) {
      'diverifikasi' => RStatus.diverifikasi,
      'diteruskan' => RStatus.diteruskan,
      'selesai' => RStatus.selesai,
      'ditolak' => RStatus.ditolak,
      _ => RStatus.dikirim,
    };

String rstatusTo(RStatus s) => s.name;

Need? needFrom(String code) {
  for (final n in Need.values) {
    if (n.name == code) return n;
  }
  return null;
}

String dateText(dynamic iso) {
  if (iso == null) return '';
  final d = DateTime.tryParse(iso.toString());
  return d == null ? '' : fmtDate(d.toLocal());
}

double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  double rad(double d) => d * math.pi / 180;
  final a = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
  return 6371 * 2 * math.asin(math.sqrt(a));
}

double _d(dynamic v, [double def = 0]) => v == null ? def : (v as num).toDouble();

Place placeFromJson(Map<String, dynamic> j) {
  final id = j['id'] as int;
  final lat = j['lat'] == null ? null : _d(j['lat']);
  final lng = j['lng'] == null ? null : _d(j['lng']);
  // Peta ilustrasi (cadangan): lat/lng nyata dipetakan ke kotak 0..1. Koordinat default server
  // (pusat kota, untuk tempat tanpa lokasi) disebar sedikit agar pin tidak menumpuk.
  final isDefault = lat != null &&
      lng != null &&
      (lat + 7.2575).abs() < 1e-6 &&
      (lng - 112.7521).abs() < 1e-6;
  final dx = (lng != null && !isDefault)
      ? ((lng - 112.70) / 0.10).clamp(0.06, 0.94).toDouble()
      : 0.3 + ((id * 37) % 40) / 100;
  final dy = (lat != null && !isDefault)
      ? ((-7.20 - lat) / 0.14).clamp(0.06, 0.94).toDouble()
      : 0.3 + ((id * 53) % 40) / 100;
  final km = j['distance_km'] != null
      ? _d(j['distance_km'])
      : (lat != null && lng != null ? haversineKm(_cLat, _cLng, lat, lng) : 1.0 + (id % 7) * 0.6);
  final cat = (j['category'] ?? '').toString();
  return Place(
    id: id,
    name: j['name'].toString(),
    category: cat,
    address: (j['address'] ?? '').toString(),
    catIcon: categoryIcon(cat),
    km: km,
    dx: dx,
    dy: dy,
    lat: lat,
    lng: lng,
    photoUrl: j['photo_url'] as String?,
    rating: _d(j['rating']),
    reviewCount: (j['review_count'] ?? 0) as int,
    verified: j['verified'] == true,
    checked: (j['checked'] ?? 'belum dicek').toString(),
    needs: {
      for (final c in (j['needs'] as List? ?? const []))
        if (needFrom(c.toString()) != null) needFrom(c.toString())!
    },
    facilities: [
      for (final f in (j['facilities'] as List? ?? const []))
        Facility((f['type'] ?? '').toString(), (f['note'] ?? '').toString(), condFrom(f['cond'] as String?),
            id: f['id'] as int?)
    ],
    reviews: [
      for (final r in (j['reviews'] as List? ?? const []))
        Review((r['name'] ?? '').toString(), (r['rating'] ?? 0) as int, (r['text'] ?? '').toString(),
            dateText(r['created_at']))
    ],
  );
}

ReportItem reportFromJson(Map<String, dynamic> j) => ReportItem(
      id: j['id'] as int,
      placeId: j['place_id'] as int?,
      facilityId: j['facility_id'] as int?,
      facility: (j['facility'] ?? 'Fasilitas').toString(),
      place: (j['place'] ?? '').toString(),
      problem: (j['problem'] ?? 'damaged').toString(),
      desc: (j['desc'] ?? '').toString(),
      date: dateText(j['created_at']),
      by: (j['by'] ?? '').toString(),
      status: rstatusFrom(j['status'] as String?),
      note: j['note'] as String?,
      photoUrl: j['photo_url'] as String?,
    );

PendingItem pendingFromJson(Map<String, dynamic> j) => PendingItem(
      id: j['id'] as int,
      placeId: j['place_id'] as int,
      type: (j['type'] ?? '').toString(),
      place: (j['place'] ?? '').toString(),
      by: (j['by'] ?? '').toString(),
      date: dateText(j['created_at']),
      desc: (j['desc'] ?? '').toString(),
      cond: condFrom(j['cond'] as String?),
      photoUrl: j['photo_url'] as String?,
    );
