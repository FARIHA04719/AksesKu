import 'package:aksesku/data/mock_data.dart';
import 'package:aksesku/data/models.dart';
import 'package:aksesku/services/repository.dart';
import 'package:aksesku/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('login pengguna dan admin memakai MockRepository', () async {
    final s = AppState()..repo = MockRepository();
    await s.signIn('user@aksesku.test', 'password123');
    expect(s.loggedIn, true);
    expect(s.isAdmin, false);
    await s.signIn('admin@aksesku.test', 'password123', admin: true);
    expect(s.isAdmin, true);
  });

  test('jalur masuk dipisah: akun user ditolak di tab admin dan sebaliknya', () async {
    final s = AppState()..repo = MockRepository();
    expect(() => s.signIn('user@aksesku.test', 'password123', admin: true), throwsA(isA<ApiException>()));
    expect(() => s.signIn('admin@aksesku.test', 'password123'), throwsA(isA<ApiException>()));
  });

  test('login gagal jika kata sandi kurang dari 8 karakter', () async {
    final s = AppState()..repo = MockRepository();
    expect(() => s.signIn('user@aksesku.test', '123'), throwsA(isA<ApiException>()));
  });

  test('laporan baru muncul di "laporan saya"', () async {
    final s = AppState()..repo = MockRepository();
    await s.signIn('user@aksesku.test', 'password123');
    final before = s.myReports.length;
    await s.submitReport(ReportItem(
      id: s.newId(),
      facility: 'Ramp',
      place: 'Taman Bungkul',
      desc: 'Ramp retak dan licin',
      date: '1 Des',
      by: s.name,
      status: RStatus.dikirim,
    ));
    expect(s.myReports.length, before + 1);
  });

  test('tempat baru menunggu verifikasi lalu terverifikasi setelah disetujui', () async {
    final s = AppState()..repo = MockRepository();
    await s.signIn('user@aksesku.test', 'password123');
    final place = await s.addPlace(
      placeName: 'Taman Flora',
      category: 'Taman',
      address: 'Jl. Manyar Kertoarjo',
      needs: {Need.wheelchair},
      facilityNotes: {'Ramp': 'Ramp di gerbang utama'},
    );
    expect(place.verified, false);
    final item = s.pending.firstWhere((p) => p.placeId == place.id);
    await s.approve(item);
    expect(place.verified, true);
    expect(place.facilities.length, 1);
    kPlaces.remove(place);
  });
}
