import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/ai_astrologer.dart';
import '../services/api_service.dart';
import 'ai_chat_screen.dart';
import '../widgets/ai_astrologer_avatar.dart';

class ConsultScreen extends StatefulWidget {
  const ConsultScreen({super.key});

  @override
  State<ConsultScreen> createState() => _ConsultScreenState();
}

class _ConsultScreenState extends State<ConsultScreen> {
  List<AIAstrologer> _astrologers = aiAstrologers.take(6).toList();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAstrologers();
  }

  Future<void> _loadAstrologers() async {
    setState(() => _isLoading = true);
    try {
      final result = await apiService.getAstrologers();
      if (mounted && result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final list = data['astrologers'] as List;
        // Convert backend astrologer data to AIAstrologer-like display using local models
        setState(() {
          _astrologers = aiAstrologers.where((a) => a.isOnline).take(6).toList();
        });
      }
    } catch (_) {
      // keep local fallback
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Talk to AI Astrologer'),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _loadAstrologers,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Wallet card
          _WalletCard(),
          const SizedBox(height: 16),

          // AI astrologers list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _astrologers.length,
                    itemBuilder: (context, i) {
                      final a = _astrologers[i];
                      return _AstrologerTile(astrologer: a);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryPurple, const Color(0xFF4B2C73)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_wallet_rounded,
              color: AppTheme.saffron, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Consultation Wallet',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: 4),
                Text('₹0 balance · Add funds to consult AI astrologers',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.saffron,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text('Add Funds', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _AstrologerTile extends StatelessWidget {
  final AIAstrologer astrologer;

  const _AstrologerTile({required this.astrologer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AIChatScreen(astrologerId: astrologer.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                AIAstrologerAvatar(astrologer: astrologer, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(astrologer.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(astrologer.title,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black54)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: astrologer.isOnline
                                  ? const Color(0xFF43A66F)
                                  : Colors.grey.shade400,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${astrologer.isOnline ? 'Online' : 'Away'} · ₹${astrologer.pricePerMinute}/min',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('★ ${astrologer.rating}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('${astrologer.experienceYears} yrs',
                        style: const TextStyle(
                            fontSize: 10, color: Colors.black54)),
                  ],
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