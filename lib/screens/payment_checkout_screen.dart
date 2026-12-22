import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/payment_service.dart';

/// Payment checkout screen — supports Razorpay, UPI, and Bank Transfer.
///
/// The user selects a payment method, enters the amount, and completes
/// payment. Results come through [PaymentService.instance.paymentStream].
class PaymentCheckoutScreen extends StatefulWidget {
  /// The service being purchased (e.g., 'kundli', 'ai-chat', 'consult').
  final String serviceId;

  /// Default amount in INR (optional — user can override).
  final int? defaultAmountInr;

  const PaymentCheckoutScreen({
    super.key,
    required this.serviceId,
    this.defaultAmountInr,
  });

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  final _paymentService = PaymentService.instance;
  final _amountController = TextEditingController();
  final _nameController = TextEditingController(text: 'Customer');
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();

  PaymentMethod _selectedMethod = PaymentMethod.razorpay;
  String? _statusMessage;
  bool _isProcessing = false;

  StreamSubscription? _paymentSubscription;

  @override
  void initState() {
    super.initState();
    if (widget.defaultAmountInr != null) {
      _amountController.text = widget.defaultAmountInr.toString();
    }

    _paymentSubscription = _paymentService.paymentStream.listen((event) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusMessage = event['message'] as String?;
      });
      if (event['status'] == 'success') {
        _showSuccessDialog(event);
      } else if (event['status'] == 'error') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(event['message'] as String? ?? 'Payment failed'),
              backgroundColor: Colors.red),
        );
      } else if (event['status'] == 'pending') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(event['message'] as String? ?? 'Payment pending'),
              backgroundColor: Colors.orange),
        );
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _paymentSubscription?.cancel();
    super.dispose();
  }

  int? _parseAmount() {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return null;
    return amount;
  }

  Future<void> _processPayment() async {
    final amount = _parseAmount();
    if (amount == null) {
      setState(() => _statusMessage = 'Please enter a valid amount.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = null;
    });

    try {
      switch (_selectedMethod) {
        case PaymentMethod.razorpay:
          await _paymentService.openRazorpayCheckout(
            amountInr: amount,
            serviceId: widget.serviceId,
            userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
            customerName: _nameController.text.trim(),
            customerEmail: _emailController.text.trim(),
            customerContact: _contactController.text.trim(),
          );
          break;
        case PaymentMethod.upi:
          await _paymentService.openUpiPayment(
            amountInr: amount,
            note: 'MyAstro AI - ${widget.serviceId}',
          );
          break;
        case PaymentMethod.bankTransfer:
          final details = _paymentService.getBankTransferDetails(
            amountInr: amount,
            reference: 'MYASTRO_${DateTime.now().millisecondsSinceEpoch}',
          );
          _showBankTransferDialog(details);
          break;
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusMessage = e.toString();
      });
    }
  }

  void _showBankTransferDialog(Map<String, dynamic> details) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Bank Transfer Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Amount: ₹${details['amountInr']}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 12),
              _DetailRow(label: 'Bank', value: details['bankName'] as String),
              _DetailRow(
                  label: 'Branch', value: details['branch'] as String),
              _DetailRow(label: 'Account Name',
                  value: details['accountName'] as String),
              _DetailRow(label: 'Account Number',
                  value: details['accountNumber'] as String),
              _DetailRow(label: 'IFSC', value: details['ifsc'] as String),
              const SizedBox(height: 12),
              Text('Reference: ${details['reference']}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: Colors.blue)),
              const SizedBox(height: 8),
              const Text(
                'Please transfer the amount and share this reference ID with us.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  void _showSuccessDialog(Map<String, dynamic> event) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Payment Successful'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Payment ID: ${event['paymentId'] ?? 'N/A'}'),
            Text('Amount: ₹$_amountController.text'),
            Text('Service: ${widget.serviceId}'),
          ],
        ),
        actions: [
          FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, true);
              },
              child: const Text('Done')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pay for ${widget.serviceId}',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 20)),
            const SizedBox(height: 8),
            const Text(
                'Select a payment method and enter the amount to complete your purchase.',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 24),

            // Amount field
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount (INR)',
                prefixText: '₹ ',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),

            // Customer details (for Razorpay)
            if (_selectedMethod == PaymentMethod.razorpay) ...[
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12))),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _contactController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                    labelText: 'Phone',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12))),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12))),
              ),
              const SizedBox(height: 20),
            ],

            // Payment method selection
            const Text('Payment method',
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 12),
            ...PaymentMethod.values.map((method) {
              final isSelected = _selectedMethod == method;
              return GestureDetector(
                onTap: () => setState(() => _selectedMethod = method),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF3E5D8)
                        : Colors.white,
                    border: Border.all(
                        color: isSelected
                            ? const Color(0xFFF39C12)
                            : Colors.black12,
                        width: isSelected ? 2 : 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFF39C12).withValues(alpha: 0.2)
                            : Colors.black.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _methodIcon(method),
                        color: isSelected
                            ? const Color(0xFFF39C12)
                            : Colors.black54,
                        size: 22,
                      ),
                    ),
                    title: Text(_methodName(method),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(_methodDescription(method),
                        style: const TextStyle(fontSize: 11,
                            color: Colors.black54)),
                    trailing: Icon(
                      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: isSelected
                          ? const Color(0xFFF39C12)
                          : Colors.black54,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),

            // Status message
            if (_statusMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: _isProcessing
                        ? const Color(0xFFFDECEA)
                        : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    if (_isProcessing)
                      const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    if (!(_isProcessing) &&
                        _statusMessage!.contains('successful'))
                      const Icon(Icons.check_circle,
                          color: Colors.green, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(_statusMessage!,
                            style: TextStyle(
                                color: _isProcessing
                                    ? Colors.black54
                                    : Colors.green))),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Pay button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF39C12),
                    foregroundColor: Colors.white),
                child: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Pay Now',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ),

            const SizedBox(height: 16),

            // Configured methods info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EE),
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Configured payment methods',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 8),
                  _MethodInfoRow(
                      label: 'Razorpay',
                      configured:
                          _paymentService.isRazorpayConfigured,
                      detail: _paymentService.razorpayKeyId.isEmpty
                          ? 'Not configured'
                          : '${_paymentService.razorpayKeyId.substring(0, 8)}...'),
                  _MethodInfoRow(
                      label: 'UPI',
                      configured: _paymentService.upiIdConfigured.isNotEmpty,
                      detail: _paymentService.upiIdConfigured.isEmpty
                          ? 'Not configured'
                          : _paymentService.upiIdConfigured),
                  _MethodInfoRow(
                      label: 'Bank Transfer',
                      configured:
                          _paymentService.bankAccountName.isNotEmpty,
                      detail: _paymentService.bankAccountName.isEmpty
                          ? 'Not configured'
                          : '${_paymentService.bankAccountName} • ${_paymentService.bankIfsc}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _methodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.razorpay:
        return Icons.credit_card;
      case PaymentMethod.upi:
        return Icons.mobile_friendly;
      case PaymentMethod.bankTransfer:
        return Icons.account_balance;
    }
  }

  String _methodName(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.razorpay:
        return 'Razorpay';
      case PaymentMethod.upi:
        return 'UPI (GPay, PhonePe, Paytm)';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer (NEFT/RTGS/IMPS)';
    }
  }

  String _methodDescription(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.razorpay:
        return 'Pay with card, UPI, netbanking via Razorpay';
      case PaymentMethod.upi:
        return 'Pay directly from your UPI app';
      case PaymentMethod.bankTransfer:
        return 'Manual bank transfer — share reference ID';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54))),
            Expanded(
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700))),
          ],
        ),
      );
}

class _MethodInfoRow extends StatelessWidget {
  final String label;
  final bool configured;
  final String detail;

  const _MethodInfoRow({
    required this.label,
    required this.configured,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Icon(configured ? Icons.check_circle : Icons.cancel,
                color: configured ? Colors.green : Colors.grey,
                size: 16),
            const SizedBox(width: 8),
            Expanded(
                child: Text(label,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            Text(detail,
                style: TextStyle(fontSize: 11,
                    color: configured ? Colors.black87 : Colors.black54)),
          ],
        ),
      );
}

/// Launches a UPI payment URL directly (standalone helper).
///
/// [upiId] The payee VPA (e.g., name@upi).
/// [amountInr] Amount in Indian Rupees.
/// [note] Transaction note.
Future<void> launchUpiPayment({
  required String upiId,
  required int amountInr,
  required String note,
  String name = 'MyAstro AI',
}) async {
  final upiUrl = Uri(
    scheme: 'upi',
    path: 'pay',
    queryParameters: {
      'pa': upiId,
      'pn': name,
      'tid': 'myastro_${DateTime.now().millisecondsSinceEpoch}',
      'tr': 'myastro_txn_${DateTime.now().millisecondsSinceEpoch}',
      'am': amountInr.toString(),
      'cu': 'INR',
      'tn': note,
    },
  );

  if (await canLaunchUrl(upiUrl)) {
    await launchUrl(upiUrl, mode: LaunchMode.externalApplication);
  }
}
