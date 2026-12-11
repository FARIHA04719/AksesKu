const router = require('express').Router();
const { query } = require('../db');
const { auth } = require('../middleware/auth');
const { upload, photoPath } = require('../middleware/upload');
const { HttpError, bad, wrap, str } = require('../utils');
const { REPORT_SELECT, reportJson } = require('../services/reports');

const PROBLEMS = ['damaged', 'missing', 'other'];

// POST /api/reports (multipart) place_id, facility_id?, facility_type?, problem, description (min 10), photo?
router.post('/', auth, upload.single('photo'), wrap(async (req, res) => {
  const placeId = parseInt(req.body.place_id, 10);
  const facilityId = req.body.facility_id ? parseInt(req.body.facility_id, 10) : null;
  const problem = str(req.body.problem) || 'damaged';
  const description = str(req.body.description);
  const errors = {};
  if (!PROBLEMS.includes(problem)) errors.problem = 'Pilih jenis masalah.';
  if (description.length < 10) errors.description = `Tulis minimal 10 karakter. Kurang ${10 - description.length} lagi.`;
  if (Object.keys(errors).length) throw bad('Laporan belum lengkap.', errors);

  const place = await query('SELECT 1 FROM places WHERE id = $1', [placeId]);
  if (!place.rows.length) throw new HttpError(404, 'Tempat tidak ditemukan.');

  let facilityType = str(req.body.facility_type);
  if (facilityId) {
    const f = await query(
      `SELECT t.name FROM facilities f JOIN facility_types t ON t.id = f.type_id
        WHERE f.id = $1 AND f.place_id = $2`, [facilityId, placeId]);
    if (!f.rows.length) throw bad('Fasilitas tidak ditemukan di tempat ini.');
    facilityType = f.rows[0].name;
  }
  if (!facilityType) throw bad('Sebutkan fasilitas yang dilaporkan.', { facility_type: 'Wajib diisi.' });

  const { rows } = await query(
    `INSERT INTO reports (place_id, facility_id, facility_type, problem, description, photo_url, user_id)
     VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id`,
    [placeId, facilityId, facilityType, problem, description.slice(0, 1000), photoPath(req), req.user.id]
  );
  const full = await query(`${REPORT_SELECT} WHERE r.id = $1`, [rows[0].id]);
  res.status(201).json({ data: reportJson(req, full.rows[0]) });
}));

module.exports = router;
