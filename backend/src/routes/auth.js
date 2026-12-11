const router = require('express').Router();
const bcrypt = require('bcryptjs');
const { query } = require('../db');
const { sign, auth } = require('../middleware/auth');
const { HttpError, bad, wrap, isEmail, str } = require('../utils');

const publicUser = (u) => ({ id: u.id, name: u.name, username: u.username, email: u.email, role: u.role });

async function uniqueUsername(email) {
  const base = (email.split('@')[0].toLowerCase().replace(/[^a-z0-9_]/g, '') || 'user').slice(0, 30);
  let name = base;
  for (let i = 0; i < 20; i++) {
    const { rows } = await query('SELECT 1 FROM users WHERE username = $1', [name]);
    if (!rows.length) return name;
    name = base + Math.floor(100 + Math.random() * 900);
  }
  return base + Date.now();
}

// POST /api/auth/register  {name, email, password}
router.post('/register', wrap(async (req, res) => {
  const name = str(req.body.name);
  const email = str(req.body.email).toLowerCase();
  const password = typeof req.body.password === 'string' ? req.body.password : '';
  const errors = {};
  if (name.length < 2) errors.name = 'Nama minimal 2 karakter.';
  if (!isEmail(email)) errors.email = 'Tulis email dengan benar, contoh: nama@email.com';
  if (password.length < 8) errors.password = 'Kata sandi minimal 8 karakter.';
  if (Object.keys(errors).length) throw bad('Data pendaftaran belum benar.', errors);

  const exists = await query('SELECT 1 FROM users WHERE lower(email) = $1', [email]);
  if (exists.rows.length) throw bad('Email sudah terdaftar. Coba masuk.', { email: 'Email sudah terdaftar.' });

  const hash = await bcrypt.hash(password, 10);
  const username = await uniqueUsername(email);
  const { rows } = await query(
    `INSERT INTO users (name, username, email, password_hash) VALUES ($1, $2, $3, $4)
     RETURNING id, name, username, email, role`,
    [name, username, email, hash]
  );
  res.status(201).json({ user: publicUser(rows[0]), token: sign(rows[0]) });
}));

// POST /api/auth/login  {login (email atau username), password, role?: 'user'|'admin'}
router.post('/login', wrap(async (req, res) => {
  const login = str(req.body.login || req.body.email || req.body.username).toLowerCase();
  const password = typeof req.body.password === 'string' ? req.body.password : '';
  if (!login || !password) throw bad('Isi email/username dan kata sandi.');
  const { rows } = await query(
    'SELECT * FROM users WHERE lower(email) = $1 OR lower(username) = $1 LIMIT 1', [login]);
  const u = rows[0];
  if (!u || !(await bcrypt.compare(password, u.password_hash))) {
    throw new HttpError(401, 'Email/username atau kata sandi salah. Periksa lagi, lalu coba masuk.');
  }
  // Jalur masuk terpisah: tab "Pengguna" hanya untuk akun user, tab "Admin" hanya untuk akun admin.
  const via = str(req.body.role);
  if (via === 'admin' && u.role !== 'admin') {
    throw new HttpError(403, 'Akun ini bukan akun admin. Masuk lewat tab Pengguna.');
  }
  if (via === 'user' && u.role === 'admin') {
    throw new HttpError(403, 'Ini akun admin. Masuk lewat tab Admin.');
  }
  res.json({ user: publicUser(u), token: sign(u) });
}));

// GET /api/auth/me
router.get('/me', auth, (req, res) => res.json({ user: publicUser(req.user) }));

module.exports = router;
