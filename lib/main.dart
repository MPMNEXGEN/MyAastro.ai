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

  // Load environment variables from .env file
  await dotenv.load(fileName: '.env');

  await initializeDateFormatting();
  await FirebaseService.instance.initialize();
  await AdminCatalogService.instance.load();

  // Initialize Razorpay from .env credentials
  await PaymentService.instance.initFromEnv();

  // Configure API service base URL from .env
  final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3001';
  apiService.setBaseUrl(apiBaseUrl);
  apiService.setAuthToken(null); // fresh start

  runApp(const MyAstroApp());
}