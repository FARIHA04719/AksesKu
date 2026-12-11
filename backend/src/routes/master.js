const router = require('express').Router();
const { query } = require('../db');
const { asyncHandler } = require('../utils');

const CATEGORIES = ['Mal', 'Taman', 'Rumah sakit', 'Kampus', 'Stasiun',
  'Kantor pemerintah', 'Pusat layanan', 'Perpustakaan', 'Lainnya'];

// GET /api/master  -> data master untuk form dan filter
router.get('/master', asyncHandler(async (_req, res) => {
  const needs = (await query('SELECT code, label FROM access_needs ORDER BY id')).rows;
  const types = (await query(
    `SELECT ft.id, ft.name, ft.icon_key,
            COALESCE(json_agg(an.code ORDER BY an.id) FILTER (WHERE an.code IS NOT NULL), '[]') AS needs
     FROM facility_types ft
     LEFT JOIN facility_type_access_need x ON x.facility_type_id = ft.id
     LEFT JOIN access_needs an ON an.id = x.access_need_id
     GROUP BY ft.id ORDER BY ft.id`)).rows;
  res.json({ access_needs: needs, facility_types: types, categories: CATEGORIES });
}));

module.exports = router;
module.exports.CATEGORIES = CATEGORIES;
