import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';

// AI Tutor using Gemma 2B via TFLite
// This is a placeholder for TFLite integration - actual implementation requires:
// 1. Download Gemma 2B TFLite model
// 2. Add tflite_flutter package
// 3. Load model and run inference

class AITutorScreen extends StatefulWidget {
  final String? questionId;
  final String? questionText;
  final String? userAnswer;
  final String? correctAnswer;

  const AITutorScreen({
    Key? key,
    this.questionId,
    this.questionText,
    this.userAnswer,
    this.correctAnswer,
  }) : super(key: key);

  @override
  State<AITutorScreen> createState() => _AITutorScreenState();
}

class _AITutorScreenState extends State<AITutorScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  void _initializeChat() {
    if (widget.questionText != null) {
      // Start with context about the question
      _messages.add(ChatMessage(
        text: 'I see you attempted: "${widget.questionText}"\n\n'
            'Your answer: ${widget.userAnswer ?? "Not answered"}\n'
            'Correct answer: ${widget.correctAnswer}\n\n'
            'Would you like me to explain why ${widget.correctAnswer} is correct?',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } else {
      _messages.add(ChatMessage(
        text: 'Hi! I\'m your AI tutor powered by Gemma 2B. Ask me anything about civil engineering! 📚',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _messageController.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    // Simulate AI response
    // TODO: Replace with actual TFLite inference
    await Future.delayed(const Duration(seconds: 2));

    final response = await _getAIResponse(text);

    setState(() {
      _messages.add(ChatMessage(
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      ));
      _isTyping = false;
    });

    _scrollToBottom();
  }

  Future<String> _getAIResponse(String userMessage) async {
    // TODO: Implement actual Gemma 2B TFLite inference
    // For now, return intelligent mock responses

    final lowerMessage = userMessage.toLowerCase();

    if (lowerMessage.contains('explain') || lowerMessage.contains('why')) {
      return 'Let me break this down step by step:\n\n'
          '1. The question tests [concept]\n'
          '2. According to IS 456-2000, the key principle is...\n'
          '3. The correct answer is ${widget.correctAnswer} because...\n\n'
          'Does this make sense? Feel free to ask follow-up questions!';
    }

    if (lowerMessage.contains('formula') || lowerMessage.contains('equation')) {
      return 'The relevant formula here is:\n\n'
          'M = (σ × b × d²) / 6\n\n'
          'Where:\n'
          '• M = Bending moment\n'
          '• σ = Stress\n'
          '• b = Width\n'
          '• d = Effective depth\n\n'
          'Would you like me to solve a numerical example?';
    }

    if (lowerMessage.contains('code') || lowerMessage.contains('is 456')) {
      return 'According to IS 456-2000:\n\n'
          '• Minimum grade of concrete: M20\n'
          '• Nominal cover for beams: 25mm\n'
          '• Partial safety factor for steel: 1.15\n\n'
          'Let me know if you need more specific code provisions!';
    }

    return 'That\'s a great question! Let me help you understand this better.\n\n'
        '[AI explanation would appear here based on Gemma 2B inference]\n\n'
        'Is there anything specific you\'d like me to clarify?';
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.cardDark,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppTheme.neonEmerald, AppTheme.electricPurple],
                ),
              ),
              child: const Icon(Icons.psychology, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Tutor',
                  style: GoogleFonts.outfit(fontSize: 16, color: Colors.white),
                ),
                Text(
                  'Powered by Gemma 2B',
                  style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.neonEmerald),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                return _buildMessage(_messages[index]);
              },
            ),
          ),

          // Input area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: GoogleFonts.dmSans(color: Colors.white),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Ask me anything...',
                      hintStyle: GoogleFonts.dmSans(color: Colors.white30),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppTheme.neonEmerald, AppTheme.electricPurple],
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: AppTheme.deepSpaceBlue),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppTheme.neonEmerald, AppTheme.electricPurple],
                ),
              ),
              child: const Icon(Icons.psychology, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: GoogleFonts.dmSans(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.neonEmerald,
              ),
              child: const Icon(Icons.person, size: 18, color: AppTheme.deepSpaceBlue),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppTheme.neonEmerald, AppTheme.electricPurple],
              ),
            ),
            child: const Icon(Icons.psychology, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 8),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                const SizedBox(width: 4),
                _buildDot(1),
                const SizedBox(width: 4),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0.3, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      onEnd: () => setState(() {}),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.neonEmerald,
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
