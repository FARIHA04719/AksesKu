import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Hasil membaca lokasi: [point] terisi bila berhasil; bila gagal, [problem] berisi pesan ramah
/// yang menyebut langkah berikutnya, dan pemanggil memakai titik cadangan (pusat Surabaya).
class LocationResult {
  final LatLng? point;
  final String? problem;
  const LocationResult.found(LatLng p)
      : point = p,
        problem = null;
  const LocationResult.failed(String msg)
      : point = null,
        problem = msg;
}

class LocationService {
  /// Pusat Surabaya: titik cadangan bila lokasi pengguna tidak tersedia.
  static const fallback = LatLng(-7.2575, 112.7521);

  /// Tidak pernah melempar galat. Menangani layanan lokasi mati, izin ditolak, izin diblokir permanen,
  /// batas waktu, dan platform tanpa dukungan lokasi.
  static Future<LocationResult> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failed(
            'Layanan lokasi di perangkat belum aktif. Nyalakan GPS atau lokasi di pengaturan, lalu ketuk "Lokasi saya" lagi. Sementara, peta memakai pusat Surabaya.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        return const LocationResult.failed(
            'Izin lokasi diblokir. Buka pengaturan aplikasi (atau pengaturan situs di browser), izinkan Lokasi, lalu coba lagi. Sementara, peta memakai pusat Surabaya.');
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.unableToDetermine) {
        return const LocationResult.failed(
            'Izin lokasi belum diberikan. Ketuk "Lokasi saya" lagi lalu pilih Izinkan. Sementara, peta memakai pusat Surabaya.');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      ).timeout(const Duration(seconds: 15));
      return LocationResult.found(LatLng(pos.latitude, pos.longitude));
    } catch (_) {
      return const LocationResult.failed(
          'Lokasi belum bisa dibaca. Pindah ke tempat yang lebih terbuka atau periksa pengaturan lokasi, lalu coba lagi. Sementara, peta memakai pusat Surabaya.');
    }
  }
}
