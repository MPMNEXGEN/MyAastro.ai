import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Supported payment methods for MyAstro AI.
enum PaymentMethod {
  razorpay,
  upi,
  bankTransfer,
}

/// Payment and KYC service with Razorpay, UPI, and Bank Transfer support.
///
/// Razorpay credentials are loaded from the `.env` file at startup.
/// Copy `.env.example` to `.env` and fill in your real Razorpay Key ID,
/// Key Secret, UPI ID, and bank account details.
///
/// Never commit `.env` to version control.
class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  // ---------- Founder payout account details (demo defaults) ----------
  static const String payoutAccount = 'HDFC • 123456789012';
  static const String holderName = 'Shivaraj MPM';
  static const String upiId = 'shivaraj@upi';

  // ---------- Razorpay settings from .env ----------
  late final String _razorpayKeyId;
  late final String _razorpayKeySecret;
  late final String _razorpayUpiId;
  late final String _razorpayBankAccountName;
  late final String _razorpayBankAccountNumber;
  late final String _razorpayBankIfsc;
  late final String _razorpayBankAccountType;

  bool _envLoaded = false;

  // ---------- Razorpay plugin ----------
  late Razorpay _razorpay;

  /// Callback stream for payment events.
  final _paymentController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get paymentStream =>
      _paymentController.stream;

  /// Whether Razorpay is configured with a Key ID from .env.
  bool get isRazorpayConfigured => _envLoaded && _razorpayKeyId.isNotEmpty;

  /// Razorpay Key ID (public) — safe to expose in client code.
  String get razorpayKeyId => _razorpayKeyId;

  /// Razorpay Key Secret — keep server-side in production.
  /// Used for verifying payment signatures on your backend.
  String get razorpayKeySecret => _razorpayKeySecret;

  /// Razorpay UPI ID for payouts.
  String get razorpayUpiId => _razorpayUpiId;

  /// Razorpay bank account name.
  String get razorpayBankAccountName => _razorpayBankAccountName;

  /// Razorpay bank account number.
  String get razorpayBankAccountNumber => _razorpayBankAccountNumber;

  /// Razorpay bank IFSC code.
  String get razorpayBankIfsc => _razorpayBankIfsc;

  /// Razorpay bank account type (savings/current).
  String get razorpayBankAccountType => _razorpayBankAccountType;

  // ---------- UPI settings from .env ----------
  late final String _upiId;
  late final String _upiName;
  late final String _upiMerchantCode;

  /// UPI ID configured in .env (for direct UPI payments).
  String get upiIdConfigured => _upiId;

  /// UPI merchant name.
  String get upiName => _upiName;

  // ---------- Bank transfer settings from .env ----------
  late final String _bankAccountName;
  late final String _bankAccountNumber;
  late final String _bankIfsc;
  late final String _bankName;
  late final String _bankBranch;

  /// Bank account name for transfers.
  String get bankAccountName => _bankAccountName;

  /// Bank account number for transfers.
  String get bankAccountNumber => _bankAccountNumber;

  /// Bank IFSC code for transfers.
  String get bankIfsc => _bankIfsc;

  /// Bank name for transfers.
  String get bankName => _bankName;

  /// Bank branch for transfers.
  String get bankBranch => _bankBranch;

  // ---------- Initialization ----------

  /// Loads environment variables from `.env` and initializes Razorpay.
  /// Call this once in `main()` before `runApp()`.
  Future<void> initFromEnv() async {
    if (_envLoaded) return;

    // Load environment variables from .env file (non-fatal on web).
    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      debugPrint('payment dotenv.load skipped (no .env file): $e');
    }

    // Razorpay
    _razorpayKeyId = dotenv.env['RAZORPAY_KEY_ID'] ?? '';
    _razorpayKeySecret = dotenv.env['RAZORPAY_KEY_SECRET'] ?? '';
    _razorpayUpiId = dotenv.env['RAZORPAY_UPI_ID'] ?? '';
    _razorpayBankAccountName = dotenv.env['RAZORPAY_BANK_ACCOUNT_NAME'] ?? '';
    _razorpayBankAccountNumber =
        dotenv.env['RAZORPAY_BANK_ACCOUNT_NUMBER'] ?? '';
    _razorpayBankIfsc = dotenv.env['RAZORPAY_BANK_IFSC'] ?? '';
    _razorpayBankAccountType =
        dotenv.env['RAZORPAY_BANK_ACCOUNT_TYPE'] ?? 'savings';

    // UPI
    _upiId = dotenv.env['UPI_ID'] ?? _razorpayUpiId;
    _upiName = dotenv.env['UPI_NAME'] ?? 'MyAstro AI';
    _upiMerchantCode = dotenv.env['UPI_MERCHANT_CODE'] ?? '';

    // Bank transfer
    _bankAccountName =
        dotenv.env['BANK_ACCOUNT_NAME'] ?? _razorpayBankAccountName;
    _bankAccountNumber =
        dotenv.env['BANK_ACCOUNT_NUMBER'] ?? _razorpayBankAccountNumber;
    _bankIfsc = dotenv.env['BANK_IFSC'] ?? _razorpayBankIfsc;
    _bankName = dotenv.env['BANK_NAME'] ?? 'HDFC Bank';
    _bankBranch = dotenv.env['BANK_BRANCH'] ?? '';

    _envLoaded = true;

    // Auto-initialize Razorpay SDK if Key ID is present
    if (_razorpayKeyId.isNotEmpty) {
      _initRazorpaySdk();
    }
  }

  void _initRazorpaySdk() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  // ---------- KYC validation ----------

  /// Validates KYC documents with format checks.
  ///
  /// [pan] Permanent Account Number (format: 5 letters + 4 digits + 1 letter).
  /// [aadhaar] Aadhaar number (format: 12 digits).
  ///
  /// Returns true if both documents pass format validation.
  static bool validateKyc({required String pan, required String aadhaar}) {
    final panClean = pan.trim().toUpperCase();
    final aadhaarClean = aadhaar.trim();

    final panRegExp = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
    final aadhaarRegExp = RegExp(r'^\d{12}$');

    return panRegExp.hasMatch(panClean) && aadhaarRegExp.hasMatch(aadhaarClean);
  }

  // ---------- Payment handlers ----------

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _paymentController.add({
      'status': 'success',
      'paymentId': response.paymentId,
      'orderId': response.orderId,
      'signature': response.signature,
      'message': 'Payment successful',
    });
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _paymentController.add({
      'status': 'error',
      'code': response.code,
      'message': response.message ?? 'Payment failed',
    });
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _paymentController.add({
      'status': 'wallet',
      'walletName': response.walletName ?? '',
      'message': 'External wallet selected',
    });
  }

  // ---------- Razorpay checkout ----------

  /// Opens the Razorpay checkout UI.
  ///
  /// [amountInr] Amount in Indian Rupees (e.g., 299 for ₹299).
  /// [serviceId] The service being purchased.
  /// [userId] The user initiating the payment.
  /// [customerName] Customer name.
  /// [customerEmail] Customer email.
  /// [customerContact] Customer phone number.
  ///
  /// Listens to [paymentStream] for the final payment outcome.
  Future<void> openRazorpayCheckout({
    required int amountInr,
    required String serviceId,
    required String userId,
    String customerName = 'Customer',
    String customerEmail = '',
    String customerContact = '',
  }) async {
    if (!isRazorpayConfigured) {
      throw StateError(
          'Razorpay not configured. Add RAZORPAY_KEY_ID to your .env file.');
    }
    if (amountInr <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }

    // Razorpay expects amount in paise (₹1 = 100 paise)
    final amountInPaise = amountInr * 100;

    var options = {
      'key': _razorpayKeyId,
      'amount': amountInPaise,
      'name': 'MyAstro AI',
      'description': 'Astrology service: $serviceId',
      'order_id': '',
      'prefill': {
        'contact': customerContact,
        'email': customerEmail,
        'name': customerName,
      },
      'theme': {
        'color': '#F39C12',
      },
      'modal': {
        'undo': true,
        'close': true,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      _paymentController.add({
        'status': 'error',
        'message': 'Failed to open Razorpay checkout: $e',
      });
    }
  }

  // ---------- UPI payment ----------

  /// Opens a UPI payment intent (Google Pay, PhonePe, Paytm, etc.).
  ///
  /// [amountInr] Amount in Indian Rupees.
  /// [note] Transaction note/description.
  ///
  /// Launches the UPI app via `upi://pay` URL. Listens to [paymentStream]
  /// — note: UPI apps don't return a result to Flutter, so this opens the
  /// app and the user completes payment externally.
  Future<void> openUpiPayment({
    required int amountInr,
    required String note,
  }) async {
    if (_upiId.isEmpty) {
      throw StateError(
          'UPI ID not configured. Add UPI_ID to your .env file.');
    }
    if (amountInr <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }

    // Build UPI payment URL
    final upiUrl = Uri(
      scheme: 'upi',
      path: 'pay',
      queryParameters: {
        'pa': _upiId, // Payee VPA
        'pn': _upiName, // Payee name
        'mc': _upiMerchantCode, // Merchant code (optional)
        'tid': 'myastro_${DateTime.now().millisecondsSinceEpoch}', // Transaction ID
        'tr': 'myastro_txn_${DateTime.now().millisecondsSinceEpoch}', // Transaction ref
        'am': amountInr.toString(), // Amount in INR
        'cu': 'INR', // Currency
        'tn': note, // Transaction note
      },
    );

    final url = upiUrl.toString();

    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        _paymentController.add({
          'status': 'pending',
          'message': 'UPI payment opened. Complete payment in your UPI app.',
          'method': 'upi',
          'upiId': _upiId,
          'amountInr': amountInr,
        });
      } else {
        _paymentController.add({
          'status': 'error',
          'message': 'No UPI app found on this device.',
        });
      }
    } catch (e) {
      _paymentController.add({
        'status': 'error',
        'message': 'Failed to launch UPI payment: $e',
      });
    }
  }

  // ---------- Bank transfer ----------

  /// Returns bank transfer details for manual payment.
  ///
  /// [amountInr] Amount to transfer.
  /// [reference] Payment reference/transaction ID.
  ///
  /// Returns a map with all bank details needed for the user to make a
  /// manual bank transfer (NEFT/RTGS/IMPS).
  Map<String, dynamic> getBankTransferDetails({
    required int amountInr,
    String? reference,
  }) {
    if (amountInr <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }

    final txnRef = reference ?? 'MYASTRO_${DateTime.now().millisecondsSinceEpoch}';

    return {
      'method': 'bank_transfer',
      'amountInr': amountInr,
      'currency': 'INR',
      'bankName': _bankName,
      'branch': _bankBranch,
      'accountName': _bankAccountName,
      'accountNumber': _bankAccountNumber,
      'ifsc': _bankIfsc,
      'reference': txnRef,
      'note': 'MyAstro AI - $txnRef',
      'status': 'pending',
      'message':
          'Please transfer ₹$amountInr to the bank account above. Share the reference ID: $txnRef',
    };
  }

  /// Simulated payment confirmation (used when Razorpay is not configured).
  static Future<Map<String, dynamic>> confirmPayment(
    String paymentIntentId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return {
      'paymentIntentId': paymentIntentId,
      'status': 'succeeded',
      'confirmedAt': DateTime.now().toIso8601String(),
      'demoMode': true,
    };
  }

  void dispose() {
    _razorpay.clear();
    _paymentController.close();
  }
}
