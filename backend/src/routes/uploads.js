const router = require('express').Router();
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');
const multer = require('multer');
const { requireAuth } = require('../middleware/auth');
const { HttpError } = require('../utils');

const dir = path.join(__dirname, '..', '..', 'uploads');
fs.mkdirSync(dir, { recursive: true });

const EXT = { 'image/jpeg': '.jpg', 'image/png': '.png', 'image/webp': '.webp' };

const upload = multer({
  storage: multer.diskStorage({
    destination: dir,
    filename: (_req, file, cb) =>
      cb(null, `${Date.now()}-${crypto.randomBytes(6).toString('hex')}${EXT[file.mimetype] || '.jpg'}`),
  }),
  limits: { fileSize: 4 * 1024 * 1024 }, // maks. 4 MB
  fileFilter: (_req, file, cb) =>
    EXT[file.mimetype] ? cb(null, true) : cb(new HttpError(422, 'Format foto harus JPG, PNG, atau WebP.')),
});

// POST /api/uploads  (multipart, field "photo")  -> {url}
router.post('/uploads', requireAuth, (req, res, next) => {
  upload.single('photo')(req, res, (err) => {
    if (err) {
      if (err.code === 'LIMIT_FILE_SIZE') {
        return next(new HttpError(413, 'Foto lebih dari 4 MB. Pilih foto lain atau kecilkan ukurannya.'));
      }
      return next(err);
    }
    if (!req.file) return next(new HttpError(422, 'Pilih foto dulu.'));
    const base = process.env.PUBLIC_URL || `http://localhost:${process.env.PORT || 3000}`;
    res.status(201).json({ url: `${base}/uploads/${req.file.filename}` });
  });
});

module.exports = router;
