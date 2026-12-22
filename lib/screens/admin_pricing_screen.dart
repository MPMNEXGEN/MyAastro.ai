import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../models/ai_astrologer.dart';
import '../services/admin_catalog_service.dart';
import '../services/payment_service.dart';
import '../widgets/ai_astrologer_avatar.dart';

class AdminPricingScreen extends StatefulWidget {
  const AdminPricingScreen({super.key});

  @override
  State<AdminPricingScreen> createState() => _AdminPricingScreenState();
}

class _AdminPricingScreenState extends State<AdminPricingScreen> {
  final _catalog = AdminCatalogService.instance;

  @override
  void initState() {
    super.initState();
    _catalog.load();
  }

  Future<void> _editFacility(AstrologyFacility facility) async {
    final updated = await showDialog<AstrologyFacility>(
      context: context,
      builder: (_) => _EditFacilityDialog(facility: facility),
    );
    if (updated == null) return;
    await _catalog.updateFacility(updated);
    if (mounted) _showSaved();
  }

  Future<void> _editAiRate(AIAstrologer astrologer) async {
    final price = await showDialog<int>(
      context: context,
      builder: (_) => _EditRateDialog(
        title: '${astrologer.name} · ${astrologer.title}',
        initialPrice: _catalog.aiRateFor(astrologer.id),
      ),
    );
    if (price == null) return;
    await _catalog.updateAiRate(astrologer.id, price);
    if (mounted) _showSaved();
  }

  Future<void> _editPayoutProfile() async {
    final profile = await showDialog<FounderPayoutProfile>(
      context: context,
      builder: (_) => _EditPayoutProfileDialog(profile: _catalog.payoutProfile),
    );
    if (profile == null) return;
    await _catalog.updatePayoutProfile(profile);
    if (mounted) _showSaved();
  }

  void _showSaved() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Admin settings saved on this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin settings')),
      body: AnimatedBuilder(
        animation: _catalog,
        builder: (context, _) {
          final profile = _catalog.payoutProfile;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
            children: [
              Text('Services & price chart',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text(
                  'Manage what clients can book and what each service costs.',
                  style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 18),
              _FounderSettlementCard(
                  profile: profile, onEdit: _editPayoutProfile),
              const SizedBox(height: 24),
              const _SectionTitle(
                  title: 'App facilities',
                  subtitle: 'Client-facing services and billing units'),
              const SizedBox(height: 10),
              ..._catalog.facilities.map((facility) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _FacilityRow(
                      facility: facility,
                      onEdit: () => _editFacility(facility),
                      onEnabledChanged: (enabled) => _catalog
                          .updateFacility(facility.copyWith(enabled: enabled)),
                    ),
                  )),
              const SizedBox(height: 18),
              const _SectionTitle(
                  title: 'AI astrologer rates',
                  subtitle:
                      'Each guide can have an independent per-minute price'),
              const SizedBox(height: 10),
              ...aiAstrologers.map((astrologer) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _AiRateRow(
                      astrologer: astrologer,
                      price: _catalog.aiRateFor(astrologer.id),
                      onEdit: () => _editAiRate(astrologer),
                    ),
                  )),
              const SizedBox(height: 14),
              const Text(
                'Production note: the app currently saves this preview catalog locally. Live client prices and payouts must be read and verified by your secure admin backend.',
                style: TextStyle(
                    color: Colors.black54, fontSize: 11, height: 1.45),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FounderSettlementCard extends StatelessWidget {
  final FounderPayoutProfile profile;
  final VoidCallback onEdit;

  const _FounderSettlementCard({required this.profile, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final connected = profile.provider != 'Not connected';
    final isRazorpay = profile.provider == 'Razorpay';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4F0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD8E5DB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_rounded,
                  color: Color(0xFF43735A)),
              const SizedBox(width: 9),
              const Expanded(
                  child: Text('Founder settlement',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                    color: connected
                        ? const Color(0xFFDDEFE2)
                        : const Color(0xFFFFEAC9),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(connected ? 'REFERENCE SAVED' : 'SETUP REQUIRED',
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: connected
                            ? const Color(0xFF376C4D)
                            : const Color(0xFF87540F))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _PayoutDetail(label: 'Provider', value: profile.provider),
          _PayoutDetail(label: 'Beneficiary', value: profile.beneficiaryName),
          _PayoutDetail(
              label: 'Merchant reference', value: profile.merchantReference),
          _PayoutDetail(
              label: 'Destination',
              value: profile.destinationLast4.isEmpty
                  ? 'Not configured'
                  : '•••• ${profile.destinationLast4}'),
          if (isRazorpay) ...[
            const SizedBox(height: 9),
            _PayoutDetail(
                label: 'Razorpay Key ID',
                value: profile.razorpayKeyId.isEmpty
                    ? 'Not set'
                    : '${profile.razorpayKeyId.substring(0, 8)}...'),
            _PayoutDetail(
                label: 'UPI ID',
                value: profile.razorpayUpiId.isEmpty
                    ? 'Not set'
                    : profile.razorpayUpiId),
            _PayoutDetail(
                label: 'Bank account',
                value: profile.razorpayBankAccountName.isEmpty
                    ? 'Not set'
                    : profile.razorpayBankAccountName),
            _PayoutDetail(
                label: 'Bank IFSC',
                value: profile.razorpayBankIfsc.isEmpty
                    ? 'Not set'
                    : profile.razorpayBankIfsc),
            _PayoutDetail(
                label: 'Account type',
                value: profile.razorpayBankAccountType),
          ],
          const SizedBox(height: 9),
          const Text(
            'Money is settled by your payment provider. Set or replace the real bank destination and API credentials through your provider’s verified dashboard/backend. Secret keys are handled by Razorpay SDK and never logged by this app.',
            style: TextStyle(fontSize: 10, color: Colors.black54, height: 1.4),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit payout profile'),
            style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryPurple),
          ),
        ],
      ),
    );
  }
}

class _PayoutDetail extends StatelessWidget {
  final String label;
  final String value;

  const _PayoutDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            SizedBox(
                width: 126,
                child: Text(label,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.black54))),
            Expanded(
                child: Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700))),
          ],
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ],
      );
}

class _FacilityRow extends StatelessWidget {
  final AstrologyFacility facility;
  final VoidCallback onEdit;
  final ValueChanged<bool> onEnabledChanged;

  const _FacilityRow(
      {required this.facility,
      required this.onEdit,
      required this.onEnabledChanged});

  @override
  Widget build(BuildContext context) {
    final price = facility.priceInr == 0
        ? 'Free'
        : '₹${facility.priceInr} ${facility.billingUnit}';
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 8, 12),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(facility.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 3),
                Text(facility.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 10, color: Colors.black54)),
                const SizedBox(height: 5),
                Text(price,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryPurple,
                        fontSize: 12)),
              ],
            ),
          ),
          Switch.adaptive(value: facility.enabled, onChanged: onEnabledChanged),
          IconButton(
              tooltip: 'Edit ${facility.name}',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 20)),
        ],
      ),
    );
  }
}

class _AiRateRow extends StatelessWidget {
  final AIAstrologer astrologer;
  final int price;
  final VoidCallback onEdit;

  const _AiRateRow(
      {required this.astrologer, required this.price, required this.onEdit});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            AIAstrologerAvatar(astrologer: astrologer, size: 44),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(astrologer.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13)),
                  Text('${astrologer.grade} · ${astrologer.domain.label}',
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 10))
                ])),
            Text('₹$price/min',
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryPurple)),
            IconButton(
                tooltip: 'Edit ${astrologer.name} rate',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 20)),
          ],
        ),
      );
}

class _EditFacilityDialog extends StatefulWidget {
  final AstrologyFacility facility;

  const _EditFacilityDialog({required this.facility});

  @override
  State<_EditFacilityDialog> createState() => _EditFacilityDialogState();
}

class _EditFacilityDialogState extends State<_EditFacilityDialog> {
  late final _nameController =
      TextEditingController(text: widget.facility.name);
  late final _priceController =
      TextEditingController(text: widget.facility.priceInr.toString());
  late String _billingUnit = widget.facility.billingUnit;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('Edit ${widget.facility.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Service name')),
              const SizedBox(height: 10),
              TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Price (INR)')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _billingUnit,
                decoration: const InputDecoration(labelText: 'Billing unit'),
                items: const ['Free', 'per minute', 'per session', 'per report']
                    .map((unit) =>
                        DropdownMenuItem(value: unit, child: Text(unit)))
                    .toList(),
                onChanged: (unit) {
                  if (unit != null) setState(() => _billingUnit = unit);
                },
              ),
              if (_error != null)
                Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red))),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: _save, child: const Text('Save changes')),
        ],
      );

  void _save() {
    final name = _nameController.text.trim();
    final price = int.tryParse(_priceController.text);
    if (name.isEmpty || price == null) {
      setState(() => _error = 'Enter a service name and valid price.');
      return;
    }
    Navigator.pop(
        context,
        widget.facility
            .copyWith(name: name, priceInr: price, billingUnit: _billingUnit));
  }
}

class _EditRateDialog extends StatefulWidget {
  final String title;
  final int initialPrice;

  const _EditRateDialog({required this.title, required this.initialPrice});

  @override
  State<_EditRateDialog> createState() => _EditRateDialogState();
}

class _EditRateDialogState extends State<_EditRateDialog> {
  late final _controller =
      TextEditingController(text: widget.initialPrice.toString());
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title, style: const TextStyle(fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Rate in INR per minute', prefixText: '₹')),
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child:
                      Text(_error!, style: const TextStyle(color: Colors.red))),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: _save, child: const Text('Update rate')),
        ],
      );

  void _save() {
    final price = int.tryParse(_controller.text);
    if (price == null || price < 1) {
      setState(() => _error = 'Enter a rate of at least ₹1 per minute.');
      return;
    }
    Navigator.pop(context, price);
  }
}

class _EditPayoutProfileDialog extends StatefulWidget {
  final FounderPayoutProfile profile;

  const _EditPayoutProfileDialog({required this.profile});

  @override
  State<_EditPayoutProfileDialog> createState() =>
      _EditPayoutProfileDialogState();
}

class _EditPayoutProfileDialogState extends State<_EditPayoutProfileDialog> {
  late final _beneficiaryController =
      TextEditingController(text: widget.profile.beneficiaryName);
  late final _referenceController = TextEditingController(
      text: widget.profile.merchantReference == 'Not configured'
          ? ''
          : widget.profile.merchantReference);
  late final _lastFourController =
      TextEditingController(text: widget.profile.destinationLast4);

  late String _provider = widget.profile.provider;
  String? _error;

  static const _providers = [
    'Not connected',
    'Razorpay',
    'Stripe',
    'Other provider'
  ];

  @override
  void dispose() {
    _beneficiaryController.dispose();
    _referenceController.dispose();
    _lastFourController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paymentService = PaymentService.instance;
    final razorpayConfigured = paymentService.isRazorpayConfigured;
    return AlertDialog(
      title: const Text('Founder payout profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _providers.contains(_provider)
                  ? _provider
                  : 'Other provider',
              decoration:
                  const InputDecoration(labelText: 'Payment provider'),
              items: _providers
                  .map((provider) => DropdownMenuItem(
                      value: provider, child: Text(provider)))
                  .toList(),
              onChanged: (provider) {
                if (provider != null) setState(() => _provider = provider);
              },
            ),
            TextField(
                controller: _beneficiaryController,
                decoration: const InputDecoration(
                    labelText: 'Beneficiary display name')),
            TextField(
                controller: _referenceController,
                decoration: const InputDecoration(
                    labelText: 'Merchant account reference')),
            TextField(
                controller: _lastFourController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4)
                ],
                decoration: const InputDecoration(
                    labelText: 'Destination last 4 digits',
                    prefixText: '•••• ')),
            if (razorpayConfigured) ...[
              const SizedBox(height: 16),
              const Text('Razorpay (from .env)',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 8),
              _PayoutDetail(
                  label: 'Key ID',
                  value: paymentService.razorpayKeyId.isEmpty
                      ? 'Not set'
                      : '${paymentService.razorpayKeyId.substring(0, 8)}...'),
              _PayoutDetail(
                  label: 'UPI ID',
                  value: paymentService.razorpayUpiId.isEmpty
                      ? 'Not set'
                      : paymentService.razorpayUpiId),
              _PayoutDetail(
                  label: 'Bank account',
                  value: paymentService.razorpayBankAccountName.isEmpty
                      ? 'Not set'
                      : paymentService.razorpayBankAccountName),
              _PayoutDetail(
                  label: 'Bank IFSC',
                  value: paymentService.razorpayBankIfsc.isEmpty
                      ? 'Not set'
                      : paymentService.razorpayBankIfsc),
              _PayoutDetail(
                  label: 'Account type',
                  value: paymentService.razorpayBankAccountType),
              const SizedBox(height: 8),
              const Text(
                'Edit Razorpay credentials in your .env file and restart the app.',
                style: TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'For safety, this app stores only the provider reference and last 4 digits. Add or replace the full bank destination through your provider’s verified dashboard/backend.',
              style: TextStyle(
                  fontSize: 11, color: Colors.black54, height: 1.4),
            ),
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red))),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save profile')),
      ],
    );
  }

  void _save() {
    final beneficiary = _beneficiaryController.text.trim();
    final reference = _referenceController.text.trim();
    final lastFour = _lastFourController.text.trim();
    if (beneficiary.isEmpty || lastFour.isNotEmpty && lastFour.length != 4) {
      setState(() => _error =
          'Add the beneficiary name and, if entered, exactly 4 destination digits.');
      return;
    }
    Navigator.pop(
      context,
      FounderPayoutProfile(
        provider: _provider,
        beneficiaryName: beneficiary,
        merchantReference: reference.isEmpty ? 'Not configured' : reference,
        destinationLast4: lastFour,
        razorpayKeyId: PaymentService.instance.razorpayKeyId,
        razorpayKeySecret: PaymentService.instance.razorpayKeySecret,
        razorpayUpiId: PaymentService.instance.razorpayUpiId,
        razorpayBankAccountName:
            PaymentService.instance.razorpayBankAccountName,
        razorpayBankAccountNumber:
            PaymentService.instance.razorpayBankAccountNumber,
        razorpayBankIfsc: PaymentService.instance.razorpayBankIfsc,
        razorpayBankAccountType:
            PaymentService.instance.razorpayBankAccountType,
      ),
    );
  }
}
