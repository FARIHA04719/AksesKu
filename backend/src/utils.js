const config = require('./config');

/** Galat HTTP dengan pesan yang aman ditampilkan ke pengguna. */
class HttpError extends Error {
  constructor(status, message, errors) {
    super(message);
    this.status = status;
    this.errors = errors;
  }
}
const bad = (message, errors) => new HttpError(422, message, errors);

const wrap = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

/** Alamat absolut untuk berkas unggahan. */
function absUrl(req, p) {
  if (!p) return null;
  if (/^https?:\/\//.test(p)) return p;
  const base = config.publicUrl || `${req.protocol}://${req.get('host')}`;
  return base + p;
}

/** "hari ini", "3 hari lalu", "2 minggu lalu", "belum dicek" (sama dengan teks di aplikasi). */
function checkedText(date) {
  if (!date) return 'belum dicek';
  const days = Math.floor((Date.now() - new Date(date).getTime()) / 86400000);
  if (days <= 0) return 'hari ini';
  if (days < 7) return `${days} hari lalu`;
  if (days < 30) return `${Math.floor(days / 7)} minggu lalu`;
  return `${Math.floor(days / 30)} bulan lalu`;
}

const isEmail = (s) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(s || '');
const str = (v) => (typeof v === 'string' ? v.trim() : '');

/** Terima array, string dipisah koma, atau string JSON array. */
function toList(v) {
  if (Array.isArray(v)) return v;
  if (typeof v !== 'string' || !v.trim()) return [];
  const t = v.trim();
  if (t.startsWith('[')) {
    try { return JSON.parse(t); } catch (_) { return []; }
  }
  return t.split(',').map((s) => s.trim()).filter(Boolean);
}

module.exports = { HttpError, bad, wrap, absUrl, checkedText, isEmail, str, toList };
