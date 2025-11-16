BEGIN;

-- ============================================================
-- 1) RRHH - CATÁLOGOS
-- ============================================================

INSERT INTO rrhh.cat_nacionalidades(nombre)
VALUES ('Mexicana')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO rrhh.cat_sexos(nombre)
VALUES ('Hombre'), ('Mujer')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO rrhh.cat_centros_trabajo(nombre)
VALUES ('Campus Principal')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO rrhh.cat_puestos(clave, nombre, nivel)
VALUES
  ('ADM', 'Administrador del sistema', 'A'),
  ('DOC', 'Docente', 'B'),
  ('BIB', 'Bibliotecario', 'C')
ON CONFLICT (clave) DO NOTHING;

INSERT INTO rrhh.cat_grados_academicos(nombre)
VALUES ('Licenciatura'), ('Maestría')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO rrhh.cat_tipos_documento(nombre)
VALUES ('INE'), ('Título'), ('Cédula profesional')
ON CONFLICT (nombre) DO NOTHING;


-- ============================================================
-- 2) ACADÉMICO - CATÁLOGOS
-- ============================================================

INSERT INTO academico.cat_genero(nombre)
VALUES ('Masculino'), ('Femenino')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_estado_civil(nombre)
VALUES ('Soltero'), ('Casado')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_tenencia_vivienda(nombre)
VALUES ('Propia'), ('Rentada')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_escolaridad(nombre)
VALUES ('Primaria'), ('Secundaria'), ('Bachillerato'), ('Licenciatura')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_ocupacion(nombre)
VALUES ('Estudiante'), ('Empleado'), ('Docente')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_beca(nombre)
VALUES ('Ninguna'), ('Beca institucional')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_campus(nombre)
VALUES ('Campus Mante')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_modalidad(nombre)
VALUES ('Escolarizada')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO academico.cat_estado_inscripcion(nombre)
VALUES ('Inscrito'), ('Baja')
ON CONFLICT (nombre) DO NOTHING;


-- ============================================================
-- 3) INFRAESTRUCTURA - CATÁLOGOS Y EDIFICIOS
-- ============================================================

INSERT INTO infraestructura.tipo_aula(nombre)
VALUES ('Aula teórica'), ('Laboratorio de cómputo'), ('Taller de redes')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO infraestructura.edificio(numero, nombre)
VALUES (1, 'Edificio 1'), (2, 'Edificio 2')
ON CONFLICT (numero) DO NOTHING;


-- ============================================================
-- 4) BIBLIOTECA - CATÁLOGOS
-- ============================================================

INSERT INTO biblioteca.Temas(nombre_tema)
VALUES ('Programación'), ('Bases de Datos')
ON CONFLICT (nombre_tema) DO NOTHING;

INSERT INTO biblioteca.Clasificaciones(codigo_clasificacion, descripcion)
VALUES ('QA76', 'Computación')
ON CONFLICT (codigo_clasificacion) DO NOTHING;

INSERT INTO biblioteca.Editoriales(nombre_editorial, pais)
VALUES ('Pearson', 'México'), ('McGraw-Hill', 'México')
ON CONFLICT (nombre_editorial) DO NOTHING;

INSERT INTO biblioteca.Autores(nombre_autor, nacionalidad)
VALUES ('Andrew S. Tanenbaum', 'Países Bajos'),
       ('Abraham Silberschatz', 'Estados Unidos')
ON CONFLICT (nombre_autor) DO NOTHING;


-- ============================================================
-- 5) SEGURIDAD - ROLES
-- ============================================================

INSERT INTO seguridad.roles(nombre_rol, descripcion)
VALUES
  ('Administrador', 'Administrador del sistema'),
  ('Docente', 'Profesor'),
  ('Estudiante', 'Alumno'),
  ('Bibliotecario', 'Gestor de biblioteca'),
  ('Coordinador', 'Coordinador académico')
ON CONFLICT (nombre_rol) DO NOTHING;


-- ============================================================
-- 6) SEGURIDAD - USUARIOS
-- (El trigger ya hashea la contraseña)
-- ============================================================

INSERT INTO seguridad.usuarios(nombre_usuario, correo_electronico, contrasena_hash)
VALUES
 ('admin1',  'admin@demo.edu.mx',     'Admin123*'),
 ('doc1',    'doc1@demo.edu.mx',       'Docente123*'),
 ('doc2',    'doc2@demo.edu.mx',       'Docente123*'),
 ('coord1',  'coord1@demo.edu.mx',     'Coord123*'),
 ('biblio1', 'biblio1@demo.edu.mx',    'Biblio123*'),
 ('estu1',   '2501E0001@demo.edu.mx',  'Estu123*')
ON CONFLICT (nombre_usuario) DO NOTHING;


-- Roles por usuario
INSERT INTO seguridad.usuario_rol(id_usuario, id_rol)
SELECT u.id_usuario, r.id_rol
FROM seguridad.usuarios u
JOIN seguridad.roles r
ON (
     (u.nombre_usuario='admin1'  AND r.nombre_rol='Administrador') OR
     (u.nombre_usuario='doc1'    AND r.nombre_rol='Docente') OR
     (u.nombre_usuario='doc2'    AND r.nombre_rol='Docente') OR
     (u.nombre_usuario='coord1'  AND r.nombre_rol='Coordinador') OR
     (u.nombre_usuario='biblio1' AND r.nombre_rol='Bibliotecario') OR
     (u.nombre_usuario='estu1'   AND r.nombre_rol='Estudiante')
   )
ON CONFLICT DO NOTHING;


-- ============================================================
-- 7) PERSONAL (ADMIN, DOCENTES, COORDINADOR, BIBLIO)
-- ============================================================

INSERT INTO rrhh.personal(
  nombre, apellido_paterno, apellido_materno,
  fecha_nacimiento, correo_institucional,
  rfc_text, curp_text,
  fk_nacionalidad, fk_centro_trabajo, fk_sexo, fk_estado_civil,
  fk_id_usuario
)
VALUES
('Carlos', 'Admin', 'Demo', '1980-01-01', 'admin@demo.edu.mx',
 'TEST800101ABC', 'TEST800101HDFABC01',
 (SELECT id_nacionalidad FROM rrhh.cat_nacionalidades WHERE nombre='Mexicana'),
 (SELECT id_centro_trabajo FROM rrhh.cat_centros_trabajo LIMIT 1),
 (SELECT id_sexo FROM rrhh.cat_sexos WHERE nombre='Hombre'),
 (SELECT estado_civil_id FROM academico.cat_estado_civil WHERE nombre='Soltero'),
 (SELECT id_usuario FROM seguridad.usuarios WHERE nombre_usuario='admin1')
),
('Juan','Pérez','Lozano','1978-02-10','doc1@demo.edu.mx',
 'PELJ780210XXX','PELJ780210HDFLRN08',
 (SELECT id_nacionalidad FROM rrhh.cat_nacionalidades LIMIT 1),
 (SELECT id_centro_trabajo FROM rrhh.cat_centros_trabajo LIMIT 1),
 (SELECT id_sexo FROM rrhh.cat_sexos LIMIT 1),
 (SELECT estado_civil_id FROM academico.cat_estado_civil LIMIT 1),
 (SELECT id_usuario FROM seguridad.usuarios WHERE nombre_usuario='doc1')
),
('María','Gómez','Ríos','1985-03-15','doc2@demo.edu.mx',
 'GORM850315ABC','GORM850315MDFLRS09',
 (SELECT id_nacionalidad FROM rrhh.cat_nacionalidades LIMIT 1),
 (SELECT id_centro_trabajo FROM rrhh.cat_centros_trabajo LIMIT 1),
 (SELECT id_sexo FROM rrhh.cat_sexos WHERE nombre='Mujer'),
 (SELECT estado_civil_id FROM academico.cat_estado_civil LIMIT 1),
 (SELECT id_usuario FROM seguridad.usuarios WHERE nombre_usuario='doc2')
),
('Luis','Ramírez','Castro','1985-06-20','biblio1@demo.edu.mx',
 'RACL850620ABC','RACL850620HDFRTS07',
 (SELECT id_nacionalidad FROM rrhh.cat_nacionalidades LIMIT 1),
 (SELECT id_centro_trabajo FROM rrhh.cat_centros_trabajo LIMIT 1),
 (SELECT id_sexo FROM rrhh.cat_sexos LIMIT 1),
 (SELECT estado_civil_id FROM academico.cat_estado_civil LIMIT 1),
 (SELECT id_usuario FROM seguridad.usuarios WHERE nombre_usuario='biblio1')
),
('Laura','Coord','Pérez','1980-02-02','coord1@demo.edu.mx',
 'COOP800202ABC','COOP800202HDFLRA02',
 (SELECT id_nacionalidad FROM rrhh.cat_nacionalidades LIMIT 1),
 (SELECT id_centro_trabajo FROM rrhh.cat_centros_trabajo LIMIT 1),
 (SELECT id_sexo FROM rrhh.cat_sexos WHERE nombre='Mujer'),
 (SELECT estado_civil_id FROM academico.cat_estado_civil LIMIT 1),
 (SELECT id_usuario FROM seguridad.usuarios WHERE nombre_usuario='coord1')
);

-- ============================================================
-- 8) INFRAESTRUCTURA - AULAS COMPLETAS
-- ============================================================

INSERT INTO infraestructura.aula(
  clave, edificio_id, piso, posicion, capacidad, observaciones, tipo_id
)
VALUES
('A-101',
 (SELECT edificio_id FROM infraestructura.edificio WHERE numero=1),
 1, 1, 40, 'Aula teórica piso 1',
 (SELECT tipo_id FROM infraestructura.tipo_aula WHERE nombre='Aula teórica')),
('LABC-1',
 (SELECT edificio_id FROM infraestructura.edificio WHERE numero=2),
 1, 1, 30, 'Laboratorio de cómputo',
 (SELECT tipo_id FROM infraestructura.tipo_aula WHERE nombre='Laboratorio de cómputo')),
('RED-1',
 (SELECT edificio_id FROM infraestructura.edificio WHERE numero=2),
 1, 2, 25, 'Taller de redes',
 (SELECT tipo_id FROM infraestructura.tipo_aula WHERE nombre='Taller de redes'));


-- ============================================================
-- 9) PLANES: CARRERA + MATERIAS + RELACIÓN
-- ============================================================

INSERT INTO planes.carrera(clave, nombre)
VALUES ('ISC', 'Ingeniería en Sistemas Computacionales')
ON CONFLICT (clave) DO NOTHING;

INSERT INTO planes.materia(clave, nombre)
VALUES
 ('PROG1','Programación I'),
 ('BD1','Bases de Datos I'),
 ('REDES','Redes de Computadoras')
ON CONFLICT (clave) DO NOTHING;

INSERT INTO planes.carrera_materia(
  carrera_id, materia_id, semestre, horas_teoricas, horas_practicas
)
SELECT
 (SELECT carrera_id FROM planes.carrera WHERE clave='ISC'),
 m.materia_id,
 CASE m.clave WHEN 'PROG1' THEN 1 WHEN 'BD1' THEN 4 WHEN 'REDES' THEN 4 END,
 2,2
FROM planes.materia m
ON CONFLICT DO NOTHING;


-- ============================================================
-- 10) MATERIA_ALTA + TUTORÍAS
-- ============================================================

INSERT INTO planes.materia_alta(ciclo, carrera_materia_id, fk_personal, esta_activo)
SELECT
 '2025-1',
 cm.carrera_materia_id,
 (SELECT id_personal FROM rrhh.personal p JOIN seguridad.usuarios u ON p.fk_id_usuario=u.id_usuario WHERE u.nombre_usuario =
    CASE m.clave
      WHEN 'PROG1' THEN 'doc1'
      WHEN 'BD1' THEN 'doc2'
      WHEN 'REDES' THEN 'doc2'
    END),
 TRUE
FROM planes.carrera_materia cm
JOIN planes.materia m ON m.materia_id = cm.materia_id
JOIN planes.carrera c ON c.carrera_id = cm.carrera_id
WHERE c.clave='ISC'
ON CONFLICT DO NOTHING;


-- Tipo de aula por materia
INSERT INTO planes.carrera_materia_aula_tipo(carrera_materia_id, tipo_id)
SELECT cm.carrera_materia_id,
       ta.tipo_id
FROM planes.carrera_materia cm
JOIN planes.materia m ON cm.materia_id = m.materia_id
JOIN infraestructura.tipo_aula ta
  ON (
   (m.clave='BD1' AND ta.nombre='Laboratorio de cómputo') OR
   (m.clave='REDES' AND ta.nombre='Taller de redes')
  )
ON CONFLICT DO NOTHING;


-- ============================================================
-- 11) HORARIO
-- ============================================================

INSERT INTO infraestructura.horario_asignacion(
 fk_materia_alta, fk_aula, dia_semana, hora_inicio, hora_fin
)
VALUES (
 (SELECT ma.materia_alta_id FROM planes.materia_alta ma
  JOIN planes.carrera_materia cm ON cm.carrera_materia_id=ma.carrera_materia_id
  JOIN planes.materia m ON m.materia_id=cm.materia_id
  WHERE m.clave='BD1' LIMIT 1),
 (SELECT aula_id FROM infraestructura.aula WHERE clave='LABC-1'),
 1, TIME '08:00', TIME '10:00'
);


-- ============================================================
-- 12) ALUMNOS + CONTACTO + VÍNCULO USUARIO
-- ============================================================

INSERT INTO academico.alumnos(
 numero_control, curp, nombre, apellido_paterno, apellido_materno,
 fecha_nacimiento, genero_id, estado_civil_id,
 fk_nacionalidad, fk_campus, fk_modalidad
)
VALUES (
 '2501E0001', 'TEST050101HDFLRS01', 'Miguel', 'Cabrera', 'Torres',
 '2005-01-01',
 (SELECT genero_id FROM academico.cat_genero WHERE nombre='Masculino'),
 (SELECT estado_civil_id FROM academico.cat_estado_civil WHERE nombre='Soltero'),
 (SELECT id_nacionalidad FROM rrhh.cat_nacionalidades LIMIT 1),
 (SELECT campus_id FROM academico.cat_campus LIMIT 1),
 (SELECT modalidad_id FROM academico.cat_modalidad LIMIT 1)
);


INSERT INTO academico.contacto(
 numero_control, correo_institucional, correo_personal, telefono, direccion
)
VALUES (
 '2501E0001', '2501E0001@itsemante.edu.mx', 'micorreo@mail.com',
 '8341000001', 'Calle 1, Ciudad Mante'
);


INSERT INTO seguridad.auth_user_alumno(user_id, numero_control)
VALUES (
 (SELECT id_usuario FROM seguridad.usuarios WHERE nombre_usuario='estu1'),
 '2501E0001'
)
ON CONFLICT DO NOTHING;


-- Inscribir al alumno en BD1 (para que cargue horario + tutor)
INSERT INTO academico.alumno_inscripcion(
 fk_alumno, fk_materia_alta, fk_estado, calificacion
)
VALUES (
 '2501E0001',
 (SELECT ma.materia_alta_id FROM planes.materia_alta ma
  JOIN planes.carrera_materia cm ON cm.carrera_materia_id=ma.carrera_materia_id
  JOIN planes.materia m ON m.materia_id=cm.materia_id
  WHERE m.clave='BD1' LIMIT 1),
 (SELECT estado_id FROM academico.cat_estado_inscripcion WHERE nombre='Inscrito'),
 NULL
);


-- ============================================================
-- 13) LIBROS, INVENTARIO, AUTORÍA Y PRÉSTAMO
-- ============================================================

INSERT INTO biblioteca.Libros(
 id_clasificacion, titulo_libro, id_editorial,
 edicion, anio_edicion, isbn, fuente_recurso, incluye_cd
)
VALUES (
 (SELECT id_clasificacion FROM biblioteca.Clasificaciones WHERE codigo_clasificacion='QA76'),
 'Sistemas Operativos Modernos',
 (SELECT id_editorial FROM biblioteca.Editoriales WHERE nombre_editorial='Pearson'),
 4, 2015, 9780133591620, 'Compra', FALSE
),
(
 (SELECT id_clasificacion FROM biblioteca.Clasificaciones WHERE codigo_clasificacion='QA76'),
 'Fundamentos de Bases de Datos',
 (SELECT id_editorial FROM biblioteca.Editoriales WHERE nombre_editorial='McGraw-Hill'),
 6, 2011, 9780073523323, 'Compra', FALSE
)
ON CONFLICT (isbn) DO NOTHING;


INSERT INTO biblioteca.Libros_Temas(id_libro, id_tema)
SELECT
 (SELECT id_libro FROM biblioteca.Libros WHERE titulo_libro='Sistemas Operativos Modernos'),
 (SELECT id_tema FROM biblioteca.Temas WHERE nombre_tema='Programación')
UNION ALL
SELECT
 (SELECT id_libro FROM biblioteca.Libros WHERE titulo_libro='Fundamentos de Bases de Datos'),
 (SELECT id_tema FROM biblioteca.Temas WHERE nombre_tema='Bases de Datos')
ON CONFLICT DO NOTHING;


INSERT INTO biblioteca.Autores_Libros(id_libro, id_autor)
SELECT
 (SELECT id_libro FROM biblioteca.Libros WHERE titulo_libro='Sistemas Operativos Modernos'),
 (SELECT id_autor FROM biblioteca.Autores WHERE nombre_autor='Andrew S. Tanenbaum')
UNION ALL
SELECT
 (SELECT id_libro FROM biblioteca.Libros WHERE titulo_libro='Fundamentos de Bases de Datos'),
 (SELECT id_autor FROM biblioteca.Autores WHERE nombre_autor='Abraham Silberschatz')
ON CONFLICT DO NOTHING;


INSERT INTO biblioteca.Inventario(id_libro, cantidad, cantidad_disponible, ubicacion)
SELECT id_libro, 5, 4, 'Estante A'
FROM biblioteca.Libros
ON CONFLICT (id_libro) DO NOTHING;


-- Préstamo para estu1
INSERT INTO biblioteca.Prestamos(
 fk_alumno, fk_personal, id_libro,
 fecha_devolucion_estimada, estado
)
VALUES (
 '2501E0001',
 NULL,
 (SELECT id_libro FROM biblioteca.Libros WHERE titulo_libro='Fundamentos de Bases de Datos'),
 NOW() + INTERVAL '7 days',
 'Activo'
);

COMMIT;
