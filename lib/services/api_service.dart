import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// API service that connects the MyAstro Flutter frontend to the backend server.
///
/// Backend: Node.js/Express running at [baseUrl] (default http://localhost:3001).
/// All responses follow the envelope format: { success, data, error, timestamp }.
///
/// For production, point [baseUrl] at your deployed backend (e.g. Render, Railway, AWS, GCP)
/// and set the API key via environment variables or Firebase Remote Config.
class ApiService {
  /// Base URL of the MyAstro backend.
  ///
  /// Platform-aware default:
  /// - Web / iOS simulator: http://localhost:3001
  /// - Android emulator:    http://10.0.2.2:3001
  /// - Android physical:    http://<your-pc-ip>:3001
  String baseUrl;

  final http.Client _client;
  String? _authToken;

  /// Create with an optional [baseUrl] and [client].
  /// If [baseUrl] is omitted, a platform-aware localhost default is used.
  ApiService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ??
            (kIsWeb
                ? 'http://localhost:3001'
                : Platform.isAndroid
                    ? 'http://10.0.2.2:3001'
                    : 'http://localhost:3001'),
        _client = client ?? http.Client();

  /// Set the base URL at runtime (called from main.dart after loading .env).
  void setBaseUrl(String url) {
    baseUrl = url;
  }

  /// Set the JWT auth token (called after login).
  void setAuthToken(String? token) => _authToken = token;

  /// Clear the auth token (called on logout).
  void clearAuthToken() => _authToken = null;

  /// Build headers with optional auth bearer token.
  Map<String, String> _headers({bool auth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  /// Generic GET request.
  Future<Map<String, dynamic>> get(String path, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.get(uri, headers: _headers(auth: auth));
    return _parseResponse(response);
  }

  /// Generic POST request.
  Future<Map<String, dynamic>> post(String path,
      {Map<String, dynamic>? body, bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.post(
      uri,
      headers: _headers(auth: auth),
      body: body != null ? jsonEncode(body) : null,
    );
    return _parseResponse(response);
  }

  /// Generic PUT request.
  Future<Map<String, dynamic>> put(String path,
      {Map<String, dynamic>? body, bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.put(
      uri,
      headers: _headers(auth: auth),
      body: body != null ? jsonEncode(body) : null,
    );
    return _parseResponse(response);
  }

  /// Parse HTTP response into the standard envelope.
  Map<String, dynamic> _parseResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return {
        'success': true,
        'data': body['data'] ?? body,
        'error': null,
        'statusCode': response.statusCode,
      };
    }

    return {
      'success': false,
      'data': null,
      'error': body['error'] ?? 'Request failed with status ${response.statusCode}',
      'statusCode': response.statusCode,
    };
  }

  // =========================================================================
  // AI Chat
  // =========================================================================

  /// Send a message to the AI astrologer backend.
  Future<Map<String, dynamic>> aiChat({
    required String prompt,
    required String personaId,
    required String userId,
  }) async {
    return post('/api/ai/chat',
        body: {'prompt': prompt, 'personaId': personaId, 'userId': userId},
        auth: true);
  }

  // =========================================================================
  // Authentication
  // =========================================================================

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final result = await post('/api/auth/register',
        body: {'email': email, 'password': password, 'name': name});
    if (result['success'] == true) {
      final data = result['data'] as Map<String, dynamic>;
      _authToken = data['accessToken'] as String?;
    }
    return result;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await post('/api/auth/login',
        body: {'email': email, 'password': password});
    if (result['success'] == true) {
      final data = result['data'] as Map<String, dynamic>;
      _authToken = data['accessToken'] as String?;
    }
    return result;
  }

  Future<Map<String, dynamic>> logout() async {
    final result = await post('/api/auth/logout', auth: true);
    clearAuthToken();
    return result;
  }

  Future<Map<String, dynamic>> me() async {
    return get('/api/auth/me', auth: true);
  }

  Future<Map<String, dynamic>> refresh() async {
    return post('/api/auth/refresh');
  }

  // =========================================================================
  // Kundli / Birth Chart
  // =========================================================================

  Future<Map<String, dynamic>> calculateKundli({
    required String dob,
    required String tob,
    required String placeOfBirth,
  }) async {
    return post('/api/kundli/calculate',
        body: {'dob': dob, 'tob': tob, 'placeOfBirth': placeOfBirth});
  }

  // =========================================================================
  // Panchang
  // =========================================================================

  Future<Map<String, dynamic>> getPanchang({
    required String date,
    required String location,
  }) async {
    return get(
        '/api/panchang?date=$date&location=${Uri.encodeComponent(location)}');
  }

  // =========================================================================
  // Horoscope
  // =========================================================================

  Future<Map<String, dynamic>> getHoroscope({
    required String sign,
    required String period,
  }) async {
    return get('/api/horoscope?sign=$sign&period=$period');
  }

  // =========================================================================
  // Payments
  // =========================================================================

  /// Create a Razorpay order for a payment.
  Future<Map<String, dynamic>> createPaymentOrder({
    required int amountInr,
    required String serviceId,
    required String userId,
  }) async {
    return post('/api/payment/create-order',
        body: {
          'amountInr': amountInr,
          'serviceId': serviceId,
          'userId': userId,
        },
        auth: true);
  }

  /// Verify a Razorpay payment signature.
  Future<Map<String, dynamic>> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    return post('/api/payment/verify',
        body: {
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
        },
        auth: true);
  }

  // =========================================================================
  // Astrologers
  // =========================================================================

  Future<Map<String, dynamic>> getAstrologers() async {
    return get('/api/astrologers');
  }

  Future<Map<String, dynamic>> getAstrologer(String id) async {
    return get('/api/astrologers/$id');
  }

  // =========================================================================
  // Admin
  // =========================================================================

  Future<Map<String, dynamic>> getAdminFacilities() async {
    return get('/api/admin/facilities', auth: true);
  }

  Future<Map<String, dynamic>> updateAdminFacility(String id,
      Map<String, dynamic> body) async {
    return put('/api/admin/facilities/$id', body: body, auth: true);
  }

  Future<Map<String, dynamic>> getAdminPayout() async {
    return get('/api/admin/payout', auth: true);
  }

  Future<Map<String, dynamic>> updateAdminPayout(Map<String, dynamic> body) async {
    return put('/api/admin/payout', body: body, auth: true);
  }

  void dispose() {
    _client.close();
  }
}

/// Singleton instance — uses platform-aware localhost default.
final apiService = ApiService();