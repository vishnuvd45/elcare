import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/responsive.dart';
import '../models/models.dart';
import '../services/services.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _chatService = AiChatService();
  final List<ChatMessage> _messages = [];
  bool _isStreaming = false;

  final _prompts = [
    'How am I doing today?',
    'My medications',
    'Schedule a visit',
    'Health tips',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final history = await _chatService.loadHistory();
      if (history.isNotEmpty && mounted) {
        setState(() => _messages.addAll(history));
      }
    } catch (_) {
      // No history available yet
    }
    if (_messages.isEmpty) {
      setState(() {
        _messages.add(ChatMessage(
          id: 'welcome',
          text: 'Hello! I\'m your ElCare health assistant. How can I help you today?',
          role: MessageRole.assistant,
          timestamp: DateTime.now(),
        ));
      });
    }
  }

  void _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isStreaming) return;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _controller.clear();
      _isStreaming = true;
    });

    // Save user message
    _chatService.saveMessage(userMsg);

    // Check for emergency
    if (_chatService.detectEmergency(text)) {
      final emergencyMsg = ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_emergency',
        text: '🚨 This sounds like an emergency. Please call 911 or use the SOS button immediately. I\'m alerting your emergency contacts.',
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      );
      setState(() {
        _messages.add(emergencyMsg);
        _isStreaming = false;
      });
      _chatService.saveMessage(emergencyMsg);
      _scrollToBottom();
      return;
    }

    // Stream AI response
    final botId = '${DateTime.now().millisecondsSinceEpoch}_bot';
    final botMsg = ChatMessage(
      id: botId,
      text: '',
      role: MessageRole.assistant,
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    setState(() => _messages.add(botMsg));

    String fullResponse = '';
    try {
      await for (final chunk in _chatService.sendMessage(
        userMessage: text,
        history: _messages.where((m) => m.id != botId).toList(),
      )) {
        fullResponse += chunk;
        if (!mounted) return;
        setState(() {
          final idx = _messages.indexWhere((m) => m.id == botId);
          if (idx >= 0) {
            _messages[idx] = ChatMessage(
              id: botId,
              text: fullResponse,
              role: MessageRole.assistant,
              timestamp: DateTime.now(),
              isStreaming: true,
            );
          }
        });
        _scrollToBottom();
      }
    } catch (_) {
      fullResponse = fullResponse.isEmpty
          ? 'I\'m sorry, I\'m having trouble right now. Please try again.'
          : fullResponse;
    }

    if (!mounted) return;
    final finalMsg = ChatMessage(
      id: botId,
      text: fullResponse,
      role: MessageRole.assistant,
      timestamp: DateTime.now(),
    );
    setState(() {
      final idx = _messages.indexWhere((m) => m.id == botId);
      if (idx >= 0) _messages[idx] = finalMsg;
      _isStreaming = false;
    });
    _chatService.saveMessage(finalMsg);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            decoration: const BoxDecoration(gradient: S.heroGrad),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: S.accentGrad,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.smart_toy_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ElCare AI',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _isStreaming ? 'Typing...' : 'Your health assistant',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Quick prompts
          if (_messages.length <= 2)
            Container(
              color: S.surface(context),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: _prompts
                      .map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              _controller.text = p;
                              _send();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: S.surfaceSoft(context),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: S.border(context)),
                              ),
                              child: Text(
                                p,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: S.textSecondary(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),

          // Messages
          Expanded(
            child: ResponsiveContent(
              maxWidth: 800,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (_, i) => _Bubble(msg: _messages[i]),
              ),
            ),
          ),

          // Input
          Container(
            color: S.surface(context),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: S.surfaceSoft(context),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: S.border(context)),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(
                          fontSize: 15,
                          color: S.textPrimary(context),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Say something...',
                          hintStyle: TextStyle(color: S.textTertiary(context)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: S.primaryGrad,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: S.glowPrimary(),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage msg;

  const _Bubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.role == MessageRole.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          gradient: isUser ? S.primaryGrad : null,
          color: isUser ? null : S.surface(context),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 6),
            bottomRight: Radius.circular(isUser ? 6 : 18),
          ),
          border: isUser ? null : Border.all(color: S.border(context)),
          boxShadow: S.shadowSm(context),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                msg.text,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.55,
                  color: isUser ? Colors.white : S.textPrimary(context),
                ),
              ),
            ),
            if (msg.isStreaming) ...[
              const SizedBox(width: 6),
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: S.textTertiary(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
