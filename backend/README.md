# Backend - Sistema Educativo

API REST mínima para conectarse a la base de datos Postgres definida en `bd/DB_universidad.sql`. Expone autenticación básica y algunos catálogos para que el frontend de Flutter pueda consumir datos reales.

## Requisitos
- Node.js 18+
- Base de datos PostgreSQL inicializada con los scripts de `bd/DB_universidad.sql` y `bd/Querys.sql`.

## Configuración
1. Copia el archivo `.env.example` a `.env` y actualiza los valores:
   ```bash
   cd backend
   cp .env.example .env
   ```
2. Ajusta en `.env`:
   - `DATABASE_URL=postgres://usuario:password@host:puerto/nombre_db`
   - `JWT_SECRET` con una cadena aleatoria.

## Instalación y ejecución
```bash
cd backend
npm install
npm run dev    # recarga en caliente con nodemon
# o
npm start      # ejecución normal
```

La API arranca en `http://localhost:4000` por defecto.

## Endpoints
- `GET /api/health` — Prueba de conexión a la base de datos.
- `POST /api/auth/register` — Crea usuarios aprovechando el trigger que hashea la contraseña en la BD. Cuerpo: `{ "username", "email", "password", "rol?" }`.
- `POST /api/auth/login` — Usa la función `seguridad.autenticar` y devuelve un JWT más el token de sesión de BD. Cuerpo: `{ "identifier", "password" }`.
- `GET /api/auth/me` — Devuelve el usuario autenticado (requiere cabecera `Authorization: Bearer <jwt>`).
- `GET /api/carreras` — Lista de carreras del plan (requiere JWT).
- `GET /api/carreras/:clave/plan` — Materias por carrera usando la vista `planes.vw_plan_por_carrera`.
- `GET /api/alumnos/:numeroControl/resumen` — Ficha básica del alumno e inscripciones.

Cada endpoint protegido requiere el header `Authorization: Bearer <token>` con el JWT recibido en el login.
