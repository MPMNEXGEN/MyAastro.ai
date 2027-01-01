const admin = require('firebase-admin');
const env = require('../config/env');

let adminApp = null;
let db = null;
let isInitialized = false;
let initError = null;

/**
 * Initialize Firebase Admin SDK for Firestore access.
 *
 * Reads credentials from backend/.env (FIREBASE_PROJECT_ID,
 * FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY). If credentials are
 * missing or initialization fails, Firestore is left unset and the
 * auth store falls back to an in-memory demo store.
 */
try {
  if (
    env.FIREBASE_PROJECT_ID &&
    env.FIREBASE_CLIENT_EMAIL &&
    env.FIREBASE_PRIVATE_KEY
  ) {
    adminApp = admin.initializeApp({
      credential: admin.credential.cert({
        projectId: env.FIREBASE_PROJECT_ID,
        clientEmail: env.FIREBASE_CLIENT_EMAIL,
        privateKey: env.FIREBASE_PRIVATE_KEY,
      }),
    });
    db = admin.firestore();
    isInitialized = true;
  } else {
    initError =
      'Firebase Admin credentials not configured (FIREBASE_PROJECT_ID / FIREBASE_CLIENT_EMAIL / FIREBASE_PRIVATE_KEY missing)';
  }
} catch (err) {
  initError = err.message;
}

module.exports = { admin, db, isInitialized, initError };
