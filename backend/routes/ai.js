const express = require('express');
const router = express.Router();
const { generateAIResponse, AI_PERSONAS } = require('../services/ai-astrologer');
const { calculatePlanetaryPositions, calculateVimshottariDasha } = require('../utils/astro-calculator');

/**
 * POST /api/ai/chat
 * AI astrologer chat — local AI acts as astrologer, no human needed.
 * Body: { prompt, personaId, userId, includeChart? }
 */
router.post('/chat', (req, res) => {
  const { prompt, personaId = 'vedic', userId = 'demo-user', includeChart = false, birthData } = req.body;

  if (!prompt || prompt.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: 'Prompt is required',
      timestamp: new Date().toISOString(),
    });
  }

  let chartData = null;
  if (includeChart && birthData) {
    const { dob, tob, placeOfBirth, longitude, latitude } = birthData;
    const birthDateTime = new Date(`${dob}T${tob}:00`);
    const positions = calculatePlanetaryPositions(birthDateTime, { longitude: longitude || 0, latitude: latitude || 0 });
    chartData = {
      ...positions,
      dashaSequence: calculateVimshottariDasha(positions.moon.longitude, birthDateTime),
    };
  }

  const result = generateAIResponse({ prompt, personaId, userId, chartData });

  res.json({
    success: true,
    data: result,
    timestamp: new Date().toISOString(),
  });
});

/**
 * GET /api/ai/personas
 * List all available AI astrologer personas.
 */
router.get('/personas', (req, res) => {
  const personas = Object.entries(AI_PERSONAS).map(([id, p]) => ({
    id,
    name: p.name,
    title: p.title,
    personaType: p.personaType,
    color: p.color,
    language: p.language,
    style: p.style,
    greeting: p.greeting,
  }));

  res.json({
    success: true,
    data: { personas },
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;