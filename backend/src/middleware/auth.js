const jwt = require('jsonwebtoken');
const config = require('../config');
const { query } = require('../db');
const { HttpError, wrap } = require('../utils');

const sign = (user) =>
  jwt.sign({ sub: user.id, role: user.role }, config.jwtSecret, { expiresIn: config.jwtExpiresIn });

async function loadUser(req) {
  const h = req.headers.authorization || '';
  const m = /^Bearer (.+)$/i.exec(h);
  if (!m) return null;
  let payload;
  try {
    payload = jwt.verify(m[1], config.jwtSecret);
  } catch (_) {
    throw new HttpError(401, 'Sesi berakhir. Silakan masuk lagi.');
  }
  const { rows } = await query('SELECT id, name, username, email, role FROM users WHERE id = $1', [payload.sub]);
  if (!rows[0]) throw new HttpError(401, 'Akun tidak ditemukan. Silakan masuk lagi.');
  return rows[0];
}

/** Wajib login. */
const auth = wrap(async (req, _res, next) => {
  const u = await loadUser(req);
  if (!u) throw new HttpError(401, 'Masuk dulu untuk melakukan ini.');
  req.user = u;
  next();
});

/** Boleh tanpa login; jika ada token valid, req.user terisi. */
const optionalAuth = wrap(async (req, _res, next) => {
  req.user = await loadUser(req);
  next();
});

const adminOnly = (req, _res, next) => {
  if (!req.user || req.user.role !== 'admin') return next(new HttpError(403, 'Hanya admin yang boleh melakukan ini.'));
  next();
};

module.exports = { sign, auth, optionalAuth, adminOnly };
