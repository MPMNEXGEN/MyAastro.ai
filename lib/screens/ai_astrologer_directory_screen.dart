import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/ai_astrologer.dart';
import '../services/admin_catalog_service.dart';
import '../widgets/ai_astrologer_avatar.dart';
import 'ai_chat_screen.dart';

class AIAstrologerDirectoryScreen extends StatefulWidget {
  const AIAstrologerDirectoryScreen({super.key});

  @override
  State<AIAstrologerDirectoryScreen> createState() =>
      _AIAstrologerDirectoryScreenState();
}

class _AIAstrologerDirectoryScreenState
    extends State<AIAstrologerDirectoryScreen> {
  final _searchController = TextEditingController();
  final _catalog = AdminCatalogService.instance;
  String _category = 'All';
  String _language = 'All languages';
  bool _onlineOnly = false;

  static const _categories = [
    'All',
    'Classical',
    'Corporate',
    'Therapeutic',
    'Cybernetic',
    'Quantum',
  ];

  List<String> get _languages => [
        'All languages',
        ...aiAstrologers.expand((guide) => guide.languages).toSet().toList()
          ..sort(),
      ];

  List<AIAstrologer> get _visibleGuides {
    final query = _searchController.text.trim().toLowerCase();
    return aiAstrologers.where((guide) {
      final matchesCategory = _category == 'All' ||
          switch (_category) {
            'Classical' => guide.domain == AstrologerDomain.classical,
            'Corporate' => guide.domain == AstrologerDomain.corporate,
            'Therapeutic' => guide.domain == AstrologerDomain.therapeutic,
            'Cybernetic' => guide.domain == AstrologerDomain.cybernetic,
            'Quantum' => guide.domain == AstrologerDomain.quantum,
            _ => true,
          };
      final matchesLanguage =
          _language == 'All languages' || guide.languages.contains(_language);
      final matchesOnline = !_onlineOnly || guide.isOnline;
      final matchesQuery = query.isEmpty ||
          guide.name.toLowerCase().contains(query) ||
          guide.title.toLowerCase().contains(query) ||
          guide.focus.toLowerCase().contains(query) ||
          guide.languages
              .any((language) => language.toLowerCase().contains(query));
      return matchesCategory &&
          matchesLanguage &&
          matchesOnline &&
          matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _catalog,
      builder: (context, _) {
        final guides = _visibleGuides.where((guide) {
          final aiChatFacility =
              _catalog.facilities.where((item) => item.id == 'ai-chat');
          return aiChatFacility.isEmpty || aiChatFacility.first.enabled;
        }).toList();
        return Scaffold(
          appBar: AppBar(
            title: const Text('AI guides'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Center(
                  child: Text('${guides.length} guides',
                      style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search name, specialty or language',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                          filled: true,
                          fillColor: Colors.white,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 9),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        height: 32,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 7),
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            return ChoiceChip(
                              label: Text(category),
                              selected: category == _category,
                              onSelected: (_) =>
                                  setState(() => _category = category),
                              visualDensity: VisualDensity.compact,
                              selectedColor: AppTheme.primaryPurple
                                  .withValues(alpha: 0.13),
                              labelStyle: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: category == _category
                                      ? AppTheme.primaryPurple
                                      : Colors.black54),
                              side: BorderSide(
                                  color: category == _category
                                      ? AppTheme.primaryPurple
                                          .withValues(alpha: 0.35)
                                      : Colors.black12),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _language,
                              isExpanded: true,
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none),
                              ),
                              items: _languages
                                  .map((language) => DropdownMenuItem(
                                      value: language,
                                      child: Text(language,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis)))
                                  .toList(),
                              onChanged: (language) => setState(() =>
                                  _language = language ?? 'All languages'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Online now'),
                            selected: _onlineOnly,
                            onSelected: (value) =>
                                setState(() => _onlineOnly = value),
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            selectedColor: const Color(0xFFE2F0E6),
                            labelStyle: TextStyle(
                                fontSize: 11,
                                color: _onlineOnly
                                    ? const Color(0xFF39724F)
                                    : Colors.black54,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                    ],
                  ),
                ),
              ),
              if (guides.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('No guides match these filters.')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.crossAxisExtent;
                      final columns = width >= 900
                          ? 4
                          : width >= 600
                              ? 3
                              : width >= 340
                                  ? 2
                                  : 1;
                      return SliverGrid.builder(
                        itemCount: guides.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisExtent: 236,
                          crossAxisSpacing: 11,
                          mainAxisSpacing: 11,
                        ),
                        itemBuilder: (context, index) => _GuideCard(
                          guide: guides[index],
                          rate: _catalog.aiRateFor(guides[index].id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  AIChatScreen(astrologerId: guides[index].id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _GuideCard extends StatelessWidget {
  final AIAstrologer guide;
  final int rate;
  final VoidCallback onTap;

  const _GuideCard(
      {required this.guide, required this.rate, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AIAstrologerPortrait(astrologer: guide),
                  Positioned(
                    top: 9,
                    left: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 5),
                      decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.66),
                          borderRadius: BorderRadius.circular(10)),
                      child: Text(
                          '${guide.grade} · ${guide.rating.toStringAsFixed(1)} demo',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 5),
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.93),
                          borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                  color: guide.isOnline
                                      ? const Color(0xFF43A66F)
                                      : Colors.grey,
                                  shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text(guide.isOnline ? 'Online' : 'Away',
                              style: const TextStyle(
                                  fontSize: 9, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: 45,
                      decoration: const BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0x99000000)])),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 9,
                    child: Text(
                        '${guide.age} yrs · ${guide.experienceYears}+ yrs practice',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(guide.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(guide.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: guide.color,
                            fontWeight: FontWeight.w700,
                            fontSize: 10)),
                    const SizedBox(height: 5),
                    Expanded(
                        child: Text(
                            '${guide.languages.take(3).join(' · ')} +${guide.languages.length - 3} more',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 9,
                                height: 1.2))),
                    Row(
                      children: [
                        Expanded(
                            child: Text('₹$rate/min',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.primaryPurple,
                                    fontSize: 13))),
                        const SizedBox(width: 4),
                        SizedBox(
                          height: 30,
                          child: FilledButton(
                            onPressed: onTap,
                            style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.saffron,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 11),
                                visualDensity: VisualDensity.compact),
                            child: const Text('Chat',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 10)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
