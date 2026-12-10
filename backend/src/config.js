require('dotenv').config();

const config = {
  port: parseInt(process.env.PORT || '3000', 10),
  db: {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432', 10),
    database: process.env.DB_NAME || 'aksesku',
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || '',
  },
  jwtSecret: process.env.JWT_SECRET || 'dev-secret-ubah-di-produksi',
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '7d',
  publicUrl: (process.env.PUBLIC_URL || '').replace(/\/$/, ''),
  corsOrigin: process.env.CORS_ORIGIN || '*',
  maxUploadBytes: 4 * 1024 * 1024,
};

if (process.env.NODE_ENV === 'production' && config.jwtSecret === 'dev-secret-ubah-di-produksi') {
  throw new Error('JWT_SECRET wajib diisi di production.');
}
module.exports = config;
