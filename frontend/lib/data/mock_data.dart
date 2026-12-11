import 'package:flutter/material.dart';

import 'models.dart';

/// Kategori tempat untuk form "Tambah tempat".
const kCategories = <String>[
  'Mal',
  'Taman',
  'Rumah sakit',
  'Kampus',
  'Stasiun',
  'Kantor pemerintah',
  'Pusat layanan',
  'Perpustakaan',
  'Lainnya',
];

IconData categoryIcon(String c) => switch (c) {
      'Mal' => Icons.storefront_outlined,
      'Taman' => Icons.park_outlined,
      'Rumah sakit' => Icons.local_hospital_outlined,
      'Kampus' => Icons.school_outlined,
      'Stasiun' => Icons.train_outlined,
      'Kantor pemerintah' => Icons.account_balance_outlined,
      'Pusat layanan' => Icons.business_outlined,
      'Perpustakaan' => Icons.local_library_outlined,
      _ => Icons.place_outlined,
    };

// ======================= DATA DUMMY =======================

final List<Place> kPlaces = [
  Place(
    id: 1, name: 'Tunjungan Plaza', category: 'Mal', address: 'Jl. Basuki Rahmat',
    catIcon: Icons.storefront_outlined, km: 0.8, dx: 0.45, dy: 0.45,
    rating: 4.5, reviewCount: 12, verified: true, checked: '2 hari lalu',
    needs: {Need.wheelchair, Need.elderly},
    facilities: [
      Facility('Lift', 'Lift 2 di lantai dasar, muat kursi roda.', Cond.baik),
      Facility('Parkir difabel', 'Dekat pintu utara, 4 slot.', Cond.baik),
      Facility('Toilet khusus difabel', 'Lantai 2, pintu geser macet.', Cond.rusak),
    ],
    reviews: [
      Review('Rina', 5, 'Lift luas dan petugasnya sigap membantu.', '10 Nov'),
      Review('Dimas', 4, 'Parkir difabel dekat pintu, tapi toilet lantai 2 pintunya macet.', '3 Nov'),
    ],
  ),
  Place(
    id: 2, name: 'Taman Bungkul', category: 'Taman', address: 'Jl. Raya Darmo',
    catIcon: Icons.park_outlined, km: 1.2, dx: 0.72, dy: 0.30,
    rating: 4.7, reviewCount: 20, verified: true, checked: '3 hari lalu',
    needs: {Need.wheelchair, Need.blind, Need.elderly},
    facilities: [
      Facility('Ramp', 'Ramp landai di gerbang selatan.', Cond.baik),
      Facility('Guiding block', 'Jalur pemandu dari gerbang selatan sampai area tengah.', Cond.baik),
    ],
    reviews: [Review('Sari', 5, 'Jalurnya rata dan lebar, nyaman untuk kursi roda.', '8 Nov')],
  ),
  Place(
    id: 3, name: 'RSUD Dr. Soetomo', category: 'Rumah sakit', address: 'Jl. Mayjen Moestopo',
    catIcon: Icons.local_hospital_outlined, km: 2.4, dx: 0.22, dy: 0.62,
    rating: 4.2, reviewCount: 31, verified: true, checked: '1 minggu lalu',
    needs: {Need.wheelchair, Need.blind, Need.deaf, Need.elderly},
    facilities: [
      Facility('Ramp', 'Ramp IGD, permukaan retak.', Cond.rusak),
      Facility('Lift', 'Lift utara berfungsi, ada tombol braille.', Cond.baik),
      Facility('Informasi visual', 'Layar antrean di loket pendaftaran.', Cond.baik),
      Facility('Guiding block', 'Dari pintu utama sampai lobi.', Cond.baik),
    ],
    reviews: [Review('Budi', 4, 'Lift ada braille, tapi ramp IGD perlu diperbaiki.', '1 Nov')],
  ),
  Place(
    id: 4, name: 'Kampus Unesa Ketintang', category: 'Kampus', address: 'Ketintang',
    catIcon: Icons.school_outlined, km: 3.1, dx: 0.30, dy: 0.86,
    rating: 4.6, reviewCount: 9, verified: true, checked: '5 hari lalu',
    needs: {Need.wheelchair, Need.blind, Need.deaf, Need.elderly},
    facilities: [
      Facility('Ramp', 'Ramp di gedung rektorat, landai.', Cond.baik),
      Facility('Lift', 'Lift gedung utama.', Cond.baik),
      Facility('Informasi visual', 'Layar informasi di lobi.', Cond.baik),
    ],
    reviews: [Review('Nadia', 5, 'Kampusnya ramah akses, kebanyakan gedung punya ramp.', '5 Nov')],
  ),
  Place(
    id: 5, name: 'Stasiun Gubeng', category: 'Stasiun', address: 'Jl. Gubeng',
    catIcon: Icons.train_outlined, km: 2.7, dx: 0.78, dy: 0.70,
    rating: 4.4, reviewCount: 17, verified: true, checked: '4 hari lalu',
    needs: {Need.wheelchair, Need.blind, Need.elderly},
    facilities: [
      Facility('Lift', 'Lift ke peron 2 dan 3.', Cond.baik),
      Facility('Guiding block', 'Sepanjang peron utama.', Cond.baik),
      Facility('Parkir difabel', 'Sisi timur stasiun.', Cond.baik),
    ],
    reviews: [Review('Agus', 4, 'Guiding block lengkap, petugas membantu naik kereta.', '2 Nov')],
  ),
  Place(
    id: 6, name: 'Balai Kota Surabaya', category: 'Kantor pemerintah', address: 'Jl. Taman Surya',
    catIcon: Icons.account_balance_outlined, km: 1.5, dx: 0.12, dy: 0.22,
    rating: 4.3, reviewCount: 8, verified: true, checked: '6 hari lalu',
    needs: {Need.wheelchair, Need.elderly},
    facilities: [
      Facility('Ramp', 'Ramp di pintu depan.', Cond.baik),
      Facility('Pintu lebar', 'Pintu utama lebar 120 cm.', Cond.baik),
    ],
    reviews: [],
  ),
  Place(
    id: 7, name: 'Siola', category: 'Pusat layanan', address: 'Jl. Tunjungan',
    catIcon: Icons.business_outlined, km: 1.9, dx: 0.60, dy: 0.10,
    rating: 4.0, reviewCount: 3, verified: false, checked: 'belum dicek',
    needs: {Need.wheelchair, Need.deaf},
    facilities: [
      Facility('Ramp', 'Ramp di sisi barat.', Cond.baik),
      Facility('Informasi visual', 'Layar antrean layanan.', Cond.baik),
    ],
    reviews: [],
  ),
  Place(
    id: 8, name: 'Perpustakaan C2O', category: 'Perpustakaan', address: 'Jl. Dr. Cipto',
    catIcon: Icons.local_library_outlined, km: 2.2, dx: 0.88, dy: 0.52,
    rating: 4.1, reviewCount: 5, verified: false, checked: 'belum dicek',
    needs: {Need.wheelchair},
    facilities: [Facility('Ramp', 'Ramp kecil di pintu masuk.', Cond.baik)],
    reviews: [],
  ),
];

