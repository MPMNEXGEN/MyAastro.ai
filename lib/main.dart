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

  // ---- Load .env (non-fatal on web) ----
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('dotenv.load skipped (no .env file): $e');
  }

  await initializeDateFormatting();

  // ---- Firebase (non-fatal) ----
  try {
    await FirebaseService.instance.initialize();
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }

  // ---- Admin catalog (non-fatal) ----
  try {
    await AdminCatalogService.instance.load();
  } catch (e) {
    debugPrint('Admin catalog load skipped: $e');
  }

  // ---- Razorpay (non-fatal) ----
  try {
    await PaymentService.instance.initFromEnv();
  } catch (e) {
    debugPrint('Razorpay init skipped: $e');
  }

  // ---- API base URL ----
  final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3001';
  apiService.setBaseUrl(apiBaseUrl);
  apiService.setAuthToken(null);

  runApp(const MyAstroApp());
}
