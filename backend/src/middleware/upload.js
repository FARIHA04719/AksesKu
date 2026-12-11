const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const multer = require('multer');
const config = require('../config');
const { HttpError } = require('../utils');

const dir = path.join(__dirname, '..', '..', 'uploads');
fs.mkdirSync(dir, { recursive: true });

const ALLOWED = new Set(['.jpg', '.jpeg', '.png', '.webp', '.gif']);

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, dir),
  filename: (_req, file, cb) =>
    cb(null, crypto.randomBytes(12).toString('hex') + path.extname(file.originalname).toLowerCase()),
});

// Jenis berkas dicek dari ekstensi (klien Flutter tidak selalu mengirim mimetype yang benar).
const upload = multer({
  storage,
  limits: { fileSize: config.maxUploadBytes, files: 1 },
  fileFilter: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    if (!ALLOWED.has(ext)) return cb(new HttpError(422, 'Foto harus berformat JPG, PNG, WEBP, atau GIF.'));
    cb(null, true);
  },
});

/** Path publik dari berkas yang baru diunggah (atau null). */
const photoPath = (req) => (req.file ? `/uploads/${req.file.filename}` : null);

module.exports = { upload, photoPath, uploadDir: dir };
