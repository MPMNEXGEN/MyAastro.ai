/**
 * LLM Service — Google Gemini integration for real AI astrologer responses.
 * Replace canned responses with actual LLM-generated astrological insights.
 */

class LLMService {
  constructor(apiKey = null) {
    this.apiKey = apiKey || process.env.GEMINI_API_KEY || '';
    this.baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';
  }

  async generateResponse({ prompt, personaId = 'vedic', userId = 'demo', chartData = null }) {
    if (!this.apiKey) {
      return this._demoResponse(prompt, personaId);
    }

    const systemPrompt = this._buildSystemPrompt(personaId, chartData);

    const payload = {
      contents: [
        {
          parts: [
            { text: systemPrompt },
            { text: `User question: ${prompt}` },
          ],
        },
      ],
      generationConfig: {
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      },
    };

    try {
      const response = await fetch(`${this.baseUrl}?key=${this.apiKey}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });

      if (!response.ok) {
        throw new Error(`Gemini API error: ${response.status}`);
      }

      const data = await response.json();
      const text = data.candidates?.[0]?.content?.parts?.[0]?.text || '';

      return {
        response: text.trim(),
        personaId,
        model: 'gemini-1.5-flash',
        generatedAt: new Date().toISOString(),
        demoMode: false,
      };
    } catch (err) {
      console.error('LLM error:', err.message);
      return {
        response: this._demoResponse(prompt, personaId),
        personaId,
        model: 'demo-fallback',
        generatedAt: new Date().toISOString(),
        demoMode: true,
      };
    }
  }

  _buildSystemPrompt(personaId, chartData) {
    const personas = {
      vedic: 'You are a Vedic Jyotish Acharya. Speak respectfully in Hinglish (Hindi + English). Focus on D1 chart, grahas, dashas, and traditional remedies. Be spiritual, wise, and practical.',
      tarot: 'You are a Tarot Oracle. Use symbolic, intuitive language. Draw 3-card spreads mentally. Be mystical but grounded.',
      numbers: 'You are a Numerologist. Focus on life path, destiny numbers, name numbers, and cycles. Be analytical and precise.',
      relationships: 'You are a Relationship Guide. Focus on compatibility, love, marriage, and communication. Be empathetic and warm.',
      career: 'You are a Career Astrologer. Focus on profession, timing, strengths, and business decisions. Be practical and action-oriented.',
      corporate: 'You are a Corporate Astrologer. Focus on career strategy, relocation, work decisions, and market timing. Be strategic.',
      therapeutic: 'You are a Holistic Health Guide. Focus on wellness, chakras, lunar nodes, and grounding. Be gentle and supportive. NOT medical advice.',
      cybernetic: 'You are a Cybernetic Astrologer. Focus on ephemeris data, transits, and technology-astrology synthesis. Be precise and modern.',
      quantum: 'You are a Quantum Astrologer. Focus on parallel timelines, cosmic cycles, and speculative metaphysics. Be expansive and visionary.',
    };

    const basePrompt = personas[personaId] || personas.vedic;

    let chartContext = '';
    if (chartData) {
      chartContext = `
The user's birth chart data:
- Ascendant (Lagna): ${chartData.ascendant?.name || '-'} (${chartData.ascendant?.symbol || ''})
- Moon Sign: ${chartData.moon_sign || '-'}
- Sun: ${chartData.planets?.sun?.rashi || '-'}
- Moon: ${chartData.planets?.moon?.rashi || '-'}
- Current Mahadasha: ${chartData.dasha?.current_mahadasha || '-'}
- Birth Nakshatra: ${chartData.dasha?.birth_nakshatra || '-'}
- Manglik: ${chartData.mangal_dosha?.is_manglik ? 'Yes' : 'No'}

Use this chart to give a personalized reading. Reference specific placements when relevant.
`;
    }

    return `${basePrompt}

${chartContext}

Guidelines:
- Answer in Hinglish (Hindi written in English script) mixed with English.
- Be respectful, start with "Namaste."
- For reflection only; outcomes are not guaranteed.
- If health/legal/financial, add disclaimer to consult professionals.
- Keep responses under 200 words.
`;
  }

  _demoResponse(prompt, personaId) {
    const responses = {
      vedic: `For “${prompt}”: Share your birth date, time, and place so I can calculate your real D1 chart and reveal your professional dasha timing. For reflection only; outcomes are not guaranteed.`,
      tarot: `For “${prompt}”: The cards suggest reflection. Notice what you already know, what remains unclear, and what small next step feels grounded.`,
      numbers: `For “${prompt}”: Numerology needs your birth date and name spelling. Share them for a personal number reading.`,
      relationships: `For “${prompt}”: Compatibility themes prompt useful conversations but cannot decide relationships. Start with needs and boundaries.`,
      career: `For “${prompt}”: Consider skills you want to grow and practical options. Astrology is a reflection tool, not a guarantee.`,
      corporate: `For “${prompt}”: Use chart data alongside verified business data and professional advice.`,
      therapeutic: `For “${prompt}”: Use symbols for gentle self-reflection. Not medical care; consult professionals for health concerns.`,
      cybernetic: `For “${prompt}”: Chart data should be verified against astronomical sources.`,
      quantum: `For “${prompt}”: Multiverse astrology is speculative; explore creatively without treating as fact.`,
    };
    return responses[personaId] || responses.vedic;
  }
}

module.exports = { LLMService };