const { db, isInitialized } = require('./firebase-admin');
const { v4: uuidv4 } = require('uuid');

/**
 * AuthStore — user + refresh-token persistence with Firestore primary
 * and in-memory demo fallback.
 *
 * Collection layout (Firestore):
 *   users/{email}        -> { id, email, name, passwordHash, role, createdAt }
 *   refreshTokens/{token}-> { userId, createdAt, expiresAt }
 *
 * If Firestore is not initialized (no Firebase credentials), all
 * operations fall back to in-memory Map/Set so the app keeps working
 * in demo mode.
 */
class AuthStore {
  constructor() {
    this._useFirestore = isInitialized && !!db;
    // In-memory fallback
    this._users = new Map(); // email -> user
    this._refreshTokens = new Set(); // token strings
  }

  // ---------- Users ----------

  async getUserByEmail(email) {
    if (this._useFirestore) {
      try {
        const doc = await db.collection('users').doc(email).get();
        if (!doc.exists) return null;
        return { id: doc.id, ...doc.data() };
      } catch (err) {
        console.warn('[AuthStore] Firestore getUserByEmail failed, falling back to memory:', err.message);
      }
    }
    return this._users.get(email) || null;
  }

  async userExists(email) {
    return (await this.getUserByEmail(email)) !== null;
  }

  async createUser({ id, email, name, passwordHash, role = 'user', createdAt }) {
    const user = { id, email, name, passwordHash, role, createdAt };
    if (this._useFirestore) {
      try {
        await db.collection('users').doc(email).set(user);
        return user;
      } catch (err) {
        console.warn('[AuthStore] Firestore createUser failed, falling back to memory:', err.message);
      }
    }
    this._users.set(email, user);
    return user;
  }

  async getUserById(userId) {
    if (this._useFirestore) {
      try {
        const snapshot = await db.collection('users').where('id', '==', userId).limit(1).get();
        if (snapshot.empty) return null;
        const doc = snapshot.docs[0];
        return { id: doc.id, ...doc.data() };
      } catch (err) {
        console.warn('[AuthStore] Firestore getUserById failed, falling back to memory:', err.message);
      }
    }
    return Array.from(this._users.values()).find((u) => u.id === userId) || null;
  }

  // ---------- Refresh tokens ----------

  async addRefreshToken(token, { userId, expiresAt }) {
    if (this._useFirestore) {
      try {
        await db.collection('refreshTokens').doc(token).set({ userId, createdAt: new Date().toISOString(), expiresAt });
        return;
      } catch (err) {
        console.warn('[AuthStore] Firestore addRefreshToken failed, falling back to memory:', err.message);
      }
    }
    this._refreshTokens.add(token);
  }

  async hasRefreshToken(token) {
    if (this._useFirestore) {
      try {
        const doc = await db.collection('refreshTokens').doc(token).get();
        return doc.exists;
      } catch (err) {
        console.warn('[AuthStore] Firestore hasRefreshToken failed, falling back to memory:', err.message);
      }
    }
    return this._refreshTokens.has(token);
  }

  async deleteRefreshToken(token) {
    if (this._useFirestore) {
      try {
        await db.collection('refreshTokens').doc(token).delete();
        return;
      } catch (err) {
        console.warn('[AuthStore] Firestore deleteRefreshToken failed, falling back to memory:', err.message);
      }
    }
    this._refreshTokens.delete(token);
  }

  // ---------- Utils ----------

  get isFirestore() {
    return this._useFirestore;
  }
}

const authStore = new AuthStore();
module.exports = { authStore };
