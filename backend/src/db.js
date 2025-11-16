import pg from 'pg';
import dotenv from 'dotenv';

dotenv.config();

const { Pool } = pg;

if (!process.env.DATABASE_URL) {
  console.warn('ADVERTENCIA: DATABASE_URL no está definida. Configura el archivo .env');
}

export const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.DATABASE_URL?.includes('sslmode=require')
    ? { rejectUnauthorized: false }
    : undefined,
});

export async function pingDatabase() {
  const client = await pool.connect();
  try {
    const res = await client.query('SELECT NOW() AS ahora');
    return res.rows[0]?.ahora;
  } finally {
    client.release();
  }
}
