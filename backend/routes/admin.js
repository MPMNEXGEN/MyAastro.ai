const express = require('express');
const router = express.Router();

// In-memory admin store (demo — replace with database in production)
const adminStore = {
  facilities: [
    { id: 'kundli', name: 'Free Kundli', description: 'Birth chart and planetary placements', priceInr: 0, billingUnit: 'Free', enabled: true },
    { id: 'matching', name: 'Kundli Matching', description: '36 guna Ashtakoot compatibility', priceInr: 149, billingUnit: 'per report', enabled: true },
    { id: 'horoscope', name: 'Daily Horoscope', description: 'Daily zodiac readings', priceInr: 0, billingUnit: 'Free', enabled: true },
    { id: 'panchang', name: 'Panchang Calendar', description: 'Tithi, nakshatra, muhurat', priceInr: 0, billingUnit: 'Free', enabled: true },
    { id: 'ai-chat', name: 'AI Astrologer Chat', description: 'AI-guided astrology sessions', priceInr: 25, billingUnit: 'per minute', enabled: true },
    { id: 'voice-call', name: 'AI Voice Call', description: 'Voice consultation with AI astrologer', priceInr: 35, billingUnit: 'per minute', enabled: true },
    { id: 'life-report', name: 'Life Report', description: 'Detailed birth chart report', priceInr: 299, billingUnit: 'per report', enabled: true },
  ],
  payout: {
    provider: 'Razorpay',
    beneficiaryName: 'Founder Account',
    merchantReference: 'Not configured',
    destinationLast4: '',
    razorpayKeyId: '',
    razorpayKeySecret: '',
  },
  aiRates: {
    vedic: 25,
    tarot: 17,
    numbers: 15,
    relationships: 21,
    career: 22,
    corporate: 26,
    therapeutic: 22,
    cybernetic: 15,
    quantum: 18,
  },
};

/**
 * Middleware: check admin role.
 */
function requireAdmin(req, res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      success: false,
      error: 'Admin authentication required',
      timestamp: new Date().toISOString(),
    });
  }
  // Demo: accept any token as admin
  next();
}

/**
 * GET /api/admin/facilities
 * List all service facilities and pricing.
 */
router.get('/facilities', requireAdmin, (req, res) => {
  res.json({
    success: true,
    data: { facilities: adminStore.facilities },
    timestamp: new Date().toISOString(),
  });
});

/**
 * PUT /api/admin/facilities/:id
 * Update facility pricing/enabled status.
 */
router.put('/facilities/:id', requireAdmin, (req, res) => {
  const { id } = req.params;
  const { priceInr, enabled, name, description, billingUnit } = req.body;

  const facility = adminStore.facilities.find((f) => f.id === id);
  if (!facility) {
    return res.status(404).json({
      success: false,
      error: 'Facility not found',
      timestamp: new Date().toISOString(),
    });
  }

  if (priceInr !== undefined) facility.priceInr = priceInr;
  if (enabled !== undefined) facility.enabled = enabled;
  if (name) facility.name = name;
  if (description) facility.description = description;
  if (billingUnit) facility.billingUnit = billingUnit;

  res.json({
    success: true,
    data: { facility },
    timestamp: new Date().toISOString(),
  });
});

/**
 * GET /api/admin/payout
 * Get founder payout profile.
 */
router.get('/payout', requireAdmin, (req, res) => {
  res.json({
    success: true,
    data: { payout: adminStore.payout },
    timestamp: new Date().toISOString(),
  });
});

/**
 * PUT /api/admin/payout
 * Update founder payout profile.
 */
router.put('/payout', requireAdmin, (req, res) => {
  const updates = req.body;
  Object.assign(adminStore.payout, updates);

  res.json({
    success: true,
    data: { payout: adminStore.payout },
    timestamp: new Date().toISOString(),
  });
});

/**
 * GET /api/admin/ai-rates
 * Get AI astrologer per-minute rates.
 */
router.get('/ai-rates', requireAdmin, (req, res) => {
  res.json({
    success: true,
    data: { aiRates: adminStore.aiRates },
    timestamp: new Date().toISOString(),
  });
});

/**
 * PUT /api/admin/ai-rates/:personaId
 * Update AI astrologer rate.
 */
router.put('/ai-rates/:personaId', requireAdmin, (req, res) => {
  const { personaId } = req.params;
  const { priceInr } = req.body;

  if (priceInr === undefined || priceInr < 0) {
    return res.status(400).json({
      success: false,
      error: 'Valid priceInr required',
      timestamp: new Date().toISOString(),
    });
  }

  adminStore.aiRates[personaId] = priceInr;

  res.json({
    success: true,
    data: { aiRates: adminStore.aiRates },
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;