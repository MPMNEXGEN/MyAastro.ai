import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';
import 'kundli_result_screen.dart';

class KundliInputScreen extends StatefulWidget {
  const KundliInputScreen({super.key});

  @override
  State<KundliInputScreen> createState() => _KundliInputScreenState();
}

class _KundliInputScreenState extends State<KundliInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _tobController = TextEditingController();
  final _placeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _latitudeController = TextEditingController();

  String _gender = 'Male';
  String _ayanamsa = 'Lahiri';
  String _chartStyle = 'North Indian';
  bool _isLoading = false;
  String? _error;

  static const _ayanamsaOptions = [
    'Lahiri (N.C. Lahiri)',
    'K.P. New',
    'K.P. Old',
    'B.V. Raman',
    'K.P. Khullar',
    'Sayan',
  ];

  static const _chartStyleOptions = ['North Indian', 'South Indian', 'East Indian'];

  @override
  void initState() {
    super.initState();
    _nameController.text = 'Aanya Sharma';
    _dobController.text = '1996-05-18';
    _tobController.text = '06:42';
    _placeController.text = 'Bengaluru, Karnataka';
    _longitudeController.text = '77.5946';
    _latitudeController.text = '12.9716';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _tobController.dispose();
    _placeController.dispose();
    _longitudeController.dispose();
    _latitudeController.dispose();
    super.dispose();
  }

  Future<void> _calculateKundli() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await apiService.calculateKundli(
        dob: _dobController.text.trim(),
        tob: _tobController.text.trim(),
        placeOfBirth: _placeController.text.trim(),
      );

      if (result['success'] == true) {
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => KundliResultScreen(
                chartData: result['data'],
                birthInfo: {
                  'name': _nameController.text.trim(),
                  'gender': _gender,
                  'dob': _dobController.text.trim(),
                  'tob': _tobController.text.trim(),
                  'placeOfBirth': _placeController.text.trim(),
                  'longitude': _longitudeController.text.trim(),
                  'latitude': _latitudeController.text.trim(),
                  'ayanamsa': _ayanamsa,
                  'chartStyle': _chartStyle,
                },
              ),
            ),
          );
        }
      } else {
        setState(() {
          _error = result['error'] ?? 'Failed to calculate Kundli';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Connection error. Using demo mode: $e';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Kundli'),
        centerTitle: false,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Birth Details',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter accurate birth details for a precise Vedic chart',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // Name
            _buildTextField(
              controller: _nameController,
              label: 'Full Name',
              icon: Icons.person_outline_rounded,
              validator: (v) => v == null || v.isEmpty ? 'Name required' : null,
            ),
            const SizedBox(height: 16),

            // Gender
            _buildDropdown(
              label: 'Gender',
              value: _gender,
              items: const ['Male', 'Female'],
              onChanged: (v) => setState(() => _gender = v!),
              icon: Icons.transgender_rounded,
            ),
            const SizedBox(height: 16),

            // Date of Birth
            _buildTextField(
              controller: _dobController,
              label: 'Date of Birth (YYYY-MM-DD)',
              icon: Icons.calendar_today_rounded,
              validator: (v) {
                if (v == null || v.isEmpty) return 'DOB required';
                try {
                  DateTime.parse(v);
                  return null;
                } catch (_) {
                  return 'Use YYYY-MM-DD';
                }
              },
            ),
            const SizedBox(height: 16),

            // Time of Birth
            _buildTextField(
              controller: _tobController,
              label: 'Time of Birth (24-hour, HH:MM)',
              icon: Icons.access_time_rounded,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Time required';
                final parts = v.split(':');
                if (parts.length != 2) return 'Use HH:MM';
                final h = int.tryParse(parts[0]);
                final m = int.tryParse(parts[1]);
                if (h == null || h < 0 || h > 23) return 'Invalid hour';
                if (m == null || m < 0 || m > 59) return 'Invalid minute';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Place of Birth
            _buildTextField(
              controller: _placeController,
              label: 'Place of Birth (City, State)',
              icon: Icons.location_city_rounded,
              validator: (v) => v == null || v.isEmpty ? 'Place required' : null,
            ),
            const SizedBox(height: 16),

            // Advanced Settings
            const Text(
              'Advanced Settings',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _longitudeController,
                    label: 'Longitude',
                    icon: Icons.analytics_rounded,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _latitudeController,
                    label: 'Latitude',
                    icon: Icons.analytics_rounded,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildDropdown(
              label: 'Ayanamsa',
              value: _ayanamsa,
              items: _ayanamsaOptions,
              onChanged: (v) => setState(() => _ayanamsa = v!),
              icon: Icons.settings_rounded,
            ),
            const SizedBox(height: 16),

            _buildDropdown(
              label: 'Chart Style',
              value: _chartStyle,
              items: _chartStyleOptions,
              onChanged: (v) => setState(() => _chartStyle = v!),
              icon: Icons.view_list_rounded,
            ),
            const SizedBox(height: 28),

            if (_error != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            if (_error != null) const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _calculateKundli,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Generate Kundli', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your chart is calculated using Vedic Jyotish algorithms. AI astrologers can then interpret it for you.',
              style: TextStyle(fontSize: 12, color: Colors.black54, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primaryPurple),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.primaryPurple)),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
    required IconData icon,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: (String? v) => onChanged(v!),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primaryPurple),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.primaryPurple)),
      ),
    );
  }
}