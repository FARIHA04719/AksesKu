const router = require('express').Router();
const { query } = require('../db');
const { auth } = require('../middleware/auth');
const { upload, photoPath } = require('../middleware/upload');
const { HttpError, bad, wrap, str } = require('../utils');

// POST /api/facilities  (multipart) place_id, type, description?, cond (baik|rusak), photo?
// Status awal "pending": menunggu persetujuan admin.
router.post('/', auth, upload.single('photo'), wrap(async (req, res) => {
  const placeId = parseInt(req.body.place_id, 10);
  const typeName = str(req.body.type);
  const cond = str(req.body.cond || req.body.condition) || 'baik';
  if (!['baik', 'rusak'].includes(cond)) throw bad('Kondisi harus baik atau rusak.', { cond: 'Pilih Baik atau Rusak.' });

  const place = await query('SELECT 1 FROM places WHERE id = $1', [placeId]);
  if (!place.rows.length) throw new HttpError(404, 'Tempat tidak ditemukan.');
  const type = await query('SELECT id FROM facility_types WHERE lower(name) = lower($1)', [typeName]);
  if (!type.rows.length) throw bad('Jenis fasilitas tidak dikenal.', { type: 'Pilih jenis fasilitas.' });

  const { rows } = await query(
    `INSERT INTO facilities (place_id, type_id, note, cond, status, photo_url, submitted_by)
     VALUES ($1, $2, $3, $4, 'pending', $5, $6) RETURNING id`,
    [placeId, type.rows[0].id, str(req.body.description).slice(0, 1000) || 'Tanpa keterangan.', cond, photoPath(req), req.user.id]
  );
  res.status(201).json({ data: { id: rows[0].id, status: 'pending' } });
}));

module.exports = router;
