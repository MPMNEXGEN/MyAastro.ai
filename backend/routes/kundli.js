const express = require('express');
const router = express.Router();
const { EphemerisClient } = require('../services/ephemeris-client');

const ephemeris = new EphemerisClient();

/**
 * POST /api/kundli/calculate
 * REAL Vedic birth chart using NASA JPL ephemeris via Python microservice.
 */
router.post('/calculate', async (req, res) => {
  const { dob, tob, placeOfBirth, latitude, longitude, timezone } = req.body;

  if (!dob || !tob || !placeOfBirth) {
    return res.status(400).json({
      success: false,
      error: 'dob, tob, and placeOfBirth are required',
      timestamp: new Date().toISOString(),
    });
  }

  try {
    const result = await ephemeris.calculateKundli({
      dob,
      tob,
      placeOfBirth,
      latitude: latitude || 0,
      longitude: longitude || 0,
      timezone: timezone || 5.5,
    });

    if (!result.success) {
      return res.status(500).json({
        success: false,
        error: result.error,
        timestamp: new Date().toISOString(),
      });
    }

    res.json({
      success: true,
      data: result.data,
      timestamp: new Date().toISOString(),
    });
  } catch (err) {
    res.status(502).json({
      success: false,
      error: 'Ephemeris service unavailable. Using demo mode.',
      demoMode: true,
      timestamp: new Date().toISOString(),
    });
  }
});

module.exports = router;