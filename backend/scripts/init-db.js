// Membuat database (jika belum ada), tabel, dan data awal.
//   npm run db:init      -> skema + data awal
//   npm run db:schema    -> hanya skema (tabel kosong)
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const { Client } = require('pg');
const { config } = require('../src/db');
const { seed } = require('./seed');

async function ensureDatabase() {
  const admin = new Client({ ...config, database: 'postgres' });
  await admin.connect();
  try {
    const r = await admin.query('SELECT 1 FROM pg_database WHERE datname = $1', [config.database]);
    if (!r.rowCount) {
      await admin.query(`CREATE DATABASE "${config.database.replace(/"/g, '')}"`);
      console.log(`Database "${config.database}" dibuat.`);
    }
  } finally {
    await admin.end();
  }
}

(async () => {
  const schemaOnly = process.argv.includes('--schema-only');
  try {
    await ensureDatabase();
    const db = new Client(config);
    await db.connect();
    try {
      await db.query(fs.readFileSync(path.join(__dirname, '..', 'database', 'schema.sql'), 'utf8'));
      console.log('Tabel dibuat.');
      if (!schemaOnly) {
        await db.query('BEGIN');
        await seed(db);
        await db.query('COMMIT');
        console.log('Data awal dimasukkan. Akun demo: admin@aksesku.test / user@aksesku.test, kata sandi: password123');
      }
    } catch (e) {
      await db.query('ROLLBACK').catch(() => {});
      throw e;
    } finally {
      await db.end();
    }
    console.log('Selesai.');
  } catch (e) {
    console.error('\nGagal menyiapkan database:', e.message);
    console.error('Periksa DB_USER / DB_PASSWORD / DB_HOST di file .env dan pastikan PostgreSQL berjalan.\n');
    process.exit(1);
  }
})();
