const express = require('express');
const router = express.Router();
const { LLMService } = require('../services/llm-service');

const llmService = new LLMService();

/**
 * POST /api/ai/chat
 * Real AI astrologer response via Google Gemini LLM.
 */
router.post('/chat', async (req, res) => {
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
    chartData = birthData;
  }

  try {
    const result = await llmService.generateResponse({
      prompt,
      personaId,
      userId,
      chartData,
    });

    res.json({
      success: true,
      data: result,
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