const jwt = require('jsonwebtoken');
const env = require('../config/env');

/**
 * Authentication middleware for MyAstro backend.
 *
 * - authenticate: requires a valid access token (from Authorization: Bearer header or access_token cookie).
 *   Attaches { id, email, role } to req.user.
 * - optionalAuth: attaches req.user when a valid token is present, otherwise req.user = null.
 * - authorize(...roles): role-based access control to be used after authenticate.
 */

function extractAccessToken(req) {
  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer ')) {
    return req.headers.authorization.slice(7);
  }
  if (req.cookies && req.cookies.access_token) {
    return req.cookies.access_token;
  }
  return null;
}

function authenticate(req, res, next) {
  const token = extractAccessToken(req);
  if (!token) {
    return res.status(401).json({
      success: false,
      data: null,
      error: { code: 'UNAUTHORIZED', message: 'Access token required' },
      timestamp: new Date().toISOString(),
    });
  }

  try {
    const decoded = jwt.verify(token, env.JWT_ACCESS_SECRET);
    req.user = {
      id: decoded.id,
      email: decoded.email,
      role: decoded.role,
    };
    next();
  } catch (err) {
    if (err.name === 'TokenExpiredError') {
      return res.status(401).json({
        success: false,
        data: null,
        error: { code: 'TOKEN_EXPIRED', message: 'Access token expired' },
        timestamp: new Date().toISOString(),
      });
    }
    return res.status(401).json({
      success: false,
      data: null,
      error: { code: 'INVALID_TOKEN', message: 'Invalid or expired access token' },
      timestamp: new Date().toISOString(),
    });
  }
}

function optionalAuth(req, res, next) {
  const token = extractAccessToken(req);
  if (token) {
    try {
      const decoded = jwt.verify(token, env.JWT_ACCESS_SECRET);
      req.user = {
        id: decoded.id,
        email: decoded.email,
        role: decoded.role,
      };
    } catch (err) {
      req.user = null;
    }
  } else {
    req.user = null;
  }
  next();
}

function authorize(...roles) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({
        success: false,
        data: null,
        error: { code: 'UNAUTHORIZED', message: 'Access token required' },
        timestamp: new Date().toISOString(),
      });
    }
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        data: null,
        error: { code: 'FORBIDDEN', message: 'Insufficient permissions' },
        timestamp: new Date().toISOString(),
      });
    }
    next();
  };
}

module.exports = { authenticate, optionalAuth, authorize };
