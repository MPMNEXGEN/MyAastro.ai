/// Astrology computation service.
///
/// Connects to the MyAstro backend for real Vedic astrology calculations
/// (Kundli, Panchang, Horoscope). Falls back to deterministic demo output
/// if the backend is unreachable, so the app always works in offline mode.
///
/// To connect a real ephemeris library (Swiss Ephemeris, KPRO, etc.),
/// update the backend routes at backend/routes/kundli.js, panchang.js, horoscope.js.
import 'api_service.dart';

class AstroService {
  const AstroService();

  /// Generates a horoscope summary based on birth details.
  ///
  /// [birthDate] The person's date of birth.
  /// [birthTime] The time of birth (24-hour format, e.g., "14:30").
  /// [birthPlace] The city and country of birth.
  ///
  /// Returns a map with rashi, nakshatra, dasha, dosha check, and planetary positions.
  Future<Map<String, dynamic>> getHoroscopeSummary({
    required DateTime birthDate,
    required String birthTime,
    required String birthPlace,
  }) async {
    if (birthPlace.trim().isEmpty) {
      throw ArgumentError('Birth place cannot be empty.');
    }

    try {
      final result = await apiService.calculateKundli(
        dob: birthDate.toIso8601String(),
        tob: birthTime,
        placeOfBirth: birthPlace,
      );

      if (result['success'] == true) {
        return Map<String, dynamic>.from(result['data'] as Map);
      }

      return _demoHoroscope(birthDate, birthTime, birthPlace);
    } catch (e) {
      return _demoHoroscope(birthDate, birthTime, birthPlace);
    }
  }

  /// Generates Panchang data for a given date and location.
  ///
  /// [date] The date for the Panchang.
  /// [location] The city/location for sunrise/sunset calculations.
  Future<Map<String, dynamic>> getPanchang({
    required DateTime date,
    required String location,
  }) async {
    if (location.trim().isEmpty) {
      throw ArgumentError('Location cannot be empty.');
    }

    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    try {
      final result = await apiService.getPanchang(
        date: dateStr,
        location: location,
      );

      if (result['success'] == true) {
        return Map<String, dynamic>.from(result['data'] as Map);
      }

      return _demoPanchang(date, location);
    } catch (e) {
      return _demoPanchang(date, location);
    }
  }

  /// Gets a horoscope forecast for a zodiac sign and period.
  Future<Map<String, dynamic>> getHoroscopeForecast({
    required String sign,
    required String period,
  }) async {
    try {
      final result = await apiService.getHoroscope(
        sign: sign,
        period: period,
      );

      if (result['success'] == true) {
        return Map<String, dynamic>.from(result['data'] as Map);
      }

      return _demoForecast(sign, period);
    } catch (e) {
      return _demoForecast(sign, period);
    }
  }

  // -------------------------------------------------------------------------
  // Demo fallbacks (deterministic, used when backend is unreachable)
  // -------------------------------------------------------------------------

  Map<String, dynamic> _demoHoroscope(
      DateTime birthDate, String birthTime, String birthPlace) {
    final dayOfYear = birthDate.difference(DateTime(birthDate.year)).inDays;
    final rashiIndex = dayOfYear % 12;
    final nakshatraIndex = (dayOfYear * 2) % 27;

    const rashis = [
      'Mesha (Aries)',
      'Vrishabh (Taurus)',
      'Mithun (Gemini)',
      'Karka (Cancer)',
      'Simha (Leo)',
      'Kanya (Virgo)',
      'Tula (Libra)',
      'Vrishchik (Scorpio)',
      'Dhanu (Sagittarius)',
      'Makar (Capricorn)',
      'Kumbh (Aquarius)',
      'Meena (Pisces)',
    ];
    const nakshatras = [
      'Ashwini',
      'Bharani',
      'Krittika',
      'Rohini',
      'Mrigashirsha',
      'Ardra',
      'Punarvasu',
      'Pushya',
      'Ashlesha',
      'Magha',
      'Purva Phalguni',
      'Uttara Phalguni',
      'Hasta',
      'Chitra',
      'Swati',
      'Vishakha',
      'Anuradha',
      'Jyeshtha',
      'Mula',
      'Purva Ashadha',
      'Uttara Ashadha',
      'Shravana',
      'Dhanishta',
      'Shatabhisha',
      'Purva Bhadrapada',
      'Uttara Bhadrapada',
      'Revati',
    ];

    return {
      'rashi': rashis[rashiIndex],
      'nakshatra': nakshatras[nakshatraIndex],
      'dasha': 'Vimshottari',
      'doshaCheck':
          rashiIndex % 3 == 0 ? 'Mild dosha detected – consult astrologer' : 'No major dosha found',
      'birthDate': birthDate.toIso8601String(),
      'birthTime': birthTime,
      'birthPlace': birthPlace,
      'generatedAt': DateTime.now().toIso8601String(),
      'demoMode': true,
    };
  }

  Map<String, dynamic> _demoPanchang(DateTime date, String location) {
    final dayOfYear = date.difference(DateTime(date.year)).inDays;
    const tithis = [
      'Pratipada',
      'Dwitiya',
      'Tritiya',
      'Chaturthi',
      'Panchami',
      'Shashthi',
      'Saptami',
      'Ashtami',
      'Navami',
      'Dashami',
      'Ekadashi',
      'Dwadashi',
      'Trayodashi',
      'Chaturdashi',
      'Purnima',
      'Amavasya',
    ];

    return {
      'tithi': tithis[dayOfYear % tithis.length],
      'rahuKaal': '4:15 PM - 5:45 PM',
      'sunrise': '6:12 AM',
      'sunset': '6:07 PM',
      'date': date.toIso8601String(),
      'location': location,
      'generatedAt': DateTime.now().toIso8601String(),
      'demoMode': true,
    };
  }

  Map<String, dynamic> _demoForecast(String sign, String period) {
    const forecasts = {
      'daily': 'Move steadily and give important conversations room to unfold. A thoughtful choice brings more than a quick answer today.',
      'weekly': 'A useful connection can open a new path this week. Keep your priorities clear and leave space for collaboration.',
      'monthly': 'Consistency helps you make visible progress. Review plans around work and savings before committing to new expenses.',
      'yearly': 'The year rewards patient growth. Build on practical strengths and allow relationships to develop at a natural pace.',
    };

    return {
      'sign': sign,
      'period': period,
      'forecast': forecasts[period] ?? forecasts['daily'],
      'generatedAt': DateTime.now().toIso8601String(),
      'demoMode': true,
    };
  }
}

/// Singleton instance for convenience.
final astroService = AstroService();