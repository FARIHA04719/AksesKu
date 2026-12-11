const { query } = require('../db');
const { absUrl, checkedText } = require('../utils');

const HAVERSINE = (a, b) =>
  `6371 * acos(least(1, cos(radians(${a})) * cos(radians(p.lat)) * cos(radians(p.lng) - radians(${b})) + sin(radians(${a})) * sin(radians(p.lat))))`;

/**
 * Ambil tempat beserta kebutuhan, fasilitas terverifikasi, dan ulasan.
 * opts: { id, q, need, type, lat, lng }
 */
async function findPlaces(req, opts = {}) {
  const params = [];
  const where = [];
  const add = (v) => { params.push(v); return `$${params.length}`; };

  if (opts.id) where.push(`p.id = ${add(opts.id)}`);
  if (opts.q) {
    const p = add(`%${opts.q}%`);
    where.push(`(p.name ILIKE ${p} OR p.address ILIKE ${p})`);
  }
  if (opts.need) {
    where.push(`EXISTS (SELECT 1 FROM place_needs pn WHERE pn.place_id = p.id AND pn.need_code = ${add(opts.need)})`);
  }
  if (opts.type) {
    where.push(`EXISTS (SELECT 1 FROM facilities f JOIN facility_types t ON t.id = f.type_id
                        WHERE f.place_id = p.id AND f.status = 'verified' AND t.name = ${add(opts.type)})`);
  }
  let dist = 'NULL::float';
  let order = 'p.name';
  if (opts.lat != null && opts.lng != null) {
    const a = add(opts.lat);
    const b = add(opts.lng);
    dist = HAVERSINE(a, b);
    order = 'distance_km';
  }

  const { rows } = await query(
    `SELECT p.id, p.name, p.category, p.address, p.lat, p.lng, p.verified, p.last_checked_at, p.photo_url,
            COALESCE(r.avg, 0)::float AS rating, COALESCE(r.cnt, 0)::int AS review_count,
            ${dist} AS distance_km
       FROM places p
       LEFT JOIN (SELECT place_id, AVG(rating) AS avg, COUNT(*) AS cnt FROM reviews GROUP BY place_id) r
              ON r.place_id = p.id
      ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
      ORDER BY ${order}`,
    params
  );
  if (!rows.length) return [];
  const ids = rows.map((r) => r.id);

  const [needs, facs, revs] = await Promise.all([
    query('SELECT place_id, need_code FROM place_needs WHERE place_id = ANY($1) ORDER BY need_code', [ids]),
    query(
      `SELECT f.id, f.place_id, t.name AS type, f.note, f.cond
         FROM facilities f JOIN facility_types t ON t.id = f.type_id
        WHERE f.place_id = ANY($1) AND f.status = 'verified' ORDER BY f.id`,
      [ids]
    ),
    query(
      `SELECT v.id, v.place_id, u.name, v.rating, v.comment AS text, v.created_at
         FROM reviews v JOIN users u ON u.id = v.user_id
        WHERE v.place_id = ANY($1) ORDER BY v.created_at DESC`,
      [ids]
    ),
  ]);
  const group = (list) => list.reduce((m, r) => ((m[r.place_id] = m[r.place_id] || []).push(r), m), {});
  const gNeeds = group(needs.rows), gFacs = group(facs.rows), gRevs = group(revs.rows);

  return rows.map((r) => ({
    id: r.id,
    name: r.name,
    category: r.category,
    address: r.address,
    lat: r.lat,
    lng: r.lng,
    verified: r.verified,
    checked: checkedText(r.last_checked_at),
    photo_url: absUrl(req, r.photo_url),
    rating: Math.round(r.rating * 10) / 10,
    review_count: r.review_count,
    distance_km: r.distance_km == null ? null : Math.round(r.distance_km * 10) / 10,
    needs: (gNeeds[r.id] || []).map((n) => n.need_code),
    facilities: (gFacs[r.id] || []).map((f) => ({ id: f.id, type: f.type, note: f.note, cond: f.cond })),
    reviews: (gRevs[r.id] || []).map((v) => ({
      id: v.id, name: v.name, rating: v.rating, text: v.text, created_at: v.created_at,
    })),
  }));
}

async function findPlace(req, id) {
  const list = await findPlaces(req, { id });
  return list[0] || null;
}

module.exports = { findPlaces, findPlace };
