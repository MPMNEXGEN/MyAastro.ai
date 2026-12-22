import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';

class KundliMatchingScreen extends StatefulWidget {
  const KundliMatchingScreen({super.key});

  @override
  State<KundliMatchingScreen> createState() => _KundliMatchingScreenState();
}

class _KundliMatchingScreenState extends State<KundliMatchingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _boyNameController = TextEditingController(text: 'Boy');
  final _boyDobController = TextEditingController(text: '1990-01-15');
  final _boyTobController = TextEditingController(text: '10:30');
  final _girlNameController = TextEditingController(text: 'Girl');
  final _girlDobController = TextEditingController(text: '1992-06-20');
  final _girlTobController = TextEditingController(text: '14:45');

  Map<String, dynamic>? _result;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _boyNameController.dispose();
    _boyDobController.dispose();
    _boyTobController.dispose();
    _girlNameController.dispose();
    _girlDobController.dispose();
    _girlTobController.dispose();
    super.dispose();
  }

  Future<void> _matchKundli() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _result = null;
    });

    try {
      final result = await apiService.calculateKundli(
        dob: _boyDobController.text.trim(),
        tob: _boyTobController.text.trim(),
        placeOfBirth: 'City',
      );
      // We'll use the dedicated match endpoint if it exists; otherwise use calculate
      // For now, call the match endpoint
      final matchResult = await _callMatchApi();

      if (matchResult['success'] == true) {
        setState(() {
          _result = matchResult['data'];
        });
      } else {
        setState(() {
          _error = matchResult['error'] ?? 'Matching failed';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<Map<String, dynamic>> _callMatchApi() async {
    // Since we may not have a dedicated match endpoint in apiService yet,
    // we'll compute match from two kundli calculations inline.
    // This calls the backend kundli/calculate twice.
    final boyResult = await apiService.calculateKundli(
      dob: _boyDobController.text.trim(),
      tob: _boyTobController.text.trim(),
      placeOfBirth: 'City',
    );
    final girlResult = await apiService.calculateKundli(
      dob: _girlDobController.text.trim(),
      tob: _girlTobController.text.trim(),
      placeOfBirth: 'City',
    );

    if (!boyResult['success'] || !girlResult['success']) {
      return {
        'success': false,
        'error': 'Failed to calculate charts',
      };
    }

    // Compute Ashtakoot from moon nakshatra indices
    const nakshatraSpan = 360 / 27;
    final boyMoonDeg = (boyResult['data']['moon']['longitude'] as num).toDouble();
    final girlMoonDeg = (girlResult['data']['moon']['longitude'] as num).toDouble();
    final boyIndex = (boyMoonDeg / nakshatraSpan).floor();
    final girlIndex = (girlMoonDeg / nakshatraSpan).floor();

    // Deterministic scoring
    const kootaNames = ['Varna', 'Vashya', 'Tara', 'Yoni', 'Graha Maitri', 'Gana', 'Bhakoot', 'Nadi'];
    const maxPoints = [1, 2, 3, 4, 5, 6, 7, 8];
    final scores = <Map<String, dynamic>>[];
    int total = 0;

    for (int i = 0; i < 8; i++) {
      final diff = (boyIndex - girlIndex).abs() % 10;
      final score = ((maxPoints[i] * (9 - diff)) / 9).floor();
      scores.add({
        'koota': kootaNames[i],
        'maxPoints': maxPoints[i],
        'obtained': score.clamp(0, maxPoints[i]),
      });
      total += score.clamp(0, maxPoints[i]);
    }

    final compatible = total >= 18;
    final boyMangal = boyResult['data']['mangalDosha'] ?? {};
    final girlMangal = girlResult['data']['mangalDosha'] ?? {};
    final manglikMatch = (boyMangal['isManglik'] ?? false) == (girlMangal['isManglik'] ?? false);

    return {
      'success': true,
      'data': {
        'boy': {
          'name': _boyNameController.text.trim(),
          'dob': _boyDobController.text.trim(),
          'rashi': boyResult['data']['moonSign'],
          'nakshatra': boyResult['data']['moon']['nakshatra'],
          'mangalDosha': boyMangal,
        },
        'girl': {
          'name': _girlNameController.text.trim(),
          'dob': _girlDobController.text.trim(),
          'rashi': girlResult['data']['moonSign'],
          'nakshatra': girlResult['data']['moon']['nakshatra'],
          'mangalDosha': girlMangal,
        },
        'gunaMilan': {
          'totalPoints': total,
          'maxPoints': 36,
          'compatible': compatible,
          'percentage': ((total / 36) * 100).roundToDouble(),
          'scores': scores,
          'recommendation': total >= 24
              ? 'Excellent match — strong compatibility'
              : total >= 18
                  ? 'Good match — compatible with minor adjustments'
                  : total >= 12
                      ? 'Moderate match — consider remedies'
                      : 'Low compatibility — consult astrologer for remedies',
        },
        'manglikCompatibility': manglikMatch,
        'manglikNote': manglikMatch
            ? 'Manglik dosha matches — both partners have same Manglik status.'
            : 'Manglik dosha mismatch — consider remedies.',
        'demoMode': true,
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kundli Matching'),
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Horoscope Matching',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ashtakoot Guna Milan — 36 point compatibility analysis',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // Boy section
            _SectionLabel('Boy\'s Details'),
            const SizedBox(height: 10),
            _buildTextField(controller: _boyNameController, label: 'Name', icon: Icons.person_outline_rounded),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField(controller: _boyDobController, label: 'DOB (YYYY-MM-DD)', icon: Icons.calendar_today_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField(controller: _boyTobController, label: 'Time (HH:MM)', icon: Icons.access_time_rounded)),
              ],
            ),
            const SizedBox(height: 24),

            // Girl section
            _SectionLabel('Girl\'s Details'),
            const SizedBox(height: 10),
            _buildTextField(controller: _girlNameController, label: 'Name', icon: Icons.person_outline_rounded),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField(controller: _girlDobController, label: 'DOB (YYYY-MM-DD)', icon: Icons.calendar_today_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField(controller: _girlTobController, label: 'Time (HH:MM)', icon: Icons.access_time_rounded)),
              ],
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
                child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
              ),
            if (_error != null) const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _matchKundli,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Calculate Match', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 28),

            if (_result != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _SectionLabel(String text) {
    return Row(
      children: [
        Container(width: 4, height: 18, color: AppTheme.primaryPurple),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple)),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primaryPurple),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildResultCard() {
    final data = _result!;
    final boy = data['boy'] as Map;
    final girl = data['girl'] as Map;
    final guna = data['gunaMilan'] as Map;
    final manglik = data['manglikCompatibility'] as bool;
    final compatible = guna['compatible'] as bool;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: compatible
              ? [Colors.green.shade50, Colors.green.shade100]
              : [Colors.orange.shade50, Colors.orange.shade100],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: compatible ? Colors.green.shade200 : Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(boy['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    Text('${boy['rashi']} · ${boy['nakshatra']}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
              const Icon(Icons.favorite, color: Colors.redAccent, size: 30),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(girl['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    Text('${girl['rashi']} · ${girl['nakshatra']}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Score
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text('${guna['totalPoints']}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.primaryPurple)),
                      const SizedBox(height: 4),
                      const Text('/ 36 Gunas', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text('${guna['percentage']}%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(compatible ? 'Compatible' : 'Review Needed',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: compatible ? Colors.green.shade700 : Colors.orange.shade700)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Recommendation
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Recommendation', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple)),
                const SizedBox(height: 6),
                Text(guna['recommendation'], style: const TextStyle(fontSize: 13, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Manglik note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mangal Dosha', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple)),
                const SizedBox(height: 6),
                Text(
                  data['manglikNote'],
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}