const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
require('dotenv').config();

const focusSessionRoutes = require('./routes/focusSessionRoutes');
const habitRoutes = require('./routes/habitRoutes');
const habitLogRoutes = require('./routes/habitLogRoutes');
const statisticRoutes = require('./routes/statisticRoutes');
const userRoutes = require('./routes/userRoutes');

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(morgan('dev'));

// Welcome & Health Check Route
app.get('/', (req, res) => {
  res.status(200).json({
    status: 'OK',
    message: 'MindTrack RESTful API Server is Running',
    version: '1.0.0',
    documentation: {
      endpoints: [
        'GET /api/health',
        'GET /api/sessions',
        'POST /api/sessions',
        'GET /api/sessions/:id',
        'PUT /api/sessions/:id',
        'DELETE /api/sessions/:id',
        'GET /api/habits',
        'POST /api/habits',
        'GET /api/habits/:id',
        'PUT /api/habits/:id',
        'DELETE /api/habits/:id',
        'GET /api/habit-logs',
        'POST /api/habit-logs',
        'PUT /api/habit-logs/:id',
        'DELETE /api/habit-logs/:id',
        'GET /api/statistics',
        'GET /api/profile',
        'PUT /api/profile'
      ]
    }
  });
});

app.get('/api/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString()
  });
});

// API Routes
app.use('/api/sessions', focusSessionRoutes);
app.use('/api/habits', habitRoutes);
app.use('/api/habit-logs', habitLogRoutes);
app.use('/api/statistics', statisticRoutes);
app.use('/api/profile', userRoutes);

// 404 Route Handler
app.use((req, res, next) => {
  res.status(404).json({
    success: false,
    message: `Rute ${req.method} ${req.originalUrl} tidak ditemukan di server MindTrack`
  });
});

// Global Error Handler
app.use((err, req, res, next) => {
  console.error('Unhandled Server Error:', err);
  res.status(err.status || 500).json({
    success: false,
    message: err.message || 'Terjadi kesalahan internal pada server',
    error: process.env.NODE_ENV === 'development' ? err.stack : undefined
  });
});

// Export app for Vercel Serverless
module.exports = app;

// Start Server locally if not running as serverless function
if (process.env.NODE_ENV !== 'production' || !process.env.VERCEL) {
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 MindTrack API Server is listening on http://localhost:${PORT}`);
    console.log(`📱 For Android Emulator, access via: http://10.0.2.2:${PORT}`);
    console.log(`🌐 For Physical Android Device, use your computer LAN IP, e.g. http://192.168.x.x:${PORT}`);
  });
}

