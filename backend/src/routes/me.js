const router = require('express').Router();
const { query } = require('../db');
const { auth } = require('../middleware/auth');
const { wrap } = require('../utils');
const { reportJson, REPORT_SELECT } = require('../services/reports');

// GET /api/favorites -> {place_ids: [..]}
router.get('/favorites', auth, wrap(async (req, res) => {
  const { rows } = await query('SELECT place_id FROM favorites WHERE user_id = $1 ORDER BY created_at', [req.user.id]);
  res.json({ place_ids: rows.map((r) => r.place_id) });
}));

// GET /api/my-reports
router.get('/my-reports', auth, wrap(async (req, res) => {
  const { rows } = await query(`${REPORT_SELECT} WHERE r.user_id = $1 ORDER BY r.created_at DESC`, [req.user.id]);
  res.json({ data: rows.map((r) => reportJson(req, r)) });
}));

// GET /api/master -> kebutuhan akses + jenis fasilitas
router.get('/master', wrap(async (_req, res) => {
  const [needs, types] = await Promise.all([
    query('SELECT code, label FROM access_needs ORDER BY code'),
    query('SELECT id, name FROM facility_types ORDER BY id'),
  ]);
  res.json({ access_needs: needs.rows, facility_types: types.rows });
}));

module.exports = router;
