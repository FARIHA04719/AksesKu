import 'package:flutter_test/flutter_test.dart';

import 'package:aksesku/data/json_mapper.dart';

Map<String, dynamic> _json({double? lat = -7.2693, double? lng = 112.7584, double? km}) => {
      'id': 3,
      'name': 'RSUD Dr. Soetomo',
      'category': 'Rumah sakit',
      'address': 'Jl. Mayjen Prof. Dr. Moestopo',
      'lat': lat,
      'lng': lng,
      'verified': true,
      'checked': 'hari ini',
      'rating': 4.5,
      'review_count': 2,
      'distance_km': km,
      'needs': ['wheelchair'],
      'facilities': [],
      'reviews': [],
    };

void main() {
  test('placeFromJson menyimpan lat/lng asli untuk peta asli', () {
    final p = placeFromJson(_json(km: 1.2));
    expect(p.lat, -7.2693);
    expect(p.lng, 112.7584);
    expect(p.km, 1.2); // jarak dari server dipakai bila ada
  });

  test('tanpa distance_km, jarak dihitung dari pusat kota', () {
    final p = placeFromJson(_json());
    expect(p.km, greaterThan(0));
    expect(p.km, lessThan(20));
  });

  test('koordinat default server tetap disimpan apa adanya', () {
    final p = placeFromJson(_json(lat: -7.2575, lng: 112.7521));
    expect(p.lat, -7.2575);
    expect(p.lng, 112.7521);
  });

  test('tempat tanpa koordinat tetap bisa dibuat (peta ilustrasi sebagai cadangan)', () {
    final p = placeFromJson(_json(lat: null, lng: null));
    expect(p.lat, isNull);
    expect(p.lng, isNull);
    expect(p.dx, inInclusiveRange(0.06, 0.94));
  });
}
