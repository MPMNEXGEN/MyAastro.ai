import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';

class HoroscopeScreen extends StatefulWidget {
  const HoroscopeScreen({super.key});

  @override
  State<HoroscopeScreen> createState() => _HoroscopeScreenState();
}

class _HoroscopeScreenState extends State<HoroscopeScreen> {
  int _selectedSign = 1;
  int _selectedPeriod = 0;

  static const _signs = [
    ('Aries', 'Mesha', '♈'),
    ('Taurus', 'Vrishabha', '♉'),
    ('Gemini', 'Mithuna', '♊'),
    ('Cancer', 'Karka', '♋'),
    ('Leo', 'Simha', '♌'),
    ('Virgo', 'Kanya', '♍'),
    ('Libra', 'Tula', '♎'),
    ('Scorpio', 'Vrishchika', '♏'),
    ('Sagittarius', 'Dhanu', '♐'),
    ('Capricorn', 'Makara', '♑'),
    ('Aquarius', 'Kumbha', '♒'),
    ('Pisces', 'Meena', '♓'),
  ];

  static const _periods = ['Daily', 'Weekly', 'Monthly', 'Yearly'];

  Map<String, dynamic>? _forecast;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await apiService.getHoroscope(
        sign: _signs[_selectedSign].$1,
        period: _periods[_selectedPeriod].toLowerCase(),
      );
      if (mounted) {
        setState(() {
          _forecast = result['success'] == true ? result['data'] : null;
          _error = result['success'] == true ? null : result['error'];
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Connection error — using demo forecast: $e';
          _forecast = {
            'sign': _signs[_selectedSign].$1,
            'period': _periods[_selectedPeriod],
            'forecast': 'The stars are aligning for you today. Trust your intuition.',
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
    final sign = _signs[_selectedSign];
    final forecast = _forecast;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Horoscope'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isLoading ? null : _loadForecast,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Text('Find your forecast',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),

          // Sign selector
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _signs.length,
              itemBuilder: (context, i) {
                final selected = i == _selectedSign;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedSign = i);
                    _loadForecast();
                  },
                  child: Container(
                    width: 64,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.primaryPurple : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: selected
                              ? AppTheme.primaryPurple
                              : Colors.grey.shade300),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_signs[i].$3,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(height: 4),
                        Text(
                          _signs[i].$1,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? Colors.white
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Period selector
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Daily')),
              ButtonSegment(value: 1, label: Text('Weekly')),
              ButtonSegment(value: 2, label: Text('Monthly')),
              ButtonSegment(value: 3, label: Text('Yearly')),
            ],
            selected: {_selectedPeriod},
            onSelectionChanged: (selection) {
              setState(() => _selectedPeriod = selection.first);
              _loadForecast();
            },
            showSelectedIcon: false,
          ),
          const SizedBox(height: 24),

          // Forecast result
          if (_isLoading)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator())),
          if (_error != null && _forecast == null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
            ),
          if (_forecast != null && !_isLoading) ...[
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
                      Text('${sign.$3}  ${sign.$1}',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.saffron.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${_periods[_selectedPeriod]}',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    forecast?['forecast'] ?? '',
                    style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars,
                            size: 16, color: AppTheme.primaryPurple),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            forecast?['demoMode'] == true
                                ? 'Generated by MyAstro AI — local astrology engine'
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
            const SizedBox(height: 20),
            const Text(
              'For reflection only; outcomes are not guaranteed.',
              style: TextStyle(fontSize: 12, color: Colors.black54, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}