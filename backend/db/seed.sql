-- =====================================================================
-- AksesKu: data awal (sama dengan data dummy di aplikasi Flutter)
-- Jalankan SETELAH schema.sql. Aman dijalankan ulang: data lama dikosongkan dulu.
-- Akun: admin@aksesku.test / admin12345   user@aksesku.test / user12345
--       pengulas lain (rina, dimas, sari, budi, nadia, agus @aksesku.test) / password123
-- =====================================================================

TRUNCATE reports, favorites, reviews, facilities, place_needs, places, facility_types, access_needs, users RESTART IDENTITY CASCADE;

INSERT INTO users (id, name, username, email, password_hash, role) VALUES
 (1, 'Admin AksesKu',  'admin', 'admin@aksesku.test', '$2a$10$3.NivUkJPHWK2Wc214dXcOMHzv9nmXGZ0ePDNnSceHRmikw5z5ER6', 'admin'),
 (2, 'Pengguna Demo',  'user',  'user@aksesku.test',  '$2a$10$5SNg3iRjlT8jo509gIfmPukC78M5lr37bFR/KHCEqqi01LrdQZWxm',  'user'),
 (3, 'Rina',  'rina',  'rina@aksesku.test',  '$2a$10$nsFdozxzaD7C2se.fniE1uJ0ww24sTRkXCDIvhL6iG4QT1F5rJaxC', 'user'),
 (4, 'Dimas', 'dimas', 'dimas@aksesku.test', '$2a$10$nsFdozxzaD7C2se.fniE1uJ0ww24sTRkXCDIvhL6iG4QT1F5rJaxC', 'user'),
 (5, 'Sari',  'sari',  'sari@aksesku.test',  '$2a$10$nsFdozxzaD7C2se.fniE1uJ0ww24sTRkXCDIvhL6iG4QT1F5rJaxC', 'user'),
 (6, 'Budi',  'budi',  'budi@aksesku.test',  '$2a$10$nsFdozxzaD7C2se.fniE1uJ0ww24sTRkXCDIvhL6iG4QT1F5rJaxC', 'user'),
 (7, 'Nadia', 'nadia', 'nadia@aksesku.test', '$2a$10$nsFdozxzaD7C2se.fniE1uJ0ww24sTRkXCDIvhL6iG4QT1F5rJaxC', 'user'),
 (8, 'Agus',  'agus',  'agus@aksesku.test',  '$2a$10$nsFdozxzaD7C2se.fniE1uJ0ww24sTRkXCDIvhL6iG4QT1F5rJaxC', 'user');
SELECT setval('users_id_seq', 8);

INSERT INTO access_needs (code, label) VALUES
 ('wheelchair', 'Kursi roda'), ('blind', 'Tunanetra'), ('deaf', 'Tunarungu'), ('elderly', 'Lansia');

INSERT INTO facility_types (id, name) VALUES
 (1, 'Ramp'), (2, 'Lift'), (3, 'Toilet khusus difabel'), (4, 'Parkir difabel'),
 (5, 'Guiding block'), (6, 'Pintu lebar'), (7, 'Penanda suara'), (8, 'Informasi visual');
SELECT setval('facility_types_id_seq', 8);

INSERT INTO places (id, name, category, address, lat, lng, verified, last_checked_at, created_by) VALUES
 (1, 'Tunjungan Plaza',        'Mal',               'Jl. Basuki Rahmat',    -7.2616, 112.7381, TRUE,  now() - interval '2 days', 1),
 (2, 'Taman Bungkul',          'Taman',             'Jl. Raya Darmo',       -7.2916, 112.7396, TRUE,  now() - interval '3 days', 1),
 (3, 'RSUD Dr. Soetomo',       'Rumah sakit',       'Jl. Mayjen Moestopo',  -7.2686, 112.7584, TRUE,  now() - interval '7 days', 1),
 (4, 'Kampus Unesa Ketintang', 'Kampus',            'Ketintang',            -7.3142, 112.7243, TRUE,  now() - interval '5 days', 1),
 (5, 'Stasiun Gubeng',         'Stasiun',           'Jl. Gubeng',           -7.2653, 112.7522, TRUE,  now() - interval '4 days', 1),
 (6, 'Balai Kota Surabaya',    'Kantor pemerintah', 'Jl. Taman Surya',      -7.2579, 112.7523, TRUE,  now() - interval '6 days', 1),
 (7, 'Siola',                  'Pusat layanan',     'Jl. Tunjungan',        -7.2459, 112.7370, FALSE, NULL, 3),
 (8, 'Perpustakaan C2O',       'Perpustakaan',      'Jl. Dr. Cipto',        -7.2780, 112.7590, FALSE, NULL, 5);
SELECT setval('places_id_seq', 8);

INSERT INTO place_needs (place_id, need_code) VALUES
 (1,'wheelchair'),(1,'elderly'),
 (2,'wheelchair'),(2,'blind'),(2,'elderly'),
 (3,'wheelchair'),(3,'blind'),(3,'deaf'),(3,'elderly'),
 (4,'wheelchair'),(4,'blind'),(4,'deaf'),(4,'elderly'),
 (5,'wheelchair'),(5,'blind'),(5,'elderly'),
 (6,'wheelchair'),(6,'elderly'),
 (7,'wheelchair'),(7,'deaf'),
 (8,'wheelchair');

-- Fasilitas terverifikasi (type_id: 1 Ramp, 2 Lift, 3 Toilet, 4 Parkir, 5 Guiding block, 6 Pintu lebar, 8 Info visual)
INSERT INTO facilities (place_id, type_id, note, cond, status, submitted_by, verified_at) VALUES
 (1, 2, 'Lift 2 di lantai dasar, muat kursi roda.', 'baik',  'verified', 3, now()),
 (1, 4, 'Dekat pintu utara, 4 slot.',               'baik',  'verified', 3, now()),
 (1, 3, 'Lantai 2, pintu geser macet.',             'rusak', 'verified', 4, now()),
 (2, 1, 'Ramp landai di gerbang selatan.',          'baik',  'verified', 5, now()),
 (2, 5, 'Jalur pemandu dari gerbang selatan sampai area tengah.', 'baik', 'verified', 5, now()),
 (3, 1, 'Ramp IGD, permukaan retak.',               'rusak', 'verified', 6, now()),
 (3, 2, 'Lift utara berfungsi, ada tombol braille.','baik',  'verified', 6, now()),
 (3, 8, 'Layar antrean di loket pendaftaran.',      'baik',  'verified', 6, now()),
 (3, 5, 'Dari pintu utama sampai lobi.',            'baik',  'verified', 6, now()),
 (4, 1, 'Ramp di gedung rektorat, landai.',         'baik',  'verified', 7, now()),
 (4, 2, 'Lift gedung utama.',                       'baik',  'verified', 7, now()),
 (4, 8, 'Layar informasi di lobi.',                 'baik',  'verified', 7, now()),
 (5, 2, 'Lift ke peron 2 dan 3.',                   'baik',  'verified', 8, now()),
 (5, 5, 'Sepanjang peron utama.',                   'baik',  'verified', 8, now()),
 (5, 4, 'Sisi timur stasiun.',                      'baik',  'verified', 8, now()),
 (6, 1, 'Ramp di pintu depan.',                     'baik',  'verified', 3, now()),
 (6, 6, 'Pintu utama lebar 120 cm.',                'baik',  'verified', 3, now());

-- Fasilitas menunggu verifikasi admin (antrean admin)
INSERT INTO facilities (place_id, type_id, note, cond, status, submitted_by, created_at) VALUES
 (4, 1, 'Ramp di pintu utara gedung, kemiringan landai, ada pegangan di sisi kiri.', 'baik', 'pending', 3, now() - interval '9 days'),
 (2, 5, 'Jalur pemandu sepanjang jalur utama dari gerbang selatan sampai area tengah.', 'baik', 'pending', 4, now() - interval '10 days'),
 (8, 6, 'Pintu masuk utama lebar sekitar 110 cm, tanpa ambang.', 'baik', 'pending', 5, now() - interval '11 days');

-- Fasilitas pada tempat belum terverifikasi (tetap tampil setelah admin menyetujui)
INSERT INTO facilities (place_id, type_id, note, cond, status, submitted_by) VALUES
 (7, 1, 'Ramp di sisi barat.', 'baik', 'pending', 3),
 (7, 8, 'Layar antrean layanan.', 'baik', 'pending', 3),
 (8, 1, 'Ramp kecil di pintu masuk.', 'baik', 'pending', 5);

INSERT INTO reviews (place_id, user_id, rating, comment, created_at) VALUES
 (1, 3, 5, 'Lift luas dan petugasnya sigap membantu.', now() - interval '20 days'),
 (1, 4, 4, 'Parkir difabel dekat pintu, tapi toilet lantai 2 pintunya macet.', now() - interval '27 days'),
 (2, 5, 5, 'Jalurnya rata dan lebar, nyaman untuk kursi roda.', now() - interval '22 days'),
 (3, 6, 4, 'Lift ada braille, tapi ramp IGD perlu diperbaiki.', now() - interval '29 days'),
 (4, 7, 5, 'Kampusnya ramah akses, kebanyakan gedung punya ramp.', now() - interval '25 days'),
 (5, 8, 4, 'Guiding block lengkap, petugas membantu naik kereta.', now() - interval '28 days');

INSERT INTO favorites (user_id, place_id) VALUES (2, 2), (2, 3), (2, 4);

INSERT INTO reports (place_id, facility_id, facility_type, problem, description, status, admin_note, user_id, created_at) VALUES
 (3, (SELECT id FROM facilities WHERE place_id = 3 AND type_id = 1 LIMIT 1), 'Ramp', 'damaged',
    'Permukaan ramp IGD retak dan licin saat hujan.', 'dikirim', NULL, 4, now() - interval '5 days'),
 (1, (SELECT id FROM facilities WHERE place_id = 1 AND type_id = 3 LIMIT 1), 'Toilet khusus difabel', 'damaged',
    'Pintu geser macet, tidak bisa dibuka dari dalam.', 'diteruskan', NULL, 2, now() - interval '18 days'),
 (2, (SELECT id FROM facilities WHERE place_id = 2 AND type_id = 5 LIMIT 1), 'Guiding block', 'damaged',
    'Ubin pemandu patah di dekat pintu masuk.', 'selesai', NULL, 2, now() - interval '28 days'),
 (3, (SELECT id FROM facilities WHERE place_id = 3 AND type_id = 1 LIMIT 1), 'Ramp', 'damaged',
    'Permukaan ramp retak.', 'ditolak', 'Foto kurang jelas. Silakan kirim ulang dengan foto yang lebih terang.', 2, now() - interval '33 days'),
 (5, (SELECT id FROM facilities WHERE place_id = 5 AND type_id = 2 LIMIT 1), 'Lift', 'damaged',
    'Lift ke peron 3 berhenti di antara lantai, butuh dicek petugas.', 'diverifikasi', NULL, 2, now() - interval '21 days');
