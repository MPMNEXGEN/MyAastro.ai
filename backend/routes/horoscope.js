const express = require('express');
const router = express.Router();
const { generateHoroscopeForecast } = require('../utils/astro-calculator');

const SIGNS = [
  'Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo',
  'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces',
];

/**
 * GET /api/horoscope
 * Forecast for a zodiac sign and period.
 * Query: sign=Aries, period=daily|weekly|monthly|yearly
 */
router.get('/', (req, res) => {
  const { sign, period = 'daily' } = req.query;

  if (!sign || !SIGNS.includes(sign)) {
    return res.status(400).json({
      success: false,
      error: `Valid sign required: ${SIGNS.join(', ')}`,
      timestamp: new Date().toISOString(),
    });
  }

  const validPeriods = ['daily', 'weekly', 'monthly', 'yearly'];
  if (!validPeriods.includes(period)) {
    return res.status(400).json({
      success: false,
      error: `Valid period: ${validPeriods.join(', ')}`,
      timestamp: new Date().toISOString(),
    });
  }

  try {
    const forecast = generateHoroscopeForecast(sign, period);

    res.json({
      success: true,
      data: forecast,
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
 * GET /api/horoscope/all
 * All signs forecast for a period.
 * Query: period=daily
 */
router.get('/all', (req, res) => {
  const { period = 'daily' } = req.query;

  const forecasts = SIGNS.map((sign) => generateHoroscopeForecast(sign, period));

  res.json({
    success: true,
    data: { period, forecasts },
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;