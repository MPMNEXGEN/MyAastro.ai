import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'services/admin_catalog_service.dart';
import 'services/api_service.dart';
import 'services/firebase_service.dart';
import 'services/payment_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file (non-fatal on web).
  // On Flutter Web, .env is not bundled as a web asset — load() will fail.
  // We catch the error and fall back to defaults so the app still runs.
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    // .env not found (common on Web) — continue with defaults.
    debugPrint('dotenv.load skipped (no .env file): $e');
  }

  await initializeDateFormatting();

  // Firebase initialization is non-fatal — app runs in demo mode if not configured.
  try {
    await FirebaseService.instance.initialize();
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }

  // Admin catalog load is non-fatal.
  try {
    await AdminCatalogService.instance.load();
  } catch (e) {
    debugPrint('Admin catalog load skipped: $e');
  }

  // Initialize Razorpay from .env credentials (non-fatal).
  try {
    await PaymentService.instance.initFromEnv();
  } catch (e) {
    debugPrint('Razorpay init skipped: $e');
  }

  // Configure API service base URL from .env (default localhost on web/dev).
  final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3001';
  apiService.setBaseUrl(apiBaseUrl);
  apiService.setAuthToken(null); // fresh start

  runApp(const MyAstroApp());
}
