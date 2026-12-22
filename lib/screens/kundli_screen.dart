import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class KundliScreen extends StatefulWidget {
  const KundliScreen({super.key});

  @override
  State<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends State<KundliScreen> {
  int _chart = 0;

  @override
  Widget build(BuildContext context) {
    final labels = _chart == 0
        ? ['Asc\nVe', 'Su', '—', 'Ma', 'Ju', '—', 'Mo\nSa', '—', 'Me', 'Ke', '—', 'Ra']
        : ['Ju', '—', 'Ma', 'Mo', 'Ve', '—', 'Ra', 'Su', '—', 'Sa', 'Me', 'Ke'];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Kundli'),
        actions: [
          IconButton(
            tooltip: 'Share chart',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Save a birth profile to share your chart.')),
            ),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Text('Birth chart', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('Aanya Sharma · 18 May 1996 · 06:42 AM', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const Text('Bengaluru, Karnataka', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 18),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('D1 Rashi')),
              ButtonSegment(value: 1, label: Text('D9 Navamsa')),
            ],
            selected: {_chart},
            onSelectionChanged: (selection) => setState(() => _chart = selection.first),
            showSelectedIcon: false,
          ),
          const SizedBox(height: 18),
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                const Positioned.fill(child: CustomPaint(painter: _ChartPainter())),
                ...List.generate(12, (index) => Align(
                      alignment: _housePositions[index],
                      child: FractionallySizedBox(
                        widthFactor: 0.23,
                        heightFactor: 0.22,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${index + 1}', style: const TextStyle(fontSize: 9, color: Colors.black45)),
                            Text(labels[index], textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, height: 1.1, color: AppTheme.primaryPurple, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    )),
                const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded, color: AppTheme.saffron, size: 20),
                      SizedBox(height: 4),
                      Text('LAGNA', style: TextStyle(fontSize: 9, letterSpacing: 1, color: AppTheme.primaryPurple, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: _SummaryTile(icon: Icons.north_east_rounded, label: 'Ascendant', value: 'Taurus', tint: Color(0xFF725399))),
              SizedBox(width: 10),
              Expanded(child: _SummaryTile(icon: Icons.nightlight_outlined, label: 'Moon sign', value: 'Libra', tint: Color(0xFF4F7897))),
            ],
          ),
          const SizedBox(height: 22),
          const Text('Vimshottari dasha', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF0EBF6), borderRadius: BorderRadius.circular(16)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Expanded(child: Text('Current period', style: TextStyle(color: Colors.black54, fontSize: 12))), Text('Venus · Mercury', style: TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.w800))]),
                SizedBox(height: 12),
                ClipRRect(borderRadius: BorderRadius.all(Radius.circular(8)), child: LinearProgressIndicator(value: 0.62, minHeight: 7, color: AppTheme.saffron, backgroundColor: Colors.white)),
                SizedBox(height: 8),
                Text('Venus mahadasha · until August 2030', style: TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Chart insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const _InsightRow(icon: Icons.brightness_5_outlined, title: 'Manglik dosha', detail: 'No prominent influence in this sample chart', color: Color(0xFFB27332)),
          const SizedBox(height: 8),
          const _InsightRow(icon: Icons.stars_outlined, title: 'Nakshatra', detail: 'Swati · Pada 2', color: Color(0xFF548272)),
          const SizedBox(height: 16),
          const Text('For reflection only. Chart calculations require verified birth details and an astrology engine.', style: TextStyle(color: Colors.black45, fontSize: 11, height: 1.4)),
        ],
      ),
    );
  }
}

const _housePositions = <Alignment>[
  Alignment(0, -0.69), Alignment(0.53, -0.78), Alignment(0.79, -0.52),
  Alignment(0.79, 0), Alignment(0.79, 0.52), Alignment(0.53, 0.78),
  Alignment(0, 0.69), Alignment(-0.53, 0.78), Alignment(-0.79, 0.52),
  Alignment(-0.79, 0), Alignment(-0.79, -0.52), Alignment(-0.53, -0.78),
];

class _ChartPainter extends CustomPainter {
  const _ChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = const Color(0xFFB98A53)..strokeWidth = 1.1..style = PaintingStyle.stroke;
    final rect = Offset.zero & size;
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(4)), line);
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), line);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), line);
    final mx = size.width / 2;
    final my = size.height / 2;
    final diamond = Path()..moveTo(mx, 0)..lineTo(size.width, my)..lineTo(mx, size.height)..lineTo(0, my)..close();
    canvas.drawPath(diamond, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  const _SummaryTile({required this.icon, required this.label, required this.value, required this.tint});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [Icon(icon, color: tint, size: 20), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)), const SizedBox(height: 3), Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))]))]),
      );
}

class _InsightRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final Color color;

  const _InsightRow({required this.icon, required this.title, required this.detail, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [Icon(icon, color: color), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(detail, style: const TextStyle(fontSize: 11, color: Colors.black54))])), const Icon(Icons.chevron_right_rounded, color: Colors.black38)]),
      );
}
