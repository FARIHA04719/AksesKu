const router = require('express').Router();
const { query } = require('../db');
const { auth, adminOnly } = require('../middleware/auth');
const { HttpError, bad, wrap, absUrl, str } = require('../utils');
const { REPORT_SELECT, reportJson } = require('../services/reports');

router.use(auth, adminOnly);

// GET /api/admin/stats
router.get('/stats', wrap(async (_req, res) => {
  const one = async (sql) => parseInt((await query(sql)).rows[0].n, 10);
  const top = await query(
    `SELECT p.name AS place, COUNT(*)::int AS count
       FROM reports r JOIN places p ON p.id = r.place_id
      GROUP BY p.name ORDER BY count DESC, p.name LIMIT 4`);
  res.json({
    places: await one('SELECT COUNT(*) AS n FROM places'),
    facilities: await one(`SELECT COUNT(*) AS n FROM facilities WHERE status = 'verified'`),
    pending: await one(`SELECT COUNT(*) AS n FROM facilities WHERE status = 'pending'`),
    open_reports: await one(`SELECT COUNT(*) AS n FROM reports WHERE status NOT IN ('selesai', 'ditolak')`),
    top_reported: top.rows,
  });
}));

// GET /api/admin/facilities/pending
router.get('/facilities/pending', wrap(async (req, res) => {
  const { rows } = await query(
    `SELECT f.id, f.place_id, t.name AS type, p.name AS place, COALESCE(u.name, '-') AS by,
            f.created_at, f.note AS desc, f.cond, f.photo_url
       FROM facilities f
       JOIN facility_types t ON t.id = f.type_id
       JOIN places p ON p.id = f.place_id
       LEFT JOIN users u ON u.id = f.submitted_by
      WHERE f.status = 'pending' ORDER BY f.created_at DESC`);
  res.json({ data: rows.map((r) => ({ ...r, photo_url: absUrl(req, r.photo_url) })) });
}));

// PUT /api/admin/facilities/:id/verify
router.put('/facilities/:id(\\d+)/verify', wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const { rows } = await query(
    `UPDATE facilities SET status = 'verified', verified_at = now()
      WHERE id = $1 AND status = 'pending' RETURNING place_id, photo_url`, [id]);
  if (!rows.length) throw new HttpError(404, 'Data tidak ditemukan atau sudah diperiksa.');
  await query(
    `UPDATE places SET verified = TRUE, last_checked_at = now(), photo_url = COALESCE(photo_url, $2) WHERE id = $1`,
    [rows[0].place_id, rows[0].photo_url]);
  res.json({ ok: true });
}));

// PUT /api/admin/facilities/:id/reject  {reason?}
router.put('/facilities/:id(\\d+)/reject', wrap(async (req, res) => {
  const { rowCount } = await query(
    `UPDATE facilities SET status = 'rejected', reject_reason = $2 WHERE id = $1 AND status = 'pending'`,
    [parseInt(req.params.id, 10), str(req.body.reason) || null]);
  if (!rowCount) throw new HttpError(404, 'Data tidak ditemukan atau sudah diperiksa.');
  res.json({ ok: true });
}));

// GET /api/admin/reports?status=
router.get('/reports', wrap(async (req, res) => {
  const status = str(req.query.status);
  const { rows } = await query(
    `${REPORT_SELECT} ${status ? 'WHERE r.status = $1' : ''} ORDER BY r.created_at DESC`,
    status ? [status] : []);
  res.json({ data: rows.map((r) => reportJson(req, r)) });
}));

// PUT /api/admin/reports/:id/status  {status, note?}
const STATUSES = ['dikirim', 'diverifikasi', 'diteruskan', 'selesai', 'ditolak'];
router.put('/reports/:id(\\d+)/status', wrap(async (req, res) => {
  const status = str(req.body.status);
  if (!STATUSES.includes(status)) throw bad('Status tidak valid.', { status: `Pilih salah satu: ${STATUSES.join(', ')}` });
  const note = str(req.body.note) || null;
  const { rows } = await query(
    `UPDATE reports SET status = $2, admin_note = COALESCE($3, admin_note), updated_at = now()
      WHERE id = $1 RETURNING id, facility_id, problem`, [parseInt(req.params.id, 10), status, note]);
  if (!rows.length) throw new HttpError(404, 'Laporan tidak ditemukan.');
  // Sinkron dengan teks di aplikasi: "Diverifikasi" -> fasilitas jadi Rusak/Tidak ada, "Selesai" -> kembali Baik.
  const { facility_id: fid, problem } = rows[0];
  if (fid && status === 'diverifikasi' && problem !== 'other') {
    await query('UPDATE facilities SET cond = $2 WHERE id = $1', [fid, problem === 'missing' ? 'tidak_ada' : 'rusak']);
  } else if (fid && status === 'selesai') {
    await query(`UPDATE facilities SET cond = 'baik' WHERE id = $1`, [fid]);
  }
  const full = await query(`${REPORT_SELECT} WHERE r.id = $1`, [rows[0].id]);
  res.json({ data: reportJson(req, full.rows[0]) });
}));

module.exports = router;
