const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const cookieParser = require('cookie-parser');
const env = require('./config/env');

// Routes
const aiRoutes = require('./routes/ai');
const authRoutes = require('./routes/auth');
const kundliRoutes = require('./routes/kundli');
const matchingRoutes = require('./routes/matching');
const panchangRoutes = require('./routes/panchang');
const horoscopeRoutes = require('./routes/horoscope');
const paymentRoutes = require('./routes/payment');
const astrologerRoutes = require('./routes/astrologer');
const adminRoutes = require('./routes/admin');

const app = express();
const PORT = env.PORT;

// Trust proxy (important when behind load balancers / NGINX)
app.set('trust proxy', 1);

// CORS - open for web, Android, iOS clients
const corsOrigin = env.CORS_ORIGIN === '*' ? '*' : env.CORS_ORIGIN.split(',').map((s) => s.trim());
app.use(cors({
  origin: corsOrigin,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
  credentials: true,
}));

// Helmet security headers
app.use(helmet());
app.use(helmet.crossOriginResourcePolicy({ policy: 'cross-origin' }));

// Body parsing
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));
app.use(cookieParser());

// Health check
app.get('/api/health', (_req, res) => {
  res.json({
    success: true,
    data: {
      status: 'ok',
      service: 'MyAstro Backend',
      version: '1.0.0',
      environment: env.NODE_ENV,
      timestamp: new Date().toISOString(),
    },
    error: null,
    timestamp: new Date().toISOString(),
  });
});

// Mount API routes
app.use('/api/ai', aiRoutes);
app.use('/api/auth', authRoutes);
app.use('/api/kundli', kundliRoutes);
app.use('/api/kundli', matchingRoutes);
app.use('/api/panchang', panchangRoutes);
app.use('/api/horoscope', horoscopeRoutes);
app.use('/api/payment', paymentRoutes);
app.use('/api/astrologers', astrologerRoutes);
app.use('/api/admin', adminRoutes);

// 404 - route not found
app.use((req, res) => {
  res.status(404).json({
    success: false,
    data: null,
    error: {
      code: 'NOT_FOUND',
      message: `Route ${req.method} ${req.path} not found`,
    },
    timestamp: new Date().toISOString(),
  });
});

// Global error handler
app.use((err, _req, res, _next) => {
  console.error(err.stack);
  const status = err.status || 500;
  res.status(status).json({
    success: false,
    data: null,
    error: {
      code: err.code || 'INTERNAL_SERVER_ERROR',
      message: err.message || 'Internal server error',
    },
    timestamp: new Date().toISOString(),
  });
});

const server = app.listen(PORT, () => {
  console.log(`MyAstro backend running on port ${PORT} in ${env.NODE_ENV} mode`);
  console.log(`Health check: http://localhost:${PORT}/api/health`);
});

module.exports = app;
