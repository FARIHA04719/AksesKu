# AksesKu Backend (Node.js + Express + PostgreSQL)

REST API untuk aplikasi Flutter AksesKu. Database dikelola dengan **PostgreSQL** dan dilihat lewat **pgAdmin 4**.

## 1. Siapkan PostgreSQL + pgAdmin 4

1. Pasang PostgreSQL (installer resmi sudah menyertakan pgAdmin 4). Catat **kata sandi** untuk user `postgres` yang kamu isi saat instalasi, dan **port** (biasanya 5432).
2. Pasang Node.js 18 atau lebih baru (`node -v`).
3. Buka pgAdmin 4, masukkan kata sandi master, lalu klik server **PostgreSQL** di panel kiri dan masukkan kata sandi `postgres`.
4. (Opsional) Buat database lewat pgAdmin: klik kanan **Databases** -> **Create** -> **Database...**, isi nama `aksesku`, **Save**. Kalau dilewati, skrip di langkah 3 membuatnya otomatis.

## 2. Jalankan backend

Di terminal VS Code, dari folder `backend`:

```bash
npm install
cp .env.example .env        # Windows: copy .env.example .env
```

Buka `.env`, isi `DB_PASSWORD` dengan kata sandi PostgreSQL kamu (dan `JWT_SECRET` dengan teks acak). Lalu:

```bash
npm run db:init             # membuat 9 tabel
npm run db:seed             # mengisi data awal (8 tempat Surabaya, 8 akun, laporan, ulasan)
```

Cek di browser: <http://localhost:3000/api/health> harus menampilkan `{"status":"ok","database":"terhubung"}`.

Uji seluruh alur otomatis (server harus sedang berjalan): `npm test` (32 pemeriksaan).

Akun demo: `admin@aksesku.test` / `admin12345`, `user@aksesku.test` / `user12345`. Akun lain (`rina`, `dimas`, `sari`, `budi`, `nadia`, `agus` @aksesku.test) memakai kata sandi `password123`.

## 3. Melihat data di pgAdmin 4

- Refresh: klik kanan **Databases** -> **Refresh**, lalu buka **aksesku -> Schemas -> public -> Tables**.
- Lihat isi tabel: klik kanan tabel -> **View/Edit Data** -> **All Rows**.
- Tulis SQL sendiri: klik kanan database **aksesku** -> **Query Tool**, contoh:
  `SELECT p.name, p.verified, COUNT(f.id) AS fasilitas FROM places p LEFT JOIN facilities f ON f.place_id = p.id GROUP BY p.id;`
- Diagram relasi (ERD) untuk presentasi: klik kanan database **aksesku** -> **ERD For Database**.
- Cara lain membuat tabel tanpa Node: buka **Query Tool**, buka file `db/schema.sql`, jalankan (F5). Data awal tetap lewat `npm run db:seed`.

## 4. Struktur database

| Tabel | Fungsi |
|---|---|
| users | akun dan peran (`user` / `admin`) |
| places | tempat (nama, alamat, koordinat, posisi pin, status verifikasi) |
| access_needs | kebutuhan akses: kursi roda, tunanetra, tunarungu, lansia |
| facility_types | jenis fasilitas: ramp, lift, toilet khusus, guiding block, dst |
| facility_type_access_need | penghubung many-to-many: fasilitas ini melayani kebutuhan apa |
| place_access_needs | kebutuhan akses yang dilayani suatu tempat (dasar filter di peta) |
| facilities | fasilitas di suatu tempat: kondisi (`baik`/`rusak`/`tidak_ada`), status (`pending`/`verified`/`rejected`), foto |
| reviews | rating dan ulasan |
| reports | laporan kerusakan dan statusnya |
| favorites | tempat yang disimpan pengguna |

Alur verifikasi: fasilitas baru berstatus `pending`; saat admin menyetujui, status menjadi `verified`, tempat ikut terverifikasi, dan kebutuhan akses tempat bertambah sesuai jenis fasilitas (lewat tabel penghubung). Laporan `diverifikasi` mengubah kondisi fasilitas menjadi `rusak`, `selesai` mengembalikannya ke `baik`.

## 5. Daftar endpoint (prefix `/api`)

Header untuk endpoint bertanda (A): `Authorization: Bearer <token>`. Galat selalu berbentuk `{ "message": "..." }`.

| Metode | Alamat | Keterangan |
|---|---|---|
| GET | `/health` | cek server + database |
| POST | `/register` | `{name, email, password}` -> `{user, token}` |
| POST | `/login` | `{identifier, password}` (email atau username) -> `{user, token}` |
| GET | `/me` (A) | profil dari token |
| GET | `/master` | kebutuhan akses, jenis fasilitas, kategori |
| GET | `/places?q=&need=&type=&lat=&lng=&radius=` | daftar tempat (`need`: `wheelchair`/`blind`/`deaf`/`elderly`) |
| GET | `/places/:id` | detail: fasilitas, ulasan, rating |
| POST | `/places` (A) | usul tempat baru + fasilitas awal (status menunggu) |
| GET / POST | `/places/:id/reviews` (POST: A) | `{rating 1-5, comment}` |
| POST | `/places/:id/favorite` (A) | menyalakan/mematikan -> `{is_favorite}` |
| GET | `/favorites` (A) | `{place_ids}` |
| POST | `/facilities` (A) | `{place_id, type, note, condition}` status awal `pending` |
| POST | `/reports` (A) | `{place, facility, description}` atau `{facility_id, description}` |
| GET | `/my-reports` (A) | laporan milik pengguna |
| POST | `/uploads` (A) | multipart, field `photo` (JPG/PNG/WebP, maks. 4 MB) -> `{url}` |
| GET | `/admin/pending` (admin) | antrean verifikasi fasilitas |
| PUT | `/admin/facilities/:id/verify` / `/reject` (admin) | setujui / tolak |
| GET | `/admin/reports` (admin) | semua laporan |
| PUT | `/admin/reports/:id/status` (admin) | `{status, note}` status: `diverifikasi`, `diteruskan`, `selesai`, `ditolak` |
| GET | `/admin/stats` (admin) | angka ringkasan + tempat paling banyak dilaporkan |

`requests.http` berisi contoh permintaan untuk diuji di VS Code (ekstensi REST Client).

## 6. Dites dari HP asli

Samakan Wi-Fi HP dan laptop, cari IP laptop (`ipconfig`), isi `PUBLIC_URL=http://IP-LAPTOP:3000` di `.env`, izinkan port 3000 di firewall, dan jalankan Flutter dengan `--dart-define=API_URL=http://IP-LAPTOP:3000/api`.

## 7. Masalah umum

| Pesan | Penyebab dan solusi |
|---|---|
| `password authentication failed` | `DB_PASSWORD` di `.env` belum sama dengan kata sandi PostgreSQL |
| `ECONNREFUSED 127.0.0.1:5432` | PostgreSQL belum berjalan, atau portnya bukan 5432 (lihat Properties server di pgAdmin) |
| `Gagal terhubung ke PostgreSQL` saat `npm start` | periksa `.env`, jalankan `npm run db:init` dulu |
| Aplikasi: "Tidak ada koneksi ke server" | backend belum `npm start`, atau alamat API salah (lihat README frontend) |
