import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/ai_astrologer.dart';
import '../services/admin_catalog_service.dart';
import '../services/ai_service.dart';
import '../widgets/ai_astrologer_avatar.dart';

class AIChatScreen extends StatefulWidget {
  /// Optional preselected astrologer id (e.g. 'g01', 'g37').
  final String? astrologerId;

  /// Optional birth chart data to include with AI queries.
  final Map<String, dynamic>? birthChart;

  const AIChatScreen({super.key, this.astrologerId, this.birthChart});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _aiService = const AIService();
  final _catalog = AdminCatalogService.instance;
  final List<_ChatMessage> _messages = [];
  late AIAstrologer _selected;
  Timer? _sessionTimer;
  int _elapsedSeconds = 0;
  int _sessionRate = 0;
  bool _sessionActive = false;
  bool _isThinking = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _selected = aiAstrologers.firstWhere(
      (a) => a.id == widget.astrologerId,
      orElse: () => aiAstrologers.first,
    );
    _catalog.addListener(_catalogChanged);
    _userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    _messages.add(_ChatMessage(text: _selected.greeting, isUser: false));
  }

  void _catalogChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _catalog.removeListener(_catalogChanged);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startSession() {
    final aiFacility =
        _catalog.facilities.where((item) => item.id == 'ai-chat');
    if (aiFacility.isNotEmpty && !aiFacility.first.enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('AI astrologer chat is currently unavailable.')),
      );
      return;
    }
    _sessionTimer?.cancel();
    setState(() {
      _sessionActive = true;
      _elapsedSeconds = 0;
      _sessionRate = _catalog.aiRateFor(_selected.id);
    });
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _sessionActive) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  void _stopSession() {
    _sessionTimer?.cancel();
    setState(() => _sessionActive = false);
  }

  Future<void> _sendMessage([String? suggestedPrompt]) async {
    final prompt = (suggestedPrompt ?? _inputController.text).trim();
    if (prompt.isEmpty || _isThinking) return;
    if (!_sessionActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Start a chat session to send a message.')),
      );
      return;
    }

    setState(() {
      _messages.add(_ChatMessage(text: prompt, isUser: true));
      _inputController.clear();
      _isThinking = true;
    });
    _scrollToLatest();

    try {
      final response = await _aiService.generateResponse(
        prompt: prompt,
        personaId: _selected.personaType,
        userId: _userId ?? 'demo-user',
      );
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(text: response, isUser: false));
        _isThinking = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isThinking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('AI error: $e')),
      );
    } finally {
      _scrollToLatest();
    }
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat · ${_selected.name}'),
        actions: [
          IconButton(
            tooltip: 'Chart reading',
            onPressed: widget.birthChart != null
                ? () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Birth chart loaded — ask about your kundli.')),
                  )
                : null,
            icon: const Icon(Icons.pie_chart_outline_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: _SelectedGuideCard(astrologer: _selected),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SessionMeter(
              active: _sessionActive,
              rate: _sessionActive
                  ? _sessionRate
                  : _catalog.aiRateFor(_selected.id),
              elapsedSeconds: _elapsedSeconds,
              onStart: _startSession,
              onStop: _stopSession,
            ),
          ),
          SizedBox(
            height: 43,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: _selected.prompts.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) => ActionChip(
                label: Text(_selected.prompts[index]),
                onPressed: () => _sendMessage(_selected.prompts[index]),
                backgroundColor: Colors.white,
                side:
                    BorderSide(color: _selected.color.withValues(alpha: 0.18)),
                labelStyle: TextStyle(
                    color: _selected.color,
                    fontWeight: FontWeight.w700,
                    fontSize: 11),
              ),
            ),
          ),
          const Divider(height: 12),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              itemCount: _messages.length + (_isThinking ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= _messages.length) {
                  return _ThinkingBubble(astrologer: _selected);
                }
                final message = _messages[index];
                return _ChatBubble(
                  isUser: message.isUser,
                  text: message.text,
                  astrologer: _selected,
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                12, 8, 12, 10 + MediaQuery.paddingOf(context).bottom),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Voice input',
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Voice input — speak your question to the AI astrologer.')),
                  ),
                  icon: const Icon(Icons.mic_none_rounded),
                ),
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Ask ${_selected.name}…',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Send message',
                  onPressed: _isThinking ? null : () => _sendMessage(),
                  style: IconButton.styleFrom(
                      backgroundColor: AppTheme.primaryPurple,
                      foregroundColor: Colors.white),
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedGuideCard extends StatelessWidget {
  final AIAstrologer astrologer;

  const _SelectedGuideCard({required this.astrologer});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          _PersonaAvatar(astrologer: astrologer, size: 56),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                        child: Text(astrologer.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14))),
                    const SizedBox(width: 6),
                    Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                            color: Color(0xFF47A775), shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    const Text('AI GUIDE',
                        style: TextStyle(
                            color: Color(0xFF428C68),
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 3),
                Text('${astrologer.grade} · ${astrologer.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(color: Colors.black54, fontSize: 11)),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                  '₹${AdminCatalogService.instance.aiRateFor(astrologer.id)}/min',
                  style: TextStyle(
                      color: astrologer.color,
                      fontWeight: FontWeight.w900,
                      fontSize: 12)),
              const SizedBox(height: 4),
              Text('${astrologer.languages.length} languages',
                  style: const TextStyle(color: Colors.black54, fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonaAvatar extends StatelessWidget {
  final AIAstrologer astrologer;
  final double size;

  const _PersonaAvatar({required this.astrologer, required this.size});

  @override
  Widget build(BuildContext context) {
    return AIAstrologerAvatar(astrologer: astrologer, size: size);
  }
}

class _SessionMeter extends StatelessWidget {
  final bool active;
  final int rate;
  final int elapsedSeconds;
  final VoidCallback onStart;
  final VoidCallback onStop;

  const _SessionMeter({
    required this.active,
    required this.rate,
    required this.elapsedSeconds,
    required this.onStart,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = (elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (elapsedSeconds % 60).toString().padLeft(2, '0');
    final estimate = (elapsedSeconds * rate / 60).toStringAsFixed(2);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEAF4EC) : const Color(0xFFF4EFF8),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active
                      ? '$minutes:$seconds  ·  Est. ₹$estimate'
                      : '₹$rate / min',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  active
                      ? 'Preview session · estimate only'
                      : 'Start a billed chat · preview billing only',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 34,
            child: FilledButton(
              onPressed: active ? onStop : onStart,
              style: FilledButton.styleFrom(
                backgroundColor:
                    active ? const Color(0xFF9B4444) : AppTheme.primaryPurple,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(active ? 'End' : 'Start',
                  style: const TextStyle(fontSize: 11)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({required this.text, required this.isUser});
}

class _ChatBubble extends StatelessWidget {
  final bool isUser;
  final String text;
  final AIAstrologer astrologer;

  const _ChatBubble(
      {required this.isUser, required this.text, required this.astrologer});

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 290),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isUser ? AppTheme.primaryPurple : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(17),
          topRight: const Radius.circular(17),
          bottomLeft: Radius.circular(isUser ? 17 : 5),
          bottomRight: Radius.circular(isUser ? 5 : 17),
        ),
      ),
      child: Text(text,
          style: TextStyle(
              color: isUser ? Colors.white : Colors.black87, height: 1.4)),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            _PersonaAvatar(astrologer: astrologer, size: 30),
            const SizedBox(width: 7),
          ],
          Flexible(child: bubble),
        ],
      ),
    );
  }
}

class _ThinkingBubble extends StatelessWidget {
  final AIAstrologer astrologer;

  const _ThinkingBubble({required this.astrologer});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PersonaAvatar(astrologer: astrologer, size: 30),
        const SizedBox(width: 8),
        const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
                width: 38,
                height: 18,
                child: LinearProgressIndicator(minHeight: 3))),
      ],
    );
  }
}