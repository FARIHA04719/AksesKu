// Membuat tabel dari db/schema.sql.  Pakai --reset untuk menghapus semua tabel lebih dulu.
const fs = require('fs');
const path = require('path');
const { pool } = require('../src/db');

(async () => {
  try {
    if (process.argv.includes('--reset')) {
      await pool.query(`DROP TABLE IF EXISTS reports, favorites, reviews, facilities, place_needs,
                        places, facility_types, access_needs, users CASCADE`);
      console.log('Tabel lama dihapus.');
    }
    const sql = fs.readFileSync(path.join(__dirname, '..', 'db', 'schema.sql'), 'utf8');
    await pool.query(sql);
    console.log('Skema siap (9 tabel).');
  } catch (e) {
    console.error('Gagal membuat skema:', e.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
