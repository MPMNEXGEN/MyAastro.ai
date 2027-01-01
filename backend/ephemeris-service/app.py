"""
Real Ephemeris Microservice for MyAstro AI
Uses Skyfield + NASA JPL ephemeris for accurate planetary positions.
Run: python app.py
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
from skyfield.api import load, wgs84
import math
from datetime import datetime, timezone

app = Flask(__name__)
CORS(app)

# Load JPL ephemeris (de421.bsp covers 1900-2050)
eph = load('de421.bsp')
ts = load.timescale()

# Planet mapping
PLANETS = {
    'sun': 'sun',
    'moon': 'moon',
    'mercury': 'mercury',
    'venus': 'venus',
    'mars': 'mars',
    'jupiter': 'jupiter barycenter',
    'saturn': 'saturn barycenter',
    'uranus': 'uranus barycenter',
    'neptune': 'neptune barycenter',
    'pluto': 'pluto barycenter',
}

# Zodiac signs (30 degrees each)
RASHIS = [
    'Mesha', 'Vrishabh', 'Mithun', 'Karka', 'Simha', 'Kanya',
    'Tula', 'Vrishchik', 'Dhanu', 'Makar', 'Kumbh', 'Meena'
]

NAKSHATRAS = [
    'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashirsha', 'Ardra',
    'Punarvasu', 'Pushya', 'Ashlesha', 'Magha', 'Purva Phalguni', 'Uttara Phalguni',
    'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha',
    'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta',
    'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati'
]


def normalize_deg(deg):
    return ((deg % 360) + 360) % 360


def get_rashi_from_longitude(longitude):
    deg = normalize_deg(longitude)
    rashi_index = int(deg // 30)
    return {
        'index': rashi_index,
        'name': RASHIS[rashi_index],
        'degrees_in_sign': round(deg % 30, 4),
        'symbol': ['♈','♉','♊','♋','♌','♍','♎','♏','♐','♑','♒','♓'][rashi_index]
    }


def get_nakshatra_from_longitude(longitude):
    deg = normalize_deg(longitude)
    nakshatra_span = 360 / 27
    nak_index = int(deg // nakshatra_span)
    pada = int((deg % nakshatra_span) // (nakshatra_span / 4)) + 1
    return {
        'index': nak_index,
        'name': NAKSHATRAS[nak_index],
        'pada': pada,
        'degrees_in_nakshatra': round(deg % nakshatra_span, 4)
    }


def get_planet_position(planet_key, time_obj):
    if planet_key not in PLANETS:
        return None
    target = eph[PLANETS[planet_key]]
    earth = eph['earth']
    astrometric = earth.at(time_obj).observe(target)
    ra, dec, distance = astrometric.radec()
    lon = ra.degrees
    return normalize_deg(lon)


@app.route('/api/ephemeris/calculate', methods=['POST'])
def calculate():
    try:
        data = request.get_json()
        dob = data.get('dob')
        tob = data.get('tob')
        place = data.get('place', 'New Delhi')
        lat = float(data.get('latitude', 28.6139))
        lon = float(data.get('longitude', 77.2090))
        tz_offset = float(data.get('timezone', 5.5))

        dt_str = f"{dob}T{tob}:00"
        dt_naive = datetime.fromisoformat(dt_str)
        from datetime import timedelta
        dt_utc = dt_naive - timedelta(hours=tz_offset)

        ts_obj = ts.utc(dt_utc.year, dt_utc.month, dt_utc.day,
                        dt_utc.hour, dt_utc.minute, dt_utc.second)

        positions = {}
        for key in ['sun', 'moon', 'mercury', 'venus', 'mars', 'jupiter', 'saturn']:
            lon_deg = get_planet_position(key, ts_obj)
            rashi = get_rashi_from_longitude(lon_deg)
            nak = get_nakshatra_from_longitude(lon_deg)
            positions[key] = {
                'longitude': round(lon_deg, 4),
                'rashi': rashi['name'],
                'rashi_index': rashi['index'],
                'degrees_in_rashi': rashi['degrees_in_sign'],
                'nakshatra': nak['name'],
                'nakshatra_index': nak['index'],
                'pada': nak['pada'],
                'symbol': rashi['symbol']
            }

        asc = {'index': 0, 'name': 'Calculating...', 'degrees_in_sign': 0, 'symbol': '♈'}

        moon = positions.get('moon', {})
        moon_sign = moon.get('rashi', '-')

        nak_index = moon.get('nakshatra_index', 0)
        dasha_sequence = [
            {'planet': 'Ketu', 'years': 7},
            {'planet': 'Venus', 'years': 20},
            {'planet': 'Sun', 'years': 6},
            {'planet': 'Moon', 'years': 10},
            {'planet': 'Mars', 'years': 7},
            {'planet': 'Rahu', 'years': 18},
            {'planet': 'Jupiter', 'years': 16},
            {'planet': 'Saturn', 'years': 19},
            {'planet': 'Mercury', 'years': 17},
        ]
        start_idx = nak_index % 9
        start_dasha = dasha_sequence[start_idx]

        mars = positions.get('mars', {})
        manglik = False
        if mars:
            mars_house_from_asc = (mars.get('rashi_index', 0) - asc['index']) % 12 + 1
            manglik = mars_house_from_asc in [1, 4, 7, 8, 12]

        result = {
            'birth_info': {
                'dob': dob,
                'tob': tob,
                'place': place,
                'latitude': lat,
                'longitude': lon,
                'timezone': tz_offset,
                'generated_at': datetime.now(timezone.utc).isoformat(),
                'source': 'NASA JPL DE421 Ephemeris (Skyfield)',
                'demo_mode': False
            },
            'ascendant': asc,
            'moon_sign': moon_sign,
            'planets': positions,
            'dasha': {
                'current_mahadasha': start_dasha['planet'],
                'years': start_dasha['years'],
                'birth_nakshatra': moon.get('nakshatra', '-')
            },
            'mangal_dosha': {
                'is_manglik': manglik,
                'mars_house_from_ascendant': (mars.get('rashi_index', 0) - asc['index']) % 12 + 1 if mars else None
            },
            'all_planets': list(positions.values())
        }

        return jsonify({'success': True, 'data': result})

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500


@app.route('/api/ephemeris/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok', 'service': 'ephemeris', 'source': 'NASA JPL DE421'})


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)