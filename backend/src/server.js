import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import dotenv from 'dotenv';
import authRoutes from './routes/auth.js';
import catalogRoutes from './routes/catalogs.js';
import { pingDatabase } from './db.js';

dotenv.config();

const app = express();
const port = process.env.PORT || 4000;

app.use(cors());
app.use(helmet());
app.use(express.json());
app.use(morgan('dev'));

app.get('/api/health', async (_req, res) => {
  try {
    const now = await pingDatabase();
    res.json({ status: 'ok', databaseTime: now });
  } catch (error) {
    console.error(error);
    res.status(500).json({ status: 'error', message: 'No se pudo conectar a la base de datos', detail: error.message });
  }
});

app.use('/api/auth', authRoutes);
app.use('/api', catalogRoutes);

app.use((req, res) => {
  res.status(404).json({ message: 'Ruta no encontrada' });
});

app.listen(port, () => {
  console.log(`API escuchando en http://localhost:${port}`);
});
