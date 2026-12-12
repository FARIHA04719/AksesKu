# AksesKu

Aplikasi peta dan pelaporan fasilitas ramah disabilitas. Pengguna dapat mencari tempat berdasarkan kebutuhan akses (kursi roda, tunanetra, tunarungu, lansia), melihat fasilitas yang tersedia, mengulas, menyimpan favorit, mengusulkan tempat atau fasilitas baru, dan melaporkan fasilitas yang rusak. Admin memverifikasi usulan dan menindaklanjuti laporan.


## Fitur

- Peta dan daftar tempat dengan filter kebutuhan akses dan pencarian
- Detail tempat: fasilitas beserta kondisinya, rating, dan ulasan
- Favorit, usul tempat baru, tambah fasilitas, unggah foto
- Laporan kerusakan fasilitas dan pemantauan statusnya
- Panel admin: antrean verifikasi, penanganan laporan, ringkasan statistik
- Mode demo offline bila server tidak tersedia

## Teknologi

| Bagian | Teknologi |
|---|---|
| Frontend | Flutter (Dart), flutter_map, geolocator, image_picker |
| Backend | Node.js, Express, JWT, bcryptjs, multer |
| Database | PostgreSQL (dikelola dengan pgAdmin 4) |

## Struktur repository

```
backend/    REST API + skrip database (db/schema.sql, db/seed.sql)
frontend/   aplikasi Flutter
docs/       screenshot dan dokumen pendukung
```

## Prasyarat

Git, Node.js 18+, PostgreSQL + pgAdmin 4, Flutter 3.29+

## Cara menjalankan

### 1. Database
Buat database kosong bernama `aksesku` di pgAdmin (klik kanan Databases, Create, Database).

### 2. Backend
```bash
cd backend
npm install
cp .env.example .env     # isi DB_PASSWORD dan JWT_SECRET
npm run db:init          # membuat tabel (dari db/schema.sql)
npm run db:seed          # mengisi data awal
npm start                # http://localhost:3000/api
```
Cek `http://localhost:3000/api/health`. Uji otomatis (server harus berjalan): `npm test`.

### 3. Frontend
```bash
cd frontend
flutter pub get
flutter run -d chrome
```
Emulator Android memakai alamat `10.0.2.2` secara otomatis. Untuk alamat lain:
`flutter run --dart-define=API_URL=http://IP-LAPTOP:3000/api`

## Akun demo

| Peran | Email | Kata sandi |
|---|---|---|
| Admin | admin@aksesku.test | admin12345 |
| Pengguna | user@aksesku.test | user12345 |

## Dokumentasi

- Skema dan data awal database: [backend/db/schema.sql](backend/db/schema.sql), [backend/db/seed.sql](backend/db/seed.sql)
- Daftar endpoint API dan struktur tabel: [backend/README.md](backend/README.md)


## Pengembang

Fariha Zain (24051214192), Sistem Informasi