// Mengisi data awal dari db/seed.sql (data dummy aplikasi + akun demo).
const fs = require('fs');
const path = require('path');
const { pool } = require('../src/db');

(async () => {
  try {
    const sql = fs.readFileSync(path.join(__dirname, '..', 'db', 'seed.sql'), 'utf8');
    await pool.query(sql);
    console.log('Data awal terisi. Akun: admin@aksesku.test / admin12345, user@aksesku.test / user12345');
  } catch (e) {
    console.error('Gagal mengisi data:', e.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
