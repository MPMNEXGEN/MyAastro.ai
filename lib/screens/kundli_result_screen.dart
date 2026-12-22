import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/user_profile.dart';
import 'ai_chat_screen.dart';
import 'kundli_matching_screen.dart';

class KundliResultScreen extends StatelessWidget {
  final Map<String, dynamic> chartData;
  final Map<String, String> birthInfo;

  const KundliResultScreen({
    super.key,
    required this.chartData,
    required this.birthInfo,
  });

  @override
  Widget build(BuildContext context) {
    final asc = chartData['ascendant'] ?? {};
    final moon = chartData['moon'] ?? {};
    final sun = chartData['sun'] ?? {};
    final dasha = chartData['dasha'] ?? {};
    final mangal = chartData['mangalDosha'] ?? {};
    final ayanamsa = chartData['ayanamsa'] ?? 0;
    final allPlanets = chartData['allPlanets'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Kundli'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AIChatScreen(
                    astrologerId: 'g01', // default Vedic guide
                    birthChart: chartData,
                  ),
                ),
              );
            },
            tooltip: 'Ask AI Astrologer',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Header card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryPurple, const Color(0xFF4B2C73)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: AppTheme.saffron, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            birthInfo['name'] ?? 'User',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${birthInfo['dob']} · ${birthInfo['tob']}',
                            style: const TextStyle(fontSize: 13, color: Colors.white70),
                          ),
                          Text(
                            birthInfo['placeOfBirth'] ?? '',
                            style: const TextStyle(fontSize: 13, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatChip(label: 'Lagna', value: '${asc['rashi'] ?? '-'} ${asc['symbol'] ?? ''}'),
                    const SizedBox(width: 8),
                    _StatChip(label: 'Moon', value: '${moon['rashi'] ?? '-'} ${moon['symbol'] ?? ''}'),
                    const SizedBox(width: 8),
                    _StatChip(label: 'Sun', value: '${sun['rashi'] ?? '-'} ${sun['symbol'] ?? ''}'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Chart wheel (visual)
          _buildChartWheel(asc, sun, moon, allPlanets),
          const SizedBox(height: 24),

          // Planetary positions
          _SectionTitle(title: 'Planetary Positions'),
          const SizedBox(height: 12),
          ..._buildPlanetRows(allPlanets),
          const SizedBox(height: 24),

          // Dasha
          _SectionTitle(title: 'Vimshottari Dasha'),
          const SizedBox(height: 12),
          _buildDashaCard(dasha),
          const SizedBox(height: 24),

          // Mangal Dosha
          _SectionTitle(title: 'Mangal Dosha'),
          const SizedBox(height: 12),
          _buildMangalCard(mangal),
          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const KundliMatchingScreen()),
                    );
                  },
                  icon: const Icon(Icons.favorite_border_rounded),
                  label: const Text('Matchmaking'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryPurple,
                    side: BorderSide(color: AppTheme.primaryPurple),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AIChatScreen(
                          astrologerId: 'g01',
                          birthChart: chartData,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Ask AI'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Tech details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Calculation Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple)),
                const SizedBox(height: 8),
                Text('Ayanamsa: $ayanamsa (${birthInfo['ayanamsa']})', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                Text('Chart Style: ${birthInfo['chartStyle']}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                Text('Generated: ${DateTime.now().toString().substring(0, 16)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _StatChip({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.saffron, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildChartWheel(Map asc, Map sun, Map moon, List allPlanets) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          const _SectionTitle(title: 'Birth Chart (D1 Rashi)'),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer circle
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryPurple, width: 3),
                  ),
                ),
                // Inner circle
                Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.3), width: 1),
                  ),
                ),
                // 12 house labels
                ...List.generate(12, (i) {
                  final angle = (i * 30) * 3.14159 / 180 - 1.5708; // start from top
                  final x = 0.5 + 0.38 * math.cos(angle);
                  final y = 0.5 + 0.38 * math.sin(angle);
                  final rashi = RASHI_NAMES[i];
                  return Positioned(
                    left: x * 100 - 14,
                    top: y * 100 - 14,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.primaryPurple.withValues(alpha: 0.3)),
                      ),
                      child: Center(
                        child: Text(
                          rashi['symbol'] ?? '',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  );
                }),
                // Center info
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'KUNDLI',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPlanetRows(List planets) {
    return planets.take(9).map((planet) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      planet['symbol'] ?? '',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(planet['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    Text('${planet['lord'] ?? ''} · ${planet['nakshatra'] ?? ''}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${planet['rashi'] ?? '-'}', style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('${planet['degreesInRashi']?.toStringAsFixed(2) ?? '0'}°', style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildDashaCard(Map dasha) {
    final current = dasha['currentDasha'] ?? '-';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Current Mahadasha', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primaryPurple)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.saffron.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(current, style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black87)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Vimshottari dasha based on Moon nakshatra at birth.', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 12),
          ...((dasha['dashas'] as List<dynamic>).take(5).map((d) => _DashaRow(
            planet: d['planet'] ?? '',
            years: d['years'] ?? 0,
            percentage: d['percentage'] ?? 0,
          ))),
        ],
      ),
    );
  }

  Widget _buildMangalCard(Map mangal) {
    final isManglik = mangal['isManglik'] ?? false;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isManglik ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isManglik ? Colors.red.shade200 : Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(isManglik ? Icons.warning_rounded : Icons.check_circle_rounded,
              color: isManglik ? Colors.red.shade700 : Colors.green.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isManglik ? 'Manglik Dosha Detected' : 'No Mangal Dosha',
                  style: TextStyle(fontWeight: FontWeight.w800, color: isManglik ? Colors.red.shade800 : Colors.green.shade800),
                ),
                const SizedBox(height: 4),
                Text(
                  mangal['details'] ?? 'Mars position analyzed',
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

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          color: AppTheme.primaryPurple,
        ),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primaryPurple)),
      ],
    );
  }
}

class _DashaRow extends StatelessWidget {
  final String planet;
  final int years;
  final double percentage;

  const _DashaRow({required this.planet, required this.years, required this.percentage});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(planet, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 6,
              backgroundColor: Colors.grey.shade200,
              color: AppTheme.primaryPurple,
            ),
          ),
          const SizedBox(width: 10),
          Text('$years yrs', style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ],
      ),
    );
  }
}

// Rashi names for 12 houses
const List<Map<String, String>> RASHI_NAMES = [
  {'name': 'Mesha', 'symbol': '♈'},
  {'name': 'Vrishabh', 'symbol': '♉'},
  {'name': 'Mithun', 'symbol': '♊'},
  {'name': 'Karka', 'symbol': '♋'},
  {'name': 'Simha', 'symbol': '♌'},
  {'name': 'Kanya', 'symbol': '♍'},
  {'name': 'Tula', 'symbol': '♎'},
  {'name': 'Vrishchik', 'symbol': '♏'},
  {'name': 'Dhanu', 'symbol': '♐'},
  {'name': 'Makar', 'symbol': '♑'},
  {'name': 'Kumbh', 'symbol': '♒'},
  {'name': 'Meena', 'symbol': '♓'},
];