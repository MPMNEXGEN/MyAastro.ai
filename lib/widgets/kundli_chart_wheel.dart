import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Interactive Vedic birth chart (D1 Rashi) wheel — 12 houses with planet glyphs.
/// Competes with AstroSage's chart visualization: sharp, sacred, tap-to-explore.
class KundliChartWheel extends StatefulWidget {
  final List<Map<String, dynamic>> planets;
  final String currentDasha;
  final void Function(Map<String, dynamic> planet) onPlanetTap;

  const KundliChartWheel({
    super.key,
    required this.planets,
    required this.currentDasha,
    required this.onPlanetTap,
  });

  @override
  State<KundliChartWheel> createState() => _KundliChartWheelState();
}

class _KundliChartWheelState extends State<KundliChartWheel>
    with SingleTickerProviderStateMixin {
  int? _selectedHouse;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const List<Map<String, dynamic>> _rashis = [
    {'name': 'Mesha', 'symbol': '♈', 'color': Color(0xFFFF6B35)},
    {'name': 'Vrishabh', 'symbol': '♉', 'color': Color(0xFF8E44AD)},
    {'name': 'Mithun', 'symbol': '♊', 'color': Color(0xFF1ABC9C)},
    {'name': 'Karka', 'symbol': '♋', 'color': Color(0xFFE74C3C)},
    {'name': 'Simha', 'symbol': '♌', 'color': Color(0xFFF39C12)},
    {'name': 'Kanya', 'symbol': '♍', 'color': Color(0xFF27AE60)},
    {'name': 'Tula', 'symbol': '♎', 'color': Color(0xFF9B59B6)},
    {'name': 'Vrishchik', 'symbol': '♏', 'color': Color(0xFFE67E22)},
    {'name': 'Dhanu', 'symbol': '♐', 'color': Color(0xFF1ABC9C)},
    {'name': 'Makar', 'symbol': '♑', 'color': Color(0xFF34495E)},
    {'name': 'Kumbh', 'symbol': '♒', 'color': Color(0xFF95A5A6)},
    {'name': 'Meena', 'symbol': '♓', 'color': Color(0xFF3498DB)},
  ];

  static const Map<String, String> _planetGlyphs = {
    'Sun': '☉',
    'Moon': '☽',
    'Mars': '♂',
    'Mercury': '☿',
    'Jupiter': '♃',
    'Venus': '♀',
    'Saturn': '♄',
    'Rahu': '☊',
    'Ketu': '☋',
  };

  int _houseForRashi(String? rashiName) {
    if (rashiName == null) return 0;
    return _rashis.indexWhere((r) => r['name'] == rashiName);
  }

  @override
  Widget build(BuildContext context) {
    final List<List<Map<String, dynamic>>> houses = List.generate(12, (_) => <Map<String, dynamic>>[]);
    for (final p in widget.planets) {
      final idx = _houseForRashi(p['rashi']);
      if (idx >= 0 && idx < 12) {
        houses[idx].add(p);
      }
    }

    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            gradient: AppTheme.saffronGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.saffronGlow,
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('MAHA',
                    style: TextStyle(fontSize: 7, fontWeight: FontWeight.w900, color: Colors.white)),
                Text(
                  widget.currentDasha.isNotEmpty
                      ? widget.currentDasha.substring(0, 1).toUpperCase()
                      : '-',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 280,
          height: 280,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primaryPurple, width: 5),
                ),
              ),
              Container(
                width: 228,
                height: 228,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.saffron.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
              ),
              // House sectors
              ...List.generate(12, (i) {
                final isSelected = _selectedHouse == i;
                final startAngle = -math.pi / 2 + (i * math.pi / 6);
                return Transform.rotate(
                  angle: startAngle,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 210,
                      height: 15,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? AppTheme.saffronGradient
                            : LinearGradient(
                                colors: [
                                  AppTheme.primaryPurple.withValues(alpha: 0.08),
                                  AppTheme.primaryPurple.withValues(alpha: 0.04),
                                ],
                              ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                        border: Border.all(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // House symbols around the rim
              ...List.generate(12, (i) {
                final rashi = _rashis[i];
                final isSelected = _selectedHouse == i;
                final angle = -math.pi / 2 + (i * math.pi / 6) + math.pi / 12;
                final x = 120 * math.cos(angle);
                final y = 120 * math.sin(angle);
                return Positioned(
                  left: 140 + x - 16,
                  top: 140 + y - 16,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedHouse = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.saffron
                            : (rashi['color'] as Color).withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? Colors.white
                              : (rashi['color'] as Color).withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          rashi['symbol'] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.white : (rashi['color'] as Color),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // Planet glyphs inside houses
              ..._buildPlanetPositioned(houses),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_selectedHouse != null)
          _HouseDetailPanel(
            house: _selectedHouse! + 1,
            rashi: _rashis[_selectedHouse!],
            planets: houses[_selectedHouse!],
          ),
      ],
    );
  }

  List<Widget> _buildPlanetPositioned(List<List<Map<String, dynamic>>> houses) {
    final List<Widget> widgets = [];
    for (var i = 0; i < 12; i++) {
      final housePlanets = houses[i];
      if (housePlanets.isEmpty) continue;
      final angle = -math.pi / 2 + (i * math.pi / 6) + math.pi / 12;
      for (var pi = 0; pi < housePlanets.length; pi++) {
        final p = housePlanets[pi];
        final glyph = _planetGlyphs[p['name']] ?? '?';
        final pa = angle + (pi - (housePlanets.length - 1) / 2) * 0.16;
        final r = 62 + pi * 14;
        final px = r * math.cos(pa);
        final py = r * math.sin(pa);
        widgets.add(
          Positioned(
            left: 140 + px - 10,
            top: 140 + py - 10,
            child: GestureDetector(
              onTap: () => widget.onPlanetTap(p),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: (p['color'] as Color?) ?? AppTheme.primaryPurple,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    glyph,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryPurple,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }
}

/// Detail panel for the selected house / rashi
class _HouseDetailPanel extends StatelessWidget {
  final int house;
  final Map<String, dynamic> rashi;
  final List<Map<String, dynamic>> planets;

  const _HouseDetailPanel({
    required this.house,
    required this.rashi,
    required this.planets,
  });

  @override
  Widget build(BuildContext context) {
    final rashiColor = (rashi['color'] as Color?) ?? AppTheme.primaryPurple;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.saffronGlow.withValues(alpha: 0.4),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: rashiColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    rashi['symbol'] as String,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('House $house — ${rashi['name']}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppTheme.ink)),
                    Text('${rashi['name']} Rashi',
                        style: const TextStyle(fontSize: 12, color: AppTheme.mist, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (planets.isNotEmpty) ...[
            const Text('Planets in this house',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.mist)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: planets.map((p) {
                final glyph = {
                  'Sun': '☉', 'Moon': '☽', 'Mars': '♂', 'Mercury': '☿',
                  'Jupiter': '♃', 'Venus': '♀', 'Saturn': '♄', 'Rahu': '☊', 'Ketu': '☋',
                }[p['name']] ?? '?';
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.saffronSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(glyph, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                      const SizedBox(width: 6),
                      Text(p['name'] as String,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ] else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('No planets in this house.',
                  style: TextStyle(fontSize: 12, color: AppTheme.mist, fontStyle: FontStyle.italic)),
            ),
        ],
      ),
    );
  }
}
