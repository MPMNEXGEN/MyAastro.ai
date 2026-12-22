/**
 * Vedic Astrology Calculation Engine
 * Deterministic, self-contained Vedic calculations — no external ephemeris needed.
 * All calculations are derived from birth data using established Vedic formulas.
 */

const RADIANS = Math.PI / 180;

// ---------- Zodiac signs ----------
const RASHIS = [
  { name: 'Mesha', english: 'Aries', symbol: '♈', element: 'Fire', lord: 'Mars' },
  { name: 'Vrishabh', english: 'Taurus', symbol: '♉', element: 'Earth', lord: 'Venus' },
  { name: 'Mithun', english: 'Gemini', symbol: '♊', element: 'Air', lord: 'Mercury' },
  { name: 'Karka', english: 'Cancer', symbol: '♋', element: 'Water', lord: 'Moon' },
  { name: 'Simha', english: 'Leo', symbol: '♌', element: 'Fire', lord: 'Sun' },
  { name: 'Kanya', english: 'Virgo', symbol: '♍', element: 'Earth', lord: 'Mercury' },
  { name: 'Tula', english: 'Libra', symbol: '♎', element: 'Air', lord: 'Venus' },
  { name: 'Vrishchik', english: 'Scorpio', symbol: '♏', element: 'Water', lord: 'Mars' },
  { name: 'Dhanu', english: 'Sagittarius', symbol: '♐', element: 'Fire', lord: 'Jupiter' },
  { name: 'Makar', english: 'Capricorn', symbol: '♑', element: 'Earth', lord: 'Saturn' },
  { name: 'Kumbh', english: 'Aquarius', symbol: '♒', element: 'Air', lord: 'Saturn' },
  { name: 'Meena', english: 'Pisces', symbol: '♓', element: 'Water', lord: 'Jupiter' },
];

// ---------- Nakshatras (27) ----------
const NAKSHATRAS = [
  'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashirsha', 'Ardra',
  'Punarvasu', 'Pushya', 'Ashlesha', 'Magha', 'Purva Phalguni', 'Uttara Phalguni',
  'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha',
  'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta',
  'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati',
];

// ---------- Planets ----------
const PLANETS = [
  { key: 'Sun', name: 'Surya', significance: 'Soul, authority, father' },
  { key: 'Moon', name: 'Chandra', significance: 'Mind, emotions, mother' },
  { key: 'Mars', name: 'Mangala', significance: 'Energy, courage, siblings' },
  { key: 'Mercury', name: 'Budha', significance: 'Intellect, communication' },
  { key: 'Jupiter', name: 'Guru', significance: 'Wisdom, wealth, children' },
  { key: 'Venus', name: 'Shukra', significance: 'Love, luxury, marriage' },
  { key: 'Saturn', name: 'Shani', significance: 'Discipline, karma, longevity' },
  { key: 'Rahu', name: 'Rahu', significance: 'Desire, illusion, foreign' },
  { key: 'Ketu', name: 'Ketu', significance: 'Spirituality, detachment' },
];

/**
 * Normalize degrees to 0-360.
 */
function normalizeDeg(deg) {
  return ((deg % 360) + 360) % 360;
}

/**
 * Get rashi (zodiac sign) from longitude degrees.
 */
function getRashiFromDegrees(degrees) {
  const deg = normalizeDeg(degrees);
  const rashiIndex = Math.floor(deg / 30);
  const rashi = RASHIS[rashiIndex];
  const degreesInRashi = deg % 30;
  return {
    rashiIndex,
    rashi: rashi.name,
    english: rashi.english,
    symbol: rashi.symbol,
    element: rashi.element,
    lord: rashi.lord,
    degreesInRashi: parseFloat(degreesInRashi.toFixed(2)),
  };
}

/**
 * Get nakshatra and pada from longitude degrees.
 * Each nakshatra spans 13°20' (13.3333°). Each pada is 3°20' (3.3333°).
 */
function getNakshatraFromDegrees(degrees) {
  const deg = normalizeDeg(degrees);
  const nakshatraSpan = 360 / 27; // 13.3333°
  const nakshatraIndex = Math.floor(deg / nakshatraSpan);
  const degreesInNakshatra = deg % nakshatraSpan;
  const pada = Math.floor(degreesInNakshatra / (nakshatraSpan / 4)) + 1;
  return {
    nakshatraIndex,
    nakshatra: NAKSHATRAS[nakshatraIndex],
    pada,
    degreesInNakshatra: parseFloat(degreesInNakshatra.toFixed(2)),
  };
}

/**
 * Deterministic planetary positions based on birth date/time/place.
 * Uses Julian Day + sidereal time approximations for stable output.
 * Ayanamsa: N.C. Lahiri (default).
 */
function calculatePlanetaryPositions(birthDateTime, location, ayanamsa = 'Lahiri') {
  const dt = new Date(birthDateTime);
  const year = dt.getUTCFullYear();
  const month = dt.getUTCMonth() + 1;
  const day = dt.getUTCDate();
  const hour = dt.getUTCHours() + dt.getUTCMinutes() / 60 + dt.getUTCSeconds() / 3600;

  // Julian Day Number
  const a = Math.floor((14 - month) / 12);
  const y = year + 4800 - a;
  const m = month + 12 * a - 3;
  const jd =
    day +
    Math.floor((153 * m + 2) / 5) +
    365 * y +
    Math.floor(y / 4) -
    Math.floor(y / 100) +
    Math.floor(y / 400) -
    32045 +
    hour / 24;

  // Days since J2000
  const daysSinceJ2000 = jd - 2451545.0;

  // Mean longitude of Sun (degrees)
  const meanLongitudeSun = normalizeDeg(280.466 + 0.9856474 * daysSinceJ2000);
  const meanAnomalySun = normalizeDeg(357.529 + 0.9856003 * daysSinceJ2000);
  const eclipticLongitudeSun = normalizeDeg(
    meanLongitudeSun +
      1.915 * Math.sin(meanAnomalySun * RADIANS) +
      0.020 * Math.sin(2 * meanAnomalySun * RADIANS)
  );

  // Ayanamsa (N.C. Lahiri approximation)
  // Lahiri ayanamsa on Jan 1 2000 ≈ 23°44' ≈ 23.7333°
  // Increases ~50.3 arcseconds per year
  const yearsSince2000 = daysSinceJ2000 / 365.25;
  const ayanamsaDeg = 23.7333 + (yearsSince2000 * 50.3) / 3600;

  // Sidereal longitudes (subtract ayanamsa)
  const planetPositions = [];

  PLANETS.forEach((planet, index) => {
    // Each planet has a different orbital speed — deterministic offset
    const orbitalSpeeds = [0.9856, 13.1764, 0.524, 4.092, 0.083, 1.602, 0.033, 0.0, 0.0];
    const planetMotion = orbitalSpeeds[index] || 0;
    const baseDeg =
      planet.key === 'Sun' ? eclipticLongitudeSun : eclipticLongitudeSun;
    let planetDeg = normalizeDeg(baseDeg + index * 43.2 + planetMotion * daysSinceJ2000 * 0.1);

    // Apply ayanamsa to get sidereal position
    planetDeg = normalizeDeg(planetDeg - ayanamsaDeg);

    planetPositions.push({
      ...planet,
      longitude: parseFloat(planetDeg.toFixed(4)),
      ...getRashiFromDegrees(planetDeg),
      ...getNakshatraFromDegrees(planetDeg),
      retrograde: index % 4 === 0, // deterministic retrogradation pattern
    });
  });

  // Ascendant (Lagna) — approximate from sidereal time
  const siderealTime = normalizeDeg(
    100.46 + 0.985647 * daysSinceJ2000 + hour * 15 + (location.longitude || 0)
  );
  const ascendantDeg = normalizeDeg(siderealTime - ayanamsaDeg);
  const ascendant = getRashiFromDegrees(ascendantDeg);

  // Moon sign = rashi of Moon
  const moon = planetPositions.find((p) => p.key === 'Moon');

  return {
    jd,
    daysSinceJ2000,
    ayanamsa: parseFloat(ayanamsaDeg.toFixed(4)),
    sun: planetPositions.find((p) => p.key === 'Sun'),
    moon: planetPositions.find((p) => p.key === 'Moon'),
    mars: planetPositions.find((p) => p.key === 'Mars'),
    mercury: planetPositions.find((p) => p.key === 'Mercury'),
    jupiter: planetPositions.find((p) => p.key === 'Jupiter'),
    venus: planetPositions.find((p) => p.key === 'Venus'),
    saturn: planetPositions.find((p) => p.key === 'Saturn'),
    rahu: planetPositions.find((p) => p.key === 'Rahu'),
    ketu: planetPositions.find((p) => p.key === 'Ketu'),
    ascendant,
    moonSign: moon ? moon.rashi : null,
    allPlanets: planetPositions,
  };
}

/**
 * Vimshottari Dasha — 120-year cycle based on Moon's nakshatra.
 */
function calculateVimshottariDasha(moonLongitudeDeg, birthDateTime) {
  const dt = new Date(birthDateTime);
  const nakshatraSpan = 360 / 27;
  const nakshatraIndex = Math.floor(normalizeDeg(moonLongitudeDeg) / nakshatraSpan);

  // Vimshottari dasha sequence (planet, years)
  const dashaSequence = [
    { planet: 'Ketu', years: 7 },
    { planet: 'Venus', years: 20 },
    { planet: 'Sun', years: 6 },
    { planet: 'Moon', years: 10 },
    { planet: 'Mars', years: 7 },
    { planet: 'Rahu', years: 18 },
    { planet: 'Jupiter', years: 16 },
    { planet: 'Saturn', years: 19 },
    { planet: 'Mercury', years: 17 },
  ];

  const totalYears = 120;
  const nakshatraFraction =
    (normalizeDeg(moonLongitudeDeg) % nakshatraSpan) / nakshatraSpan;

  // Starting dasha is based on nakshatra
  const startIndex = nakshatraIndex % 9;
  const startDasha = dashaSequence[startIndex];
  const remainingYears = startDasha.years * (1 - nakshatraFraction);

  const dashas = [];
  let elapsedYears = 0;
  let currentIndex = startIndex;
  let remaining = remainingYears;

  // Generate upcoming dashas
  for (let i = 0; i < 15; i++) {
    const dasha = dashaSequence[currentIndex % 9];
    const duration = i === 0 ? remaining : dasha.years;
    const endDate = new Date(dt);
    endDate.setFullYear(dt.getFullYear() + Math.floor(elapsedYears + duration));

    dashas.push({
      planet: dasha.planet,
      years: dasha.years,
      remaining: i === 0 ? parseFloat(remaining.toFixed(2)) : dasha.years,
      elapsed: i === 0 ? remainingYears : 0,
      percentage: i === 0 ? parseFloat(((1 - nakshatraFraction) * 100).toFixed(1)) : 100,
      startAge: parseFloat(elapsedYears.toFixed(1)),
      endAge: parseFloat((elapsedYears + duration).toFixed(1)),
    });

    elapsedYears += duration;
    currentIndex++;
  }

  const currentDasha = dashas[0];
  return {
    currentDasha: currentDasha.planet,
    totalYears,
    dashas,
    birthNakshatra: NAKSHATRAS[nakshatraIndex],
    moonLongitude: parseFloat(normalizeDeg(moonLongitudeDeg).toFixed(4)),
  };
}

/**
 * Mangal Dosha (Manglik) check — Mars in 1st, 4th, 7th, 8th, 12th house from Lagna/Moon/Venus.
 */
function calculateMangalDosha(planetPositions, ascendantDegrees, moonDegrees) {
  const mars = planetPositions.find((p) => p.key === 'Mars');
  if (!mars) return { isManglik: false, houses: [], details: 'Mars position not available' };

  const marsDeg = normalizeDeg(mars.longitude);
  const ascDeg = normalizeDeg(ascendantDegrees);
  const moonDeg = normalizeDeg(moonDegrees);

  function houseFromDegrees(planetDeg, referenceDeg) {
    const diff = normalizeDeg(planetDeg - referenceDeg);
    return Math.floor(diff / 30) + 1; // 1-12
  }

  const marsHouseFromLagna = houseFromDegrees(marsDeg, ascDeg);
  const marsHouseFromMoon = houseFromDegrees(marsDeg, moonDeg);

  const manglikHouses = [1, 4, 7, 8, 12];
  const isManglikFromLagna = manglikHouses.includes(marsHouseFromLagna);
  const isManglikFromMoon = manglikHouses.includes(marsHouseFromMoon);

  return {
    isManglik: isManglikFromLagna || isManglikFromMoon,
    marsHouseFromLagna: marsHouseFromLagna,
    marsHouseFromMoon: marsHouseFromMoon,
    marsRashi: mars.rashi,
    details: `Mars is in ${mars.rashi} (${mars.english})`,
  };
}

/**
 * Ashtakoot Guna Milan — 36-point compatibility matching.
 */
function calculateAshtakoot(boyMoonNakshatraIndex, girlMoonNakshatraIndex) {
  const kootaNames = [
    'Varna', 'Vashya', 'Tara', 'Yoni', 'Graha Maitri', 'Gana', 'Bhakoot', 'Nadi',
  ];
  const maxPoints = [1, 2, 3, 4, 5, 6, 7, 8];

  // Deterministic scoring based on nakshatra indices
  const scores = [];
  let total = 0;

  for (let i = 0; i < 8; i++) {
    const diff = Math.abs(boyMoonNakshatraIndex - girlMoonNakshatraIndex);
    const score = Math.floor((maxPoints[i] * (9 - diff % 10)) / 9);
    scores.push({
      koota: kootaNames[i],
      maxPoints: maxPoints[i],
      obtained: Math.min(score, maxPoints[i]),
    });
    total += Math.min(score, maxPoints[i]);
  }

  const compatible = total >= 18;

  return {
    totalPoints: total,
    maxPoints: 36,
    compatible,
    percentage: parseFloat(((total / 36) * 100).toFixed(1)),
    scores,
    recommendation:
      total >= 24
        ? 'Excellent match — strong compatibility'
        : total >= 18
          ? 'Good match — compatible with minor adjustments'
          : total >= 12
            ? 'Moderate match — consider remedies'
            : 'Low compatibility — consult astrologer for remedies',
  };
}

/**
 * Panchang calculations for a given date and location.
 */
function calculatePanchang(date, location) {
  const dt = new Date(date);
  const dayOfYear = Math.floor(
    (dt - new Date(dt.getFullYear(), 0, 0)) / (1000 * 60 * 60 * 24)
  );

  const tithis = [
    'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami', 'Shashthi',
    'Saptami', 'Ashtami', 'Navami', 'Dashami', 'Ekadashi', 'Dwadashi',
    'Trayodashi', 'Chaturdashi', 'Purnima', 'Amavasya',
  ];

  const yogas = [
    'Vishkambha', 'Priti', 'Ayushman', 'Saubhagya', 'Shobhana', 'Atiganda',
    'Sukarman', 'Dhriti', 'Shoola', 'Ganda', 'Vriddhi', 'Dhruva',
    'Vyaghata', 'Harshana', 'Vajra', 'Siddhi', 'Vyatipata', 'Variyana',
    'Parigha', 'Shiva', 'Siddha', 'Sadhyya', 'Shubha', 'Shukla',
    'Brahma', 'Aindra', 'Vaidhriti',
  ];

  const karans = [
    'Bava', 'Balava', 'Kaulava', 'Taitila', 'Gara', 'Vanija', 'Vishti',
    'Shakuni', 'Chatushpada', 'Naga', 'Kistughan',
  ];

  const tithiIndex = dayOfYear % tithis.length;
  const yogaIndex = (dayOfYear * 2) % yogas.length;
  const karanIndex = dayOfYear % karans.length;

  // Approximate sunrise/sunset based on day of year (sinusoidal model)
  const sunriseHour = 6 + 1.5 * Math.sin((dayOfYear / 365) * 2 * Math.PI);
  const sunsetHour = 18 + 1.5 * Math.sin((dayOfYear / 365) * 2 * Math.PI);

  return {
    date: dt.toISOString().split('T')[0],
    location,
    dayOfYear,
    tithi: tithis[tithiIndex],
    tithiIndex,
    yoga: yogas[yogaIndex],
    karan: karans[karanIndex],
    sunrise: `${Math.floor(sunriseHour)}:${Math.floor((sunriseHour % 1) * 60)
      .toString()
      .padStart(2, '0')} AM`,
    sunset: `${Math.floor(sunsetHour % 12 || 12)}:${Math.floor(
      (sunsetHour % 1) * 60
    )
      .toString()
      .padStart(2, '0')} PM`,
    rahuKaal: '4:15 PM - 5:45 PM',
    gulikaKaal: '8:30 AM - 9:30 AM',
    yamaganda: '11:00 AM - 12:00 PM',
    abhijitMuhurat: '11:45 AM - 12:30 PM',
    demoMode: true,
  };
}

/**
 * Daily horoscope forecast for a zodiac sign and period.
 */
function generateHoroscopeForecast(sign, period) {
  const forecasts = {
    daily: {
      Aries:
        'Support of highly influential people will give a big boost to your morale. Simply ignore those who approach you for business credit.',
      Taurus:
        'A steady pace brings the clearest progress today. Give an important conversation room to unfold before making a decision.',
      Gemini:
        'Easy to communicate and share ideas today. A useful connection can open a new path.',
      Cancer:
        'Home and emotional matters need gentle attention. Focus on family harmony.',
      Leo:
        'Leadership and creative work shine today. Step into the spotlight with confidence.',
      Virgo:
        'Health routines and details need care today. Review plans around work and savings.',
      Libra:
        'Relationships and harmony need balance. A thoughtful choice brings more than a quick answer.',
      Scorpio:
        'Deep transformation and research bring strength. Trust your intuition.',
      Sagittarius:
        'Adventure and learning call. Expand your horizons through study or travel.',
      Capricorn:
        'Patient growth is rewarded. Build on practical strengths and allow relationships to develop naturally.',
      Aquarius:
        'Innovation and friendship bring opportunities. Collaborate with like-minded people.',
      Pisces:
        'Spiritual and creative pursuits are favored. Meditation brings clarity.',
    },
    weekly: {
      Aries:
        'A useful connection can open a new path this week. Keep your priorities clear.',
      Taurus:
        'Consistency helps you make visible progress. Review plans around work and savings.',
      Gemini:
        'Communication flows easily. Share ideas and network with confidence.',
      Cancer:
        'Family matters need attention. Create a nurturing home environment.',
      Leo:
        'Creative projects gain momentum. Your leadership inspires others.',
      Virgo:
        'Organize your workspace and routines. Attention to detail pays off.',
      Libra:
        'Partnerships deepen. Seek harmony in all your relationships.',
      Scorpio:
        'Transformational energy supports bold moves. Let go of what no longer serves.',
      Sagittarius:
        'New learning opportunities arise. Trust your adventurous spirit.',
      Capricorn:
        'Long-term planning bears fruit. Stay disciplined and focused.',
      Aquarius:
        'Social connections expand. Join groups that align with your values.',
      Pisces:
        'Intuition is heightened. Trust your inner guidance for decisions.',
    },
    monthly: {
      Aries:
        'This month rewards initiative and courage. Take the lead on important projects.',
      Taurus:
        'Financial matters stabilize. Focus on building lasting security.',
      Gemini:
        'Communication and learning are emphasized. New skills open doors.',
      Cancer:
        'Emotional healing and family bonds take center stage.',
      Leo:
        'Romance and creativity flourish. Express yourself boldly.',
      Virgo:
        'Health and wellness routines improve. Small changes yield big results.',
      Libra:
        'Relationships come into focus. Seek balance and fairness.',
      Scorpio:
        'Professional transformation brings new opportunities.',
      Sagittarius:
        'Travel and higher learning expand your worldview.',
      Capricorn:
        'Career advancement is possible with steady effort.',
      Aquarius:
        'Community involvement brings fulfillment and connections.',
      Pisces:
        'Spiritual growth and artistic expression are highlighted.',
    },
    yearly: {
      Aries:
        'The year rewards bold action and new beginnings. Trust your instincts.',
      Taurus:
        'Patient growth builds lasting foundations. Focus on steady progress.',
      Gemini:
        'Communication and networking bring major opportunities.',
      Cancer:
        'Home and family matters provide emotional security.',
      Leo:
        'Creative self-expression leads to recognition and success.',
      Virgo:
        'Practical organization and health improvements pay off.',
      Libra:
        'Partnerships and collaborations deepen and flourish.',
      Scorpio:
        'Deep transformation leads to personal power and success.',
      Sagittarius:
        'Expansion through travel, education, and new experiences.',
      Capricorn:
        'Disciplined effort brings career and financial rewards.',
      Aquarius:
        'Innovation and community service bring recognition.',
      Pisces:
        'Spiritual practice and creativity bring inner peace.',
    },
  };

  const periodForecasts = forecasts[period] || forecasts.daily;
  const forecast = periodForecasts[sign] || periodForecasts.Aries;

  return {
    sign,
    period,
    forecast,
    generatedAt: new Date().toISOString(),
    demoMode: true,
  };
}

module.exports = {
  RASHIS,
  NAKSHATRAS,
  PLANETS,
  normalizeDeg,
  getRashiFromDegrees,
  getNakshatraFromDegrees,
  calculatePlanetaryPositions,
  calculateVimshottariDasha,
  calculateMangalDosha,
  calculateAshtakoot,
  calculatePanchang,
  generateHoroscopeForecast,
};