const express = require('express');
const router = express.Router();
const { calculatePanchang } = require('../utils/astro-calculator');

/**
 * GET /api/panchang
 * Panchang for a date and location — tithi, nakshatra, yoga, karan, sunrise, sunset, rahu kaal.
 * Query: date=YYYY-MM-DD, location=City
 */
router.get('/', (req, res) => {
  const { date, location = 'New Delhi, India' } = req.query;

  const targetDate = date || new Date().toISOString().split('T')[0];

  try {
    const panchang = calculatePanchang(targetDate, location);

    res.json({
      success: true,
      data: panchang,
      timestamp: new Date().toISOString(),
    });
  } catch (err) {
    res.status(500).json({
      success: false,
      error: err.message,
      timestamp: new Date().toISOString(),
    });
  }
});

/**
 * GET /api/panchang/today
 * Today's panchang.
 */
router.get('/today', (req, res) => {
  const { location = 'New Delhi, India' } = req.query;
  const today = new Date().toISOString().split('T')[0];

  try {
    const panchang = calculatePanchang(today, location);

    res.json({
      success: true,
      data: panchang,
      timestamp: new Date().toISOString(),
    });
  } catch (err) {
    res.status(500).json({
      success: false,
      error: err.message,
      timestamp: new Date().toISOString(),
    });
  }
});

module.exports = router;