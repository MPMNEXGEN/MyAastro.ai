import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';
import 'horoscope_screen.dart';
import 'kundli_input_screen.dart';

/// MyAstro AI Home — AstroSage-competitive dashboard.
/// Glassmorphism cards, sacred saffron accents, live panchang & horoscope.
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

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Map<String, dynamic>? _horoscope;
  Map<String, dynamic>? _panchang;
  bool _isLoading = false;
  late AnimationController _fadeController;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _loadDailyData();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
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
      // ignore — static defaults shown
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final today = _formatDate(DateTime.now());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.parchment,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        titleSpacing: 20,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: AppTheme.saffron, size: 22),
            SizedBox(width: 10),
            Text('MyAstro AI', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Your account',
            onPressed: widget.onOpenAccount,
            icon: const Icon(Icons.account_circle_outlined, color: AppTheme.inkSoft),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fade,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 70, 20, 28),
          children: [
            // Greeting
            Text(today, style: theme.textTheme.labelLarge?.copyWith(color: AppTheme.mist)),
            const SizedBox(height: 6),
            Text('Namaste, Aanya',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryPurple,
                )),
            const SizedBox(height: 22),

            // AI Guide banner (glass)
            _GuideBanner(onTap: () => widget.onNavigate(2)),
            const SizedBox(height: 24),

            // Service grid
            _SectionHeading(
              title: 'Your astrology tools',
              trailing: TextButton(
                onPressed: () => widget.onNavigate(1),
                child: const Text('Explore all', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.saffron)),
              ),
            ),
            const SizedBox(height: 10),
            _ServiceGrid(
              onKundli: () => widget.onNavigate(1),
              onMatch: () => _showFeature(context, 'Kundli Matching',
                  'Compare two birth charts and explore their Guna Milan compatibility.'),
              onHoroscope: () => _open(context, const HoroscopeScreen()),
              onPanchang: () => widget.onNavigate(3),
              onAI: () => widget.onNavigate(2),
              onConsult: () => widget.onNavigate(4),
            ),
            const SizedBox(height: 26),

            // Today's horoscope card
            _SectionHeading(
              title: "Today's Horoscope",
              trailing: TextButton(
                onPressed: () => _open(context, const HoroscopeScreen()),
                child: const Text('Full reading', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.saffron)),
              ),
            ),
            const SizedBox(height: 10),
            if (_isLoading)
              const Center(child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppTheme.saffron),
              ))
            else
              _DailyHoroscopeCard(
                forecast: _horoscope?['forecast'],
                sign: 'Taurus · Vrishabha',
                symbol: '♉',
                onTap: () => _open(context, const HoroscopeScreen()),
              ),
            const SizedBox(height: 26),

            // Panchang card
            _SectionHeading(
              title: "Today's Panchang",
              trailing: TextButton(
                onPressed: () => widget.onNavigate(3),
                child: const Text('Calendar', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.saffron)),
              ),
            ),
            const SizedBox(height: 10),
            _PanchangCard(
              tithi: _panchang?['tithi'],
              nakshatra: _panchang?['nakshatra'],
              rahuKaal: _panchang?['rahuKaal'],
              onTap: () => widget.onNavigate(3),
            ),
            const SizedBox(height: 26),

            // Online astrologers
            _SectionHeading(
              title: 'Astrologers Online',
              trailing: TextButton(
                onPressed: () => widget.onNavigate(4),
                child: const Text('View all', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.saffron)),
              ),
            ),
            const SizedBox(height: 10),
            _AstrologerPreview(onTap: () => widget.onNavigate(4)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'myastro-shell-ai',
        onPressed: () => widget.onNavigate(2),
        child: const Icon(Icons.auto_awesome_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: widget.onNavigate,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'Kundli'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: 'AI'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'Panchang'),
          NavigationDestination(
              icon: Icon(Icons.headset_mic_outlined), selectedIcon: Icon(Icons.headset_mic_rounded), label: 'Talk'),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${weekdays[d.weekday % 7]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  void _showFeature(BuildContext context, String title, String description) {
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
            Text(title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryPurple,
                )),
            const SizedBox(height: 10),
            Text(description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.mist)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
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
    return Container(
      height: 150,
      decoration: BoxDecoration(
        gradient: AppTheme.spiritGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -50,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 8,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.5),
                ),
                child: const Center(child: Text('🕉️', style: TextStyle(fontSize: 48))),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 130, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.saffron.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('YOUR AI JYOTISHI',
                        style: TextStyle(
                          color: Color(0xFFFFCB7A),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        )),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'A little cosmic\nclarity, whenever\nyou need it.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      height: 1.25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Ask MyAstro',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13)),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded,
                              color: Color(0xFFFFCB7A), size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryPurple,
              )),
        ),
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
          AppTheme.primaryPurple, AppTheme.saffronSoft, onKundli),
      _ServiceItem('Matchmaking', Icons.favorite_border_rounded,
          const Color(0xFFD76C63), AppTheme.saffronSoft, onMatch),
      _ServiceItem('Horoscope', Icons.wb_sunny_outlined,
          const Color(0xFFE29A32), AppTheme.saffronSoft, onHoroscope),
      _ServiceItem('Panchang', Icons.calendar_month_outlined,
          const Color(0xFF498D79), AppTheme.saffronSoft, onPanchang),
      _ServiceItem('Ask AI', Icons.auto_awesome_rounded,
          const Color(0xFF546EB5), AppTheme.saffronSoft, onAI),
      _ServiceItem('Talk to Astro', Icons.headset_mic_outlined,
          const Color(0xFFB1667A), AppTheme.saffronSoft, onConsult),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) => _ServiceTile(item: items[index]),
    );
  }
}

class _ServiceItem {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _ServiceItem(this.title, this.icon, this.iconColor, this.bgColor, this.onTap);
}

class _ServiceTile extends StatelessWidget {
  final _ServiceItem item;

  const _ServiceTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.parchmentDeep, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: item.iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(item.icon, color: item.iconColor, size: 22),
              ),
            ),
            const SizedBox(height: 10),
            Text(item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: AppTheme.ink,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _DailyHoroscopeCard extends StatelessWidget {
  final String? forecast;
  final String sign;
  final String symbol;
  final VoidCallback onTap;

  const _DailyHoroscopeCard({
    this.forecast,
    required this.sign,
    required this.symbol,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.deepSpiritGradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryPurple.withValues(alpha: 0.35),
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
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F1F8),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(symbol,
                        style: const TextStyle(
                            fontSize: 24, color: Color(0xFFAF6B20))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sign,
                          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('Daily horoscope',
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white70),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              forecast ?? 'A steady pace brings the clearest progress today. Give an important conversation room to unfold before making a decision.',
              style: const TextStyle(height: 1.5, color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            const Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _LuckyPill(label: 'Love', score: '82'),
                _LuckyPill(label: 'Career', score: '74'),
                _LuckyPill(label: 'Wellbeing', score: '88'),
              ],
            ),
          ],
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Text('$label  $score%',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
    );
  }
}

class _PanchangCard extends StatelessWidget {
  final String? tithi;
  final String? nakshatra;
  final String? rahuKaal;
  final VoidCallback onTap;

  const _PanchangCard({
    this.tithi,
    this.nakshatra,
    this.rahuKaal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.parchmentDeep, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.location_on_outlined, color: const Color(0xFF3B725F), size: 18),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text('Bengaluru, Karnataka',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
                const Text('Change',
                    style: TextStyle(color: const Color(0xFF3B725F), fontWeight: FontWeight.w800, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _PanchangValue(label: 'TITHI', value: tithi ?? '-')),
                _PanchangDivider(),
                Expanded(child: _PanchangValue(label: 'NAKSHATRA', value: nakshatra ?? '-')),
                _PanchangDivider(),
                Expanded(child: _PanchangValue(label: 'RAHU KAAL', value: rahuKaal ?? '-')),
              ],
            ),
          ],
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
                color: AppTheme.mist,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppTheme.ink),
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
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: const Color(0xFFD5E0D7),
      );
}

class _AstrologerPreview extends StatelessWidget {
  final VoidCallback onTap;

  const _AstrologerPreview({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _AstrologerCard(
              name: 'Acharya Dev', field: 'Vedic · Hindi', rate: '₹21/min',
              online: true, onTap: onTap),
          const SizedBox(width: 12),
          _AstrologerCard(
              name: 'Meera Joshi', field: 'Tarot · Kannada', rate: '₹18/min',
              online: true, onTap: onTap),
          const SizedBox(width: 12),
          _AstrologerCard(
              name: 'R. Narayan', field: 'Kundli · Tamil', rate: '₹25/min',
              online: false, onTap: onTap),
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

  const _AstrologerCard({
    required this.name,
    required this.field,
    required this.rate,
    required this.online,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.parchmentDeep, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppTheme.saffronSoft,
                      child: Text(name.substring(0, 1),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primaryPurple)),
                    ),
                    if (online)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                              color: AppTheme.emerald,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2)),
                        ),
                      ),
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
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppTheme.ink)),
                      const SizedBox(height: 3),
                      Text(field,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: AppTheme.mist)),
                      const SizedBox(height: 6),
                      Text(rate,
                          style: const TextStyle(
                              color: AppTheme.primaryPurple,
                              fontWeight: FontWeight.w900,
                              fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 16, color: AppTheme.mist),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
