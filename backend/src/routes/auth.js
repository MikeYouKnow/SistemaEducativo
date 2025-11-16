import express from 'express';
import jwt from 'jsonwebtoken';
import { requireAuth } from '../middleware/auth.js';
import { pool } from '../db.js';

const router = express.Router();

router.post('/register', async (req, res) => {
  const { username, email, password, rol = 'Estudiante' } = req.body;

  if (!username || !email || !password) {
    return res.status(400).json({ message: 'username, email y password son obligatorios' });
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    const userResult = await client.query(
      `INSERT INTO seguridad.usuarios(nombre_usuario, correo_electronico, contrasena_hash)
       VALUES ($1, $2, $3)
       RETURNING id_usuario, nombre_usuario, correo_electronico`,
      [username, email, password],
    );

    const user = userResult.rows[0];

    const roleResult = await client.query(
      'SELECT id_rol FROM seguridad.roles WHERE nombre_rol = $1 LIMIT 1',
      [rol],
    );

    if (!roleResult.rowCount) {
      throw new Error(`El rol ${rol} no existe`);
    }

    await client.query(
      'INSERT INTO seguridad.usuario_rol(id_usuario, id_rol) VALUES ($1, $2) ON CONFLICT DO NOTHING',
      [user.id_usuario, roleResult.rows[0].id_rol],
    );

    await client.query('COMMIT');
    return res.status(201).json({
      message: 'Usuario creado',
      user: { id: user.id_usuario, username: user.nombre_usuario, email: user.correo_electronico, roles: [rol] },
    });
  } catch (error) {
    await client.query('ROLLBACK');
    console.error(error);
    return res.status(500).json({ message: 'No se pudo crear el usuario', detail: error.message });
  } finally {
    client.release();
  }
});

router.post('/login', async (req, res) => {
  const { identifier, password } = req.body;
  if (!identifier || !password) {
    return res.status(400).json({ message: 'identifier y password son requeridos' });
  }

  try {
    const authResult = await pool.query(
      'SELECT * FROM seguridad.autenticar($1, $2, $3::inet, $4)',
      [identifier, password, req.ip, req.headers['user-agent'] || null],
    );

    const authRow = authResult.rows[0];
    if (!authRow?.exitoso) {
      return res.status(401).json({ message: 'Credenciales inválidas' });
    }

    const sessionResult = await pool.query(
      'SELECT * FROM seguridad.crear_sesion($1, NOW() + INTERVAL \''2 hours\'', $2::inet, $3)',
      [authRow.id_usuario, req.ip, req.headers['user-agent'] || null],
    );

    const session = sessionResult.rows[0];
    const token = jwt.sign(
      {
        userId: authRow.id_usuario,
        username: authRow.nombre_usuario,
        roles: authRow.roles,
        sessionId: session?.id_sesion,
      },
      process.env.JWT_SECRET,
      { expiresIn: '2h' },
    );

    return res.json({
      user: {
        id: authRow.id_usuario,
        username: authRow.nombre_usuario,
        email: authRow.correo_electronico,
        roles: authRow.roles,
      },
      token,
      dbSessionToken: session?.token,
      expiresAt: session?.expira_en,
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Error al autenticar', detail: error.message });
  }
});

router.get('/me', requireAuth, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT u.id_usuario, u.nombre_usuario, u.correo_electronico,
              COALESCE(ARRAY_AGG(r.nombre_rol ORDER BY r.nombre_rol) FILTER (WHERE r.nombre_rol IS NOT NULL), ARRAY[]::TEXT[]) AS roles
       FROM seguridad.usuarios u
       LEFT JOIN seguridad.usuario_rol ur ON ur.id_usuario = u.id_usuario
       LEFT JOIN seguridad.roles r ON r.id_rol = ur.id_rol
       WHERE u.id_usuario = $1
       GROUP BY u.id_usuario, u.nombre_usuario, u.correo_electronico`,
      [req.user.userId],
    );

    if (!result.rowCount) {
      return res.status(404).json({ message: 'Usuario no encontrado' });
    }

    const row = result.rows[0];
    return res.json({
      user: {
        id: row.id_usuario,
        username: row.nombre_usuario,
        email: row.correo_electronico,
        roles: row.roles,
      },
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'No se pudo cargar el perfil', detail: error.message });
  }
});

export default router;
