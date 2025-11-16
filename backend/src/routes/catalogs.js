import express from 'express';
import { pool } from '../db.js';
import { requireAuth } from '../middleware/auth.js';

const router = express.Router();

router.get('/carreras', requireAuth, async (_req, res) => {
  try {
    const result = await pool.query(
      'SELECT clave, nombre FROM planes.carrera ORDER BY clave',
    );
    return res.json({ carreras: result.rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'No se pudieron cargar las carreras', detail: error.message });
  }
});

router.get('/carreras/:clave/plan', requireAuth, async (req, res) => {
  const { clave } = req.params;
  try {
    const result = await pool.query(
      `SELECT carrera_clave, carrera_nombre, materia_clave, materia_nombre, semestre, horas_totales, aula_especial
       FROM planes.vw_plan_por_carrera
       WHERE carrera_clave = $1
       ORDER BY semestre, materia_clave`,
      [clave],
    );

    if (!result.rowCount) {
      return res.status(404).json({ message: 'No existe el plan para la carrera indicada' });
    }

    return res.json({ plan: result.rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'No se pudo consultar el plan', detail: error.message });
  }
});

router.get('/alumnos/:numeroControl/resumen', requireAuth, async (req, res) => {
  const { numeroControl } = req.params;
  try {
    const estudianteResult = await pool.query(
      `SELECT a.numero_control, a.nombre, a.apellido_paterno, a.apellido_materno,
              c.correo_institucional, c.correo_personal, c.telefono, c.direccion
       FROM academico.alumnos a
       LEFT JOIN academico.contacto c ON c.numero_control = a.numero_control
       WHERE a.numero_control = $1`,
      [numeroControl],
    );

    if (!estudianteResult.rowCount) {
      return res.status(404).json({ message: 'Alumno no encontrado' });
    }

    const cursosResult = await pool.query(
      `SELECT m.nombre AS materia, m.clave AS materia_clave, ma.ciclo, ai.calificacion
       FROM academico.alumno_inscripcion ai
       JOIN planes.materia_alta ma ON ma.materia_alta_id = ai.fk_materia_alta
       JOIN planes.carrera_materia cm ON cm.carrera_materia_id = ma.carrera_materia_id
       JOIN planes.materia m ON m.materia_id = cm.materia_id
       WHERE ai.fk_alumno = $1
       ORDER BY ma.ciclo, m.nombre`,
      [numeroControl],
    );

    return res.json({
      alumno: estudianteResult.rows[0],
      inscripciones: cursosResult.rows,
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'No se pudo cargar la ficha del alumno', detail: error.message });
  }
});

export default router;
