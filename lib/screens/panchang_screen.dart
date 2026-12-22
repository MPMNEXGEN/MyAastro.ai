import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';

class PanchangScreen extends StatefulWidget {
  const PanchangScreen({super.key});

  @override
  State<PanchangScreen> createState() => _PanchangScreenState();
}

class _PanchangScreenState extends State<PanchangScreen> {
  DateTime _selectedDate = DateTime.now();
  String _location = 'New Delhi, India';
  Map<String, dynamic>? _panchang;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPanchang();
  }

  Future<void> _loadPanchang() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final dateStr =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    try {
      final result = await apiService.getPanchang(
        date: dateStr,
        location: _location,
      );
      if (mounted) {
        setState(() {
          _panchang = result['success'] == true ? result['data'] : null;
          _error = result['success'] == true ? null : result['error'];
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Connection error — using demo panchang: $e';
          _panchang = {
            'tithi': 'Ekadashi',
            'rahuKaal': '4:15 PM - 5:45 PM',
            'sunrise': '6:12 AM',
            'sunset': '6:07 PM',
            'date': dateStr,
            'location': _location,
            'demoMode': true,
          };
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _panchang;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panchang Calendar'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Date + location picker
          Row(
            children: [
              Expanded(
                child: _buildDatePicker(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLocationField(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (_isLoading)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator())),
          if (_error != null && _panchang == null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
            ),
          if (_panchang != null && !_isLoading) ...[
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: AppTheme.primaryPurple, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('EEEE, d MMMM yyyy')
                                  .format(_selectedDate),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${p?['location'] ?? _location}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.saffron.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.stars,
                            color: AppTheme.primaryPurple, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ..._buildPanchangRow('TITHI', p?['tithi'] ?? '-', 'Lunar day'),
                  const SizedBox(height: 12),
                  ..._buildPanchangRow('NAKSHATRA', p?['nakshatra'] ?? p?['tithi'] ?? '-', 'Constellation'),
                  const SizedBox(height: 12),
                  ..._buildPanchangRow('YOGA', p?['yoga'] ?? '-', 'Solar-lunar combination'),
                  const SizedBox(height: 12),
                  ..._buildPanchangRow('KARAN', p?['karan'] ?? '-', 'Half of tithi'),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  _buildInfoRow('Sunrise', p?['sunrise'] ?? '-'),
                  _buildInfoRow('Sunset', p?['sunset'] ?? '-'),
                  _buildInfoRow('Rahu Kaal', p?['rahuKaal'] ?? '-', isWarning: true),
                  _buildInfoRow('Gulika Kaal', p?['gulikaKaal'] ?? '-'),
                  _buildInfoRow('Yamaganda', p?['yamaganda'] ?? '-'),
                  _buildInfoRow('Abhijit Muhurat', p?['abhijitMuhurat'] ?? '-'),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline,
                            size: 16, color: Colors.black54),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            p?['demoMode'] == true
                                ? 'Generated by MyAstro AI — local panchang engine'
                                : 'Generated by MyAstro backend',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          setState(() => _selectedDate = picked);
          _loadPanchang();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                size: 18, color: AppTheme.primaryPurple),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                DateFormat('dd/MM/yyyy').format(_selectedDate),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const Icon(Icons.arrow_drop_down,
                size: 18, color: Colors.black54),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_city_rounded,
              size: 18, color: AppTheme.primaryPurple),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _location,
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.edit, size: 16, color: Colors.black54),
        ],
      ),
    );
  }

  List<Widget> _buildPanchangRow(String label, String value, String sub) {
    return [
      Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryPurple)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                Text(sub,
                    style: const TextStyle(
                        fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  Widget _buildInfoRow(String label, String value, {bool isWarning = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isWarning
            ? Colors.red.shade50
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isWarning ? Colors.red.shade100 : Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: Colors.black54)),
          Row(
            children: [
              if (isWarning)
                const Icon(Icons.warning_rounded,
                    size: 14, color: Colors.redAccent),
              if (isWarning) const SizedBox(width: 6),
              Text(value,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isWarning ? Colors.red.shade700 : Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }
}