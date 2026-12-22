import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/astro_guide_avatar.dart';
import 'horoscope_screen.dart';
import 'kundli_input_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenAccount;

  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenAccount,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _horoscope;
  Map<String, dynamic>? _panchang;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDailyData();
  }

  Future<void> _loadDailyData() async {
    setState(() => _isLoading = true);
    try {
      final [hResult, pResult] = await Future.wait([
        apiService.getHoroscope(sign: 'Taurus', period: 'daily'),
        apiService.getPanchang(
          date: DateTime.now().toIso8601String().split('T')[0],
          location: 'Bengaluru, Karnataka',
        ),
      ]);
      if (mounted) {
        setState(() {
          _horoscope = hResult['success'] == true ? hResult['data'] : null;
          _panchang = pResult['success'] == true ? pResult['data'] : null;
        });
      }
    } catch (e) {
      // ignore — use static defaults
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, d MMMM').format(DateTime.now());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: AppTheme.saffron, size: 22),
            SizedBox(width: 9),
            Text('MyAstro AI', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Your account',
            onPressed: widget.onOpenAccount,
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        children: [
          Text(today,
              style:
                  theme.textTheme.labelLarge?.copyWith(color: Colors.black54)),
          const SizedBox(height: 4),
          Text('Namaste, Aanya',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          _GuideBanner(onTap: () => widget.onNavigate(2)),
          const SizedBox(height: 26),
          _SectionHeading(
            title: 'Your astrology tools',
            trailing: TextButton(
                onPressed: () => widget.onNavigate(1), child: const Text('Explore')),
          ),
          const SizedBox(height: 8),
          _ServiceGrid(
            onKundli: () => widget.onNavigate(1),
            onMatch: () => _showFeature(context, 'Kundli matching',
                'Compare two birth charts and explore their guna milan compatibility.'),
            onHoroscope: () => _open(context, const HoroscopeScreen()),
            onPanchang: () => widget.onNavigate(3),
            onAI: () => widget.onNavigate(2),
            onConsult: () => widget.onNavigate(4),
          ),
          const SizedBox(height: 24),
          _SectionHeading(
            title: 'Today for Taurus',
            trailing: TextButton(
                onPressed: () => _open(context, const HoroscopeScreen()),
                child: const Text('Full horoscope')),
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Center(child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ))
          else
            _DailyHoroscope(
              forecast: _horoscope?['forecast'],
              onTap: () => _open(context, const HoroscopeScreen()),
            ),
          const SizedBox(height: 24),
          _SectionHeading(
            title: 'Today’s Panchang',
            trailing: TextButton(
                onPressed: () => widget.onNavigate(3), child: const Text('Calendar')),
          ),
          const SizedBox(height: 8),
          _PanchangSummary(
            tithi: _panchang?['tithi'],
            nakshatra: _panchang?['nakshatra'],
            rahuKaal: _panchang?['rahuKaal'],
            onTap: () => widget.onNavigate(3),
          ),
          const SizedBox(height: 24),
          _SectionHeading(
            title: 'Astrologers online',
            trailing: TextButton(
                onPressed: () => widget.onNavigate(4), child: const Text('View all')),
          ),
          const SizedBox(height: 8),
          _AstrologerPreview(onTap: () => widget.onNavigate(4)),
        ],
      ),
    );
  }

  void _showFeature(BuildContext context, String title, String description) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(description),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _GuideBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primaryPurple,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 164,
          child: Stack(
            children: [
              Positioned(
                right: -28,
                top: -48,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.09),
                        width: 1.5),
                  ),
                ),
              ),
              const Positioned(
                right: 18,
                bottom: 12,
                child: AstroGuideAvatar(size: 118),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 138, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.saffron.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('YOUR AI JYOTISHI',
                          style: TextStyle(
                              color: Color(0xFFFFCB7A),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7)),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                        'A little cosmic\nclarity, whenever\nyou need it.',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            height: 1.2,
                            fontWeight: FontWeight.w800)),
                    const Spacer(),
                    const Row(
                      children: [
                        Text('Ask MyAstro',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                        SizedBox(width: 5),
                        Icon(Icons.arrow_forward_rounded,
                            color: Color(0xFFFFCB7A), size: 15),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeading({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800))),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _ServiceGrid extends StatelessWidget {
  final VoidCallback onKundli;
  final VoidCallback onMatch;
  final VoidCallback onHoroscope;
  final VoidCallback onPanchang;
  final VoidCallback onAI;
  final VoidCallback onConsult;

  const _ServiceGrid({
    required this.onKundli,
    required this.onMatch,
    required this.onHoroscope,
    required this.onPanchang,
    required this.onAI,
    required this.onConsult,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _ServiceItem('Free Kundli', Icons.grid_view_rounded,
          const Color(0xFF7653A6), onKundli),
      _ServiceItem('Matchmaking', Icons.favorite_border_rounded,
          const Color(0xFFD76C63), onMatch),
      _ServiceItem('Horoscope', Icons.wb_sunny_outlined,
          const Color(0xFFE29A32), onHoroscope),
      _ServiceItem('Panchang', Icons.calendar_month_outlined,
          const Color(0xFF498D79), onPanchang),
      _ServiceItem(
          'Ask AI', Icons.auto_awesome_rounded, const Color(0xFF546EB5), onAI),
      _ServiceItem('Talk to Astro', Icons.headset_mic_outlined,
          const Color(0xFFB1667A), onConsult),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 92,
      ),
      itemBuilder: (context, index) => _ServiceTile(item: items[index]),
    );
  }
}

class _ServiceItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ServiceItem(this.title, this.icon, this.color, this.onTap);
}

class _ServiceTile extends StatelessWidget {
  final _ServiceItem item;

  const _ServiceTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: item.onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.color, size: 25),
            const SizedBox(height: 8),
            Text(item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 11.5)),
          ],
        ),
      ),
    );
  }
}

class _DailyHoroscope extends StatelessWidget {
  final String? forecast;
  final VoidCallback onTap;

  const _DailyHoroscope({this.forecast, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                        color: Color(0xFFFFF1D9), shape: BoxShape.circle),
                    child: const Center(
                        child: Text('♉',
                            style: TextStyle(
                                fontSize: 25, color: Color(0xFFAF6B20)))),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Taurus · Vrishabha',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        SizedBox(height: 3),
                        Text('Daily horoscope',
                            style:
                                TextStyle(color: Colors.black54, fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.black45),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                  forecast ?? 'A steady pace brings the clearest progress today. Give an important conversation room to unfold before making a decision.',
                  style: TextStyle(height: 1.45, color: Colors.black87)),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _LuckyPill(label: 'Love', score: '82'),
                  _LuckyPill(label: 'Career', score: '74'),
                  _LuckyPill(label: 'Wellbeing', score: '88'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LuckyPill extends StatelessWidget {
  final String label;
  final String score;

  const _LuckyPill({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
          color: const Color(0xFFF5F1F8),
          borderRadius: BorderRadius.circular(8)),
      child: Text('$label  $score%',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _PanchangSummary extends StatelessWidget {
  final String? tithi;
  final String? nakshatra;
  final String? rahuKaal;
  final VoidCallback onTap;

  const _PanchangSummary({
    this.tithi,
    this.nakshatra,
    this.rahuKaal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEDF4EE),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      color: const Color(0xFF3B725F), size: 18),
                  const SizedBox(width: 4),
                  const Expanded(
                      child: Text('Bengaluru, Karnataka',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 12))),
                  const Text('Change',
                      style: TextStyle(
                          color: Color(0xFF3B725F),
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                      child: _PanchangValue(label: 'TITHI', value: tithi ?? '-')),
                  _PanchangDivider(),
                  Expanded(
                      child: _PanchangValue(label: 'NAKSHATRA', value: nakshatra ?? '-')),
                  _PanchangDivider(),
                  Expanded(
                      child: _PanchangValue(label: 'RAHU KAAL', value: rahuKaal ?? '-')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PanchangValue extends StatelessWidget {
  final String label;
  final String value;

  const _PanchangValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF607067),
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(value,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            maxLines: 2),
      ],
    );
  }
}

class _PanchangDivider extends StatelessWidget {
  const _PanchangDivider();

  @override
  Widget build(BuildContext context) => Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 9),
      color: const Color(0xFFD5E0D7));
}

class _AstrologerPreview extends StatelessWidget {
  final VoidCallback onTap;

  const _AstrologerPreview({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _AstrologerCard(
              name: 'Acharya Dev',
              field: 'Vedic · Hindi',
              rate: '₹21/min',
              online: true,
              onTap: onTap),
          const SizedBox(width: 10),
          _AstrologerCard(
              name: 'Meera Joshi',
              field: 'Tarot · Kannada',
              rate: '₹18/min',
              online: true,
              onTap: onTap),
          const SizedBox(width: 10),
          _AstrologerCard(
              name: 'R. Narayan',
              field: 'Kundli · Tamil',
              rate: '₹25/min',
              online: false,
              onTap: onTap),
        ],
      ),
    );
  }
}

class _AstrologerCard extends StatelessWidget {
  final String name;
  final String field;
  final String rate;
  final bool online;
  final VoidCallback onTap;

  const _AstrologerCard(
      {required this.name,
      required this.field,
      required this.rate,
      required this.online,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                        radius: 25,
                        backgroundColor: const Color(0xFFF2EAF7),
                        child: Text(name.substring(0, 1),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryPurple))),
                    if (online)
                      Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                  color: const Color(0xFF43A66F),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 2)))),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(field,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black54)),
                      const SizedBox(height: 6),
                      Text(rate,
                          style: const TextStyle(
                              color: AppTheme.primaryPurple,
                              fontWeight: FontWeight.w800,
                              fontSize: 11)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    size: 18, color: Colors.black45),
              ],
            ),
          ),
        ),
      ),
    );
  }
}