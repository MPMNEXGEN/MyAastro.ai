const express = require('express');
const router = express.Router();
const {
  calculatePlanetaryPositions,
  calculateAshtakoot,
  calculateMangalDosha,
} = require('../utils/astro-calculator');

/**
 * POST /api/kundli/matching
 * Ashtakoot Guna Milan — 36-point compatibility matching for boy + girl.
 *
 * Body: {
 *   boy:   { dob, tob, placeOfBirth, name? },
 *   girl:  { dob, tob, placeOfBirth, name? }
 * }
 *
 * Returns both charts, Guna Milan scores (8 kootas, 36 points total),
 * Manglik compatibility, and a recommendation.
 */
router.post('/matching', (req, res) => {
  const { boy, girl } = req.body;

  if (!boy || !girl) {
    return res.status(400).json({
      success: false,
      error: 'boy and girl birth data are required',
      timestamp: new Date().toISOString(),
    });
  }

  const required = ['dob', 'tob', 'placeOfBirth'];
  for (const field of required) {
    if (!boy[field] || !girl[field]) {
      return res.status(400).json({
        success: false,
        error: `Both boy and girl ${field} are required`,
        timestamp: new Date().toISOString(),
      });
    }
  }

  try {
    const boyChart = calculatePlanetaryPositions(
      `${boy.dob}T${boy.tob}`,
      boy.placeOfBirth,
    );
    const girlChart = calculatePlanetaryPositions(
      `${girl.dob}T${girl.tob}`,
      girl.placeOfBirth,
    );

    const boyMoonNakshatraIndex = boyChart.moon.nakshatraIndex;
    const girlMoonNakshatraIndex = girlChart.moon.nakshatraIndex;

    const gunaMilan = calculateAshtakoot(
      boyMoonNakshatraIndex,
      girlMoonNakshatraIndex,
    );

    const boyMangal = calculateMangalDosha(
      boyChart.allPlanets,
      boyChart.ascendant,
      boyChart.moon,
    );
    const girlMangal = calculateMangalDosha(
      girlChart.allPlanets,
      girlChart.ascendant,
      girlChart.moon,
    );

    const manglikMatch = boyMangal.isManglik === girlMangal.isManglik;

    res.json({
      success: true,
      data: {
        boy: {
          name: boy.name || 'Boy',
          dob: boy.dob,
          rashi: boyChart.moonSign,
          nakshatra: boyChart.moon.nakshatra,
          mangalDosha: boyMangal,
        },
        girl: {
          name: girl.name || 'Girl',
          dob: girl.dob,
          rashi: girlChart.moonSign,
          nakshatra: girlChart.moon.nakshatra,
          mangalDosha: girlMangal,
        },
        gunaMilan,
        manglikCompatibility: manglikMatch,
        manglikNote: manglikMatch
          ? 'Manglik dosha matches — both partners have same Manglik status.'
          : 'Manglik dosha mismatch — consider remedies.',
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
