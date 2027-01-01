const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const { body, validationResult } = require('express-validator');
const { authenticate } = require('../middleware/auth');
const env = require('../config/env');
const { authStore } = require('../services/auth-store');
const router = express.Router();

function generateAccessToken(user) {
  return jwt.sign(
    { id: user.id, email: user.email, role: user.role },
    env.JWT_ACCESS_SECRET,
    { expiresIn: env.JWT_ACCESS_EXPIRES_IN }
  );
}

function generateRefreshToken(user) {
  return jwt.sign({ id: user.id }, env.JWT_REFRESH_SECRET, {
    expiresIn: env.JWT_REFRESH_EXPIRES_IN,
  });
}

function getAccessToken(req) {
  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer ')) {
    return req.headers.authorization.slice(7);
  }
  return req.cookies && req.cookies.access_token ? req.cookies.access_token : null;
}

function getRefreshToken(req) {
  return (
    req.body.refreshToken ||
    (req.cookies && req.cookies.refresh_token ? req.cookies.refresh_token : null)
  );
}

function setTokenCookies(res, accessToken, refreshToken) {
  const isProd = env.NODE_ENV === 'production';
  res.cookie('access_token', accessToken, {
    httpOnly: true,
    secure: isProd,
    sameSite: 'lax',
    path: '/',
    maxAge: 15 * 60 * 1000,
  });
  res.cookie('refresh_token', refreshToken, {
    httpOnly: true,
    secure: isProd,
    sameSite: 'lax',
    path: '/',
    maxAge: 7 * 24 * 60 * 60 * 1000,
  });
}

function clearTokenCookies(res) {
  res.clearCookie('access_token', { path: '/' });
  res.clearCookie('refresh_token', { path: '/' });
}

/**
 * POST /api/auth/register
 * Body: { email, password, name }
 */
router.post(
  '/register',
  [
    body('email').isEmail().normalizeEmail().withMessage('valid email is required'),
    body('password').isLength({ min: 6 }).withMessage('password must be at least 6 characters'),
    body('name').trim().notEmpty().withMessage('name is required'),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        success: false,
        data: null,
        error: { code: 'VALIDATION_ERROR', message: errors.array()[0].msg },
        timestamp: new Date().toISOString(),
      });
    }

    const { email, password, name } = req.body;

    if (await authStore.userExists(email)) {
      return res.status(409).json({
        success: false,
        data: null,
        error: { code: 'USER_EXISTS', message: 'User already exists' },
        timestamp: new Date().toISOString(),
      });
    }

    const user = {
      id: `user_${Date.now()}`,
      email,
      name,
      passwordHash: bcrypt.hashSync(password, 10),
      role: 'user',
      createdAt: new Date().toISOString(),
    };
    await authStore.createUser(user);

    const accessToken = generateAccessToken(user);
    const refreshToken = generateRefreshToken(user);
    await authStore.addRefreshToken(refreshToken, { userId: user.id, expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString() });
    setTokenCookies(res, accessToken, refreshToken);

    return res.status(201).json({
      success: true,
      data: {
        user: { id: user.id, email: user.email, name: user.name, role: user.role },
        accessToken,
        refreshToken,
      },
      error: null,
      timestamp: new Date().toISOString(),
    });
  }
);

/**
 * POST /api/auth/login
 * Body: { email, password }
 */
router.post(
  '/login',
  [
    body('email').isEmail().normalizeEmail().withMessage('valid email is required'),
    body('password').notEmpty().withMessage('password is required'),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        success: false,
        data: null,
        error: { code: 'VALIDATION_ERROR', message: errors.array()[0].msg },
        timestamp: new Date().toISOString(),
      });
    }

    const { email, password } = req.body;
    const user = await authStore.getUserByEmail(email);

    if (!user || !bcrypt.compareSync(password, user.passwordHash)) {
      return res.status(401).json({
        success: false,
        data: null,
        error: { code: 'INVALID_CREDENTIALS', message: 'Invalid email or password' },
        timestamp: new Date().toISOString(),
      });
    }

    const accessToken = generateAccessToken(user);
    const refreshToken = generateRefreshToken(user);
    await authStore.addRefreshToken(refreshToken, { userId: user.id, expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString() });
    setTokenCookies(res, accessToken, refreshToken);

    return res.json({
      success: true,
      data: {
        user: { id: user.id, email: user.email, name: user.name, role: user.role },
        accessToken,
        refreshToken,
      },
      error: null,
      timestamp: new Date().toISOString(),
    });
  }
);

/**
 * POST /api/auth/refresh
 * Body or cookie: refreshToken
 */
router.post('/refresh', async (req, res) => {
  const refreshToken = getRefreshToken(req);
  if (!refreshToken || !(await authStore.hasRefreshToken(refreshToken))) {
    return res.status(401).json({
      success: false,
      data: null,
      error: { code: 'INVALID_REFRESH_TOKEN', message: 'Invalid or expired refresh token' },
      timestamp: new Date().toISOString(),
    });
  }

  try {
    const decoded = jwt.verify(refreshToken, env.JWT_REFRESH_SECRET);
    const user = await authStore.getUserById(decoded.id);
    if (!user) {
      return res.status(401).json({
        success: false,
        data: null,
        error: { code: 'USER_NOT_FOUND', message: 'User not found' },
        timestamp: new Date().toISOString(),
      });
    }

    await authStore.deleteRefreshToken(refreshToken);
    const accessToken = generateAccessToken(user);
    const newRefreshToken = generateRefreshToken(user);
    await authStore.addRefreshToken(newRefreshToken, { userId: user.id, expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString() });
    setTokenCookies(res, accessToken, newRefreshToken);

    return res.json({
      success: true,
      data: { accessToken, refreshToken: newRefreshToken },
      error: null,
      timestamp: new Date().toISOString(),
    });
  } catch (err) {
    return res.status(401).json({
      success: false,
      data: null,
      error: { code: 'INVALID_REFRESH_TOKEN', message: 'Invalid or expired refresh token' },
      timestamp: new Date().toISOString(),
    });
  }
});

/**
 * POST /api/auth/logout
 */
router.post('/logout', async (req, res) => {
  const refreshToken = getRefreshToken(req);
  if (refreshToken) await authStore.deleteRefreshToken(refreshToken);
  clearTokenCookies(res);
  return res.json({
    success: true,
    data: { message: 'Logged out successfully' },
    error: null,
    timestamp: new Date().toISOString(),
  });
});

/**
 * GET /api/auth/me
 * Requires valid access token
 */
router.get('/me', authenticate, async (req, res) => {
  const user = await authStore.getUserById(req.user.id);
  if (!user) {
    return res.status(404).json({
      success: false,
      data: null,
      error: { code: 'USER_NOT_FOUND', message: 'User not found' },
      timestamp: new Date().toISOString(),
    });
  }
  return res.json({
    success: true,
    data: { user: { id: user.id, email: user.email, name: user.name, role: user.role } },
    error: null,
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;
