const express = require('express');
const cors = require('cors');
const config = require('./config');
const { uploadDir } = require('./middleware/upload');
const { HttpError } = require('./utils');

const app = express();
app.disable('x-powered-by');
app.use(cors({ origin: config.corsOrigin === '*' ? true : config.corsOrigin.split(',').map((s) => s.trim()) }));
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(uploadDir, { maxAge: '7d' }));

app.get('/api/health', (_req, res) => res.json({ ok: true, name: 'AksesKu API', time: new Date().toISOString() }));
app.use('/api/auth', require('./routes/auth'));
app.use('/api/places', require('./routes/places'));
app.use('/api/facilities', require('./routes/facilities'));
app.use('/api/reports', require('./routes/reports'));
app.use('/api/admin', require('./routes/admin'));
app.use('/api', require('./routes/me'));

app.use((_req, _res, next) => next(new HttpError(404, 'Alamat tidak ditemukan.')));

// eslint-disable-next-line no-unused-vars
app.use((err, _req, res, _next) => {
  if (err.code === 'LIMIT_FILE_SIZE') {
    return res.status(413).json({ message: 'Foto lebih dari 4 MB. Pilih foto yang lebih kecil.' });
  }
  if (err.type === 'entity.parse.failed') return res.status(400).json({ message: 'Format data tidak valid.' });
  if (err.status) return res.status(err.status).json({ message: err.message, errors: err.errors });
  console.error(err);
  res.status(500).json({ message: 'Terjadi kesalahan di server. Coba lagi nanti.' });
});

module.exports = app;
