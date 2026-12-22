const express = require('express');
const router = express.Router();
const {
  calculatePlanetaryPositions,
  calculateVimshottariDasha,
  calculateMangalDosha,
  calculateAshtakoot,
  RASHIS,
  NAKSHATRAS,
} = require('../utils/astro-calculator');

/**
 * POST /api/kundli/calculate
 * Full Vedic birth chart calculation — local AI, no ephemeris needed.
 * Body: { dob, tob, placeOfBirth, longitude, latitude, ayanamsa }
 */
router.post('/calculate', (req, res) => {
  const { dob, tob, placeOfBirth, longitude = 0, latitude = 0, ayanamsa = 'Lahiri' } = req.body;

  if (!dob || !tob || !placeOfBirth) {
    return res.status(400).json({
      success: false,
      error: 'dob, tob, and placeOfBirth are required',
      timestamp: new Date().toISOString(),
    });
  }

  try {
    const birthDateTime = new Date(`${dob}T${tob}:00`);
    if (isNaN(birthDateTime.getTime())) {
      return res.status(400).json({
        success: false,
        error: 'Invalid date/time format',
        timestamp: new Date().toISOString(),
      });
    }

    const positions = calculatePlanetaryPositions(
      birthDateTime,
      { longitude: parseFloat(longitude), latitude: parseFloat(latitude) },
      ayanamsa
    );

    const dasha = calculateVimshottariDasha(positions.moon.longitude, birthDateTime);
    const mangalDosha = calculateMangalDosha(
      positions.allPlanets,
      positions.ascendant.degreesInRashi || 0, // simplified
      positions.moon.longitude
    );

    const chart = {
      birthInfo: {
        name: req.body.name || 'User',
        dob,
        tob,
        placeOfBirth,
        longitude: parseFloat(longitude),
        latitude: parseFloat(latitude),
        ayanamsa,
        generatedAt: new Date().toISOString(),
      },
      ascendant: positions.ascendant,
      moonSign: positions.moonSign,
      sun: positions.sun,
      moon: positions.moon,
      mars: positions.mars,
      mercury: positions.mercury,
      jupiter: positions.jupiter,
      venus: positions.venus,
      saturn: positions.saturn,
      rahu: positions.rahu,
      ketu: positions.ketu,
      allPlanets: positions.allPlanets,
      dasha: dasha,
      mangalDosha,
      ayanamsa: positions.ayanamsa,
      julianDay: positions.jd,
      demoMode: true,
    };

    res.json({
      success: true,
      data: chart,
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
 * POST /api/kundli/match
 * Ashtakoot Guna Milan — 36-point compatibility matching.
 * Body: { boyDob, boyTob, boyPlace, girlDob, girlTob, girlPlace }
 */
router.post('/match', (req, res) => {
  const { boyDob, boyTob, boyPlace, girlDob, girlTob, girlPlace } = req.body;

  if (!boyDob || !girlDob) {
    return res.status(400).json({
      success: false,
      error: 'Both boyDob and girlDob are required',
      timestamp: new Date().toISOString(),
    });
  }

  try {
    const boyDateTime = new Date(`${boyDob}T${boyTob || '12:00'}:00`);
    const girlDateTime = new Date(`${girlDob}T${girlTob || '12:00'}:00`);

    const boyPositions = calculatePlanetaryPositions(boyDateTime, {
      longitude: 0,
      latitude: 0,
    });
    const girlPositions = calculatePlanetaryPositions(girlDateTime, {
      longitude: 0,
      latitude: 0,
    });

    // Find nakshatra indices from moon longitudes
    const nakshatraSpan = 360 / 27;
    const boyNakIndex = Math.floor(boyPositions.moon.longitude / nakshatraSpan);
    const girlNakIndex = Math.floor(girlPositions.moon.longitude / nakshatraSpan);

    const guna = calculateAshtakoot(boyNakIndex, girlNakIndex);

    // Mangal dosha for both
    const boyMangal = calculateMangalDosha(
      boyPositions.allPlanets,
      boyPositions.ascendant.degreesInRashi || 0,
      boyPositions.moon.longitude
    );
    const girlMangal = calculateMangalDosha(
      girlPositions.allPlanets,
      girlPositions.ascendant.degreesInRashi || 0,
      girlPositions.moon.longitude
    );

    const manglikMatch = boyMangal.isManglik === girlMangal.isManglik;

    res.json({
      success: true,
      data: {
        boy: {
          name: req.body.boyName || 'Boy',
          dob: boyDob,
          rashi: boyPositions.moonSign,
          nakshatra: boyPositions.moon.nakshatra,
          mangalDosha: boyMangal,
        },
        girl: {
          name: req.body.girlName || 'Girl',
          dob: girlDob,
          rashi: girlPositions.moonSign,
          nakshatra: girlPositions.moon.nakshatra,
          mangalDosha: girlMangal,
        },
        gunaMilan: guna,
        manglikCompatibility: manglikMatch,
        manglikNote:
          boyMangal.isManglik !== girlMangal.isManglik
            ? 'Manglik dosha mismatch — one partner is Manglik, consider remedies.'
            : 'Manglik dosha matches — both partners have the same Manglik status.',
        demoMode: true,
      },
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