const http = require('http');

/**
 * Ephemeris Client — connects to Python microservice for REAL astronomical calculations.
 * Service runs on http://localhost:5000
 */
class EphemerisClient {
  constructor(baseUrl = 'http://localhost:5000') {
    this.baseUrl = baseUrl;
  }

  _request(path, body = null) {
    return new Promise((resolve, reject) => {
      const data = body ? JSON.stringify(body) : null;
      const options = {
        hostname: 'localhost',
        port: 5000,
        path: path,
        method: body ? 'POST' : 'GET',
        headers: body
          ? { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(data) }
          : {},
      };

      const req = http.request(options, (res) => {
        let responseData = '';
        res.on('data', (chunk) => (responseData += chunk));
        res.on('end', () => {
          try {
            resolve(JSON.parse(responseData));
          } catch (e) {
            reject(new Error('Invalid JSON from ephemeris service'));
          }
        });
      });

      req.on('error', reject);
      if (data) req.write(data);
      req.end();
    });
  }

  async calculateKundli({ dob, tob, placeOfBirth, latitude, longitude, timezone }) {
    const result = await this._request('/api/ephemeris/calculate', {
      dob,
      tob,
      place: placeOfBirth,
      latitude: latitude || 0,
      longitude: longitude || 0,
      timezone: timezone || 5.5,
    });
    return result;
  }

  async health() {
    return this._request('/api/ephemeris/health');
  }
}

module.exports = { EphemerisClient };