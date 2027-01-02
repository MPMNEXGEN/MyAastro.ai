import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../widgets/kundli_chart_wheel.dart';
import 'ai_chat_screen.dart';
import 'kundli_matching_screen.dart';

/// MyAstro AI Kundli Result — AstroSage-competitive birth chart view.
/// Features an interactive 12-house D1 wheel, planet glyphs, dasha & mangal dosha.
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
    final allPlanets = List<Map<String, dynamic>>.from(chartData['allPlanets'] ?? []);

    return Scaffold(
      backgroundColor: AppTheme.parchment,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Your Kundli', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.inkSoft),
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
            tooltip: 'Ask AI Astrologer',
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppTheme.inkSoft),
            onPressed: () {},
            tooltip: 'Share chart',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 70, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card (glass parchment)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.parchmentDeep, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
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
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppTheme.ink),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${birthInfo['dob']} · ${birthInfo['tob']}',
                              style: const TextStyle(fontSize: 13, color: AppTheme.mist),
                            ),
                            Text(
                              birthInfo['placeOfBirth'] ?? '',
                              style: const TextStyle(fontSize: 13, color: AppTheme.mist),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _StatChip(label: 'Lagna', value: '${asc['rashi'] ?? '-'} ${asc['symbol'] ?? ''}')),
                      const SizedBox(width: 8),
                      Expanded(child: _StatChip(label: 'Moon', value: '${moon['rashi'] ?? '-'} ${moon['symbol'] ?? ''}')),
                      Expanded(child: _StatChip(label: 'Sun', value: '${sun['rashi'] ?? '-'} ${sun['symbol'] ?? ''}')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Interactive chart wheel
            _SectionTitle(title: 'Birth Chart (D1 Rashi)'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.parchmentDeep, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: KundliChartWheel(
                planets: allPlanets,
                currentDasha: dasha['currentDasha'] ?? '-',
                onPlanetTap: (p) {
                  _showPlanetBottomSheet(context, p);
                },
              ),
            ),
            const SizedBox(height: 24),

            // Planetary positions table
            _SectionTitle(title: 'Planetary Positions'),
            const SizedBox(height: 10),
            ..._buildPlanetRows(allPlanets),
            const SizedBox(height: 24),

            // Vimshottari Dasha
            _SectionTitle(title: 'Vimshottari Dasha'),
            const SizedBox(height: 10),
            _buildDashaCard(dasha),
            const SizedBox(height: 24),

            // Mangal Dosha
            _SectionTitle(title: 'Mangal Dosha'),
            const SizedBox(height: 10),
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
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.saffron,
                      foregroundColor: AppTheme.purpleDeep,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Calculation details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.saffronSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Calculation Details',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppTheme.primaryPurple)),
                  const SizedBox(height: 8),
                  Text('Ayanamsa: $ayanamsa (${birthInfo['ayanamsa']})',
                      style: const TextStyle(fontSize: 12, color: AppTheme.mist)),
                  Text('Chart Style: ${birthInfo['chartStyle']}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.mist)),
                  Text('Generated: ${DateTime.now().toString().substring(0, 16)}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.mist)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _StatChip({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.primaryPurple.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.saffron, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppTheme.ink)),
        ],
      ),
    );
  }

  List<Widget> _buildPlanetRows(List<Map<String, dynamic>> planets) {
    return planets.take(9).map((planet) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.parchmentDeep),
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
                      _glyph(planet['name']),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(planet['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppTheme.ink)),
                    Text('${planet['lord'] ?? ''} · ${planet['nakshatra'] ?? ''}',
                        style: const TextStyle(fontSize: 11, color: AppTheme.mist)),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${planet['rashi'] ?? '-'}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.ink)),
                Text('${planet['degreesInRashi']?.toStringAsFixed(2) ?? '0'}°',
                    style: const TextStyle(fontSize: 11, color: AppTheme.mist)),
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
        border: Border.all(color: AppTheme.parchmentDeep),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Current Mahadasha', style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryPurple)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.saffron.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(current, style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black87)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Vimshottari dasha based on Moon nakshatra at birth.',
              style: TextStyle(fontSize: 12, color: AppTheme.mist)),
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
        color: isManglik ? Colors.red.shade50 : AppTheme.emerald.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isManglik ? Colors.red.shade200 : AppTheme.emerald.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(isManglik ? Icons.warning_rounded : Icons.check_circle_rounded,
              color: isManglik ? Colors.red.shade700 : AppTheme.emerald),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isManglik ? 'Manglik Dosha Detected' : 'No Mangal Dosha',
                  style: TextStyle(fontWeight: FontWeight.w900, color: isManglik ? Colors.red.shade800 : AppTheme.emerald),
                ),
                const SizedBox(height: 4),
                Text(
                  mangal['details'] ?? 'Mars position analyzed',
                  style: const TextStyle(fontSize: 12, color: AppTheme.mist),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPlanetBottomSheet(BuildContext context, Map<String, dynamic> p) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(_glyph(p['name']),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primaryPurple)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p['name'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppTheme.ink)),
                      Text('${p['rashi'] ?? '-'} · ${p['nakshatra'] ?? ''}',
                          style: const TextStyle(fontSize: 13, color: AppTheme.mist)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Significance: ${p['significance'] ?? 'Planetary influence analyzed.'}',
                style: const TextStyle(fontSize: 13, color: AppTheme.mist, height: 1.4)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _glyph(String? name) {
    const map = {
      'Sun': '☉', 'Moon': '☽', 'Mars': '♂', 'Mercury': '☿',
      'Jupiter': '♃', 'Venus': '♀', 'Saturn': '♄', 'Rahu': '☊', 'Ketu': '☋',
    };
    return map[name] ?? '?';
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
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primaryPurple)),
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
            child: Text(planet, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppTheme.ink)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 6,
              backgroundColor: AppTheme.parchmentDeep,
              color: AppTheme.saffron,
            ),
          ),
          const SizedBox(width: 10),
          Text('$years yrs', style: const TextStyle(fontSize: 11, color: AppTheme.mist)),
        ],
      ),
    );
  }
}
