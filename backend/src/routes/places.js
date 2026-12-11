const router = require('express').Router();
const { pool, query } = require('../db');
const { auth } = require('../middleware/auth');
const { upload, photoPath } = require('../middleware/upload');
const { HttpError, bad, wrap, str, toList } = require('../utils');
const { findPlaces, findPlace } = require('../services/places');

const num = (v) => (v === undefined || v === '' ? null : Number.isFinite(parseFloat(v)) ? parseFloat(v) : null);

// GET /api/places?q=&need=&type=&lat=&lng=
router.get('/', wrap(async (req, res) => {
  const data = await findPlaces(req, {
    q: str(req.query.q),
    need: str(req.query.need),
    type: str(req.query.type),
    lat: num(req.query.lat),
    lng: num(req.query.lng),
  });
  res.json({ data });
}));

// GET /api/places/:id
router.get('/:id(\\d+)', wrap(async (req, res) => {
  const p = await findPlace(req, parseInt(req.params.id, 10));
  if (!p) throw new HttpError(404, 'Tempat tidak ditemukan.');
  res.json({ data: p });
}));

// POST /api/places  (multipart atau JSON)
// name, category, address, lat?, lng?, needs (kode dipisah koma / array), facilities (JSON [{type,note}]), photo?
router.post('/', auth, upload.single('photo'), wrap(async (req, res) => {
  const b = req.body;
  const name = str(b.name), category = str(b.category), address = str(b.address);
  const errors = {};
  if (name.length < 3) errors.name = 'Nama tempat minimal 3 karakter.';
  if (!category) errors.category = 'Pilih kategori.';
  if (address.length < 5) errors.address = 'Tulis alamat dengan jelas, minimal 5 karakter.';

  const needsReq = toList(b.needs).map(String);
  const facReq = toList(b.facilities).map((f) =>
    typeof f === 'string' ? { type: f, note: '' } : { type: str(f.type), note: str(f.note) });
  if (!facReq.length) errors.facilities = 'Pilih minimal satu fasilitas.';
  if (Object.keys(errors).length) throw bad('Data tempat belum lengkap.', errors);

  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const validNeeds = (await client.query('SELECT code FROM access_needs')).rows.map((r) => r.code);
    const needs = needsReq.filter((n) => validNeeds.includes(n));

    const types = (await client.query('SELECT id, lower(name) AS name FROM facility_types')).rows;
    const facilities = facReq.map((f) => {
      const t = types.find((x) => x.name === f.type.toLowerCase());
      if (!t) throw bad(`Jenis fasilitas tidak dikenal: ${f.type}`);
      return { type_id: t.id, note: f.note };
    });

    // Tanpa koordinat (belum ada peta asli di aplikasi) -> letakkan di sekitar pusat kota.
    const ins = await client.query(
      `INSERT INTO places (name, category, address, lat, lng, verified, photo_url, created_by)
       VALUES ($1, $2, $3, $4, $5, FALSE, $6, $7) RETURNING id`,
      [name, category, address, num(b.lat) ?? -7.2575, num(b.lng) ?? 112.7521, photoPath(req), req.user.id]
    );
    const id = ins.rows[0].id;
    if (num(b.lat) == null || num(b.lng) == null) {
      await client.query('UPDATE places SET lat = $2, lng = $3 WHERE id = $1', [
        id,
        -7.2575 + (((id * 37) % 100) - 50) / 1200,
        112.7521 + (((id * 53) % 100) - 50) / 1500,
      ]);
    }
    for (const n of needs) {
      await client.query('INSERT INTO place_needs (place_id, need_code) VALUES ($1, $2)', [id, n]);
    }
    for (const f of facilities) {
      await client.query(
        `INSERT INTO facilities (place_id, type_id, note, cond, status, photo_url, submitted_by)
         VALUES ($1, $2, $3, 'baik', 'pending', $4, $5)`,
        [id, f.type_id, f.note, photoPath(req), req.user.id]
      );
    }
    await client.query('COMMIT');
    res.status(201).json({ data: await findPlace(req, id) });
  } catch (e) {
    await client.query('ROLLBACK');
    throw e;
  } finally {
    client.release();
  }
}));

// POST /api/places/:id/reviews  {rating 1-5, comment}  (satu ulasan per pengguna; mengirim lagi = memperbarui)
router.post('/:id(\\d+)/reviews', auth, wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const rating = parseInt(req.body.rating, 10);
  const comment = str(req.body.comment).slice(0, 1000);
  if (!(rating >= 1 && rating <= 5)) throw bad('Pilih rating 1 sampai 5.', { rating: 'Pilih rating dulu.' });
  const exists = await query('SELECT 1 FROM places WHERE id = $1', [id]);
  if (!exists.rows.length) throw new HttpError(404, 'Tempat tidak ditemukan.');
  await query(
    `INSERT INTO reviews (place_id, user_id, rating, comment) VALUES ($1, $2, $3, $4)
     ON CONFLICT (place_id, user_id)
     DO UPDATE SET rating = EXCLUDED.rating, comment = EXCLUDED.comment, created_at = now()`,
    [id, req.user.id, rating, comment || 'Tanpa komentar.']
  );
  res.status(201).json({ data: await findPlace(req, id) });
}));

// POST /api/places/:id/favorite  -> {is_favorite}
router.post('/:id(\\d+)/favorite', auth, wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const exists = await query('SELECT 1 FROM places WHERE id = $1', [id]);
  if (!exists.rows.length) throw new HttpError(404, 'Tempat tidak ditemukan.');
  const del = await query('DELETE FROM favorites WHERE user_id = $1 AND place_id = $2', [req.user.id, id]);
  if (del.rowCount > 0) return res.json({ is_favorite: false });
  await query('INSERT INTO favorites (user_id, place_id) VALUES ($1, $2)', [req.user.id, id]);
  res.json({ is_favorite: true });
}));

module.exports = router;
