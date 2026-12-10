const app = require('./app');
const config = require('./config');
const { pool } = require('./db');

(async () => {
  try {
    await pool.query('SELECT 1');
  } catch (e) {
    console.error('Tidak bisa terhubung ke PostgreSQL:', e.message);
    console.error('Periksa DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD di file .env');
    process.exit(1);
  }
  app.listen(config.port, '0.0.0.0', () => {
    console.log(`AksesKu API berjalan di http://localhost:${config.port}/api  (cek: /api/health)`);
  });
})();
