import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/fluid_aura_painter.dart';
import 'home_dashboard_screen.dart';

/// Screen: My Companion (AI Companion Chat Screen)
///
/// Features:
/// 1. Liquid gradient aura animation in Pinterest sunset gold reference palette.
/// 2. Interactive touch light-up disabled as requested (smooth non-disruptive aura drift).
/// 3. Harmonized speech bubbles: AI Companion in crisp warm white, User in deep velvety sunset berry-wine.
/// 4. Bottom floating capsule input bar:
///    - Microphone button on the left for audio input with recording indicator.
///    - Text input field with responsive hint.
///    - Send button on the right, disabled when empty and vibrant when text is entered.
class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final String time;

  const _ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
  });
}

class _CompanionScreenState extends State<CompanionScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _canSend = false;
  bool _isRecording = false;

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text: "Hi Aisha, how are you feeling today?",
      isUser: false,
      time: "10:14 AM",
    ),
    const _ChatMessage(
      text: "I feel a bit\noverwhelmed...",
      isUser: true,
      time: "10:15 AM",
    ),
    const _ChatMessage(
      text: "I'm here for you.\nWant to talk about it?",
      isUser: false,
      time: "10:15 AM",
    ),
  ];

  final List<String> _companionReplies = [
    "Take a deep breath, mama. You're doing the best you can, and that is more than enough.",
    "I hear you. Remember to give yourself grace today; every small step counts.",
    "It is completely normal to feel this way. Let's take a slow, gentle moment together.",
    "You are not alone in this journey. I am right here listening whenever you need me.",
    "Be gentle with yourself today. You are doing an incredible job navigating so much.",
  ];
  int _replyIndex = 0;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final canSend = _textController.text.trim().isNotEmpty;
    if (canSend != _canSend) {
      setState(() {
        _canSend = canSend;
      });
    }
  }

  void _toggleAudioRecording() {
    setState(() {
      _isRecording = !_isRecording;
    });

    if (_isRecording) {
      // Gentle audio recording feedback
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.mic, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(
                "Listening to your voice...",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF9E264E),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      );
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final amPm = now.hour >= 12 ? 'PM' : 'AM';
    final timeStr = "$hour:$minute $amPm";

    setState(() {
      _messages.add(
        _ChatMessage(
          text: text,
          isUser: true,
          time: timeStr,
        ),
      );
      _textController.clear();
      _canSend = false;
      _isTyping = true;
    });

    _scrollToBottom();

    // Natural companion reply delay
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          _ChatMessage(
            text: _companionReplies[_replyIndex % _companionReplies.length],
            isUser: false,
            time: timeStr,
          ),
        );
        _replyIndex++;
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE7DF), // Seamless with rest of app on desktop
      body: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isDesktop = screenWidth > 500;

            return Container(
              constraints: const BoxConstraints(
                maxWidth: 430,
                maxHeight: 932,
              ),
              width: double.infinity,
              height: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFFE456E),
                boxShadow: isDesktop
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 28,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: FluidAuraBackground(
                palette: AuraColorPalette.sunsetGold, // Exact reference pin colors
                speed: 1.0,
                enableInteractiveTouch: false, // Touch lighting disabled as requested
                child: Column(
                  children: [
                    // Top App Bar / Header
                    _buildTopBar(isDesktop),

                    // Speech Bubbles List
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20.0,
                          vertical: 12.0,
                        ),
                        itemCount: _messages.length + (_isTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _messages.length && _isTyping) {
                            return _buildTypingIndicator();
                          }
                          final msg = _messages[index];
                          return _buildChatBubble(msg);
                        },
                      ),
                    ),

                    // Bottom Floating Capsule Input Bar
                    _buildTextInputBar(isDesktop),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDesktop) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          isDesktop ? 16 : 8,
          16,
          8,
        ),
        child: Row(
          children: [
            // Back Button
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const HomeDashboardScreen(),
                  ),
                  (route) => false,
                );
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 14),

            // Header Title (Cormorant Garamond - matching rest of app)
            Expanded(
              child: Text(
                "AI Companion",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 1),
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

  Widget _buildChatBubble(_ChatMessage message) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 275),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                // Harmonized with sunset palette: Velvety deep berry-wine for user, crisp white for AI
                color: isUser
                    ? const Color(0xFF9E264E)
                    : Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(22),
                  topRight: const Radius.circular(22),
                  bottomLeft: Radius.circular(isUser ? 22 : 6),
                  bottomRight: Radius.circular(isUser ? 6 : 22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isUser
                        ? const Color(0xFF6B142F).withValues(alpha: 0.35)
                        : Colors.black.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: isUser ? Colors.white : const Color(0xFF1F241F),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: EdgeInsets.only(
              left: isUser ? 0 : 8,
              right: isUser ? 8 : 0,
            ),
            child: Text(
              message.time,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.75),
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(6),
              bottomRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Companion is listening",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(width: 8),
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color(0xFFE27B80),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextInputBar(bool isDesktop) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          6,
          16,
          isDesktop ? 18 : 20,
        ),
        child: Container(
          height: 60,
          padding: const EdgeInsets.only(left: 8, right: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.98),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              // Microphone Audio Input Button on the other side (Left)
              GestureDetector(
                key: const ValueKey('chat_mic_button'),
                onTap: _toggleAudioRecording,
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isRecording
                        ? const Color(0xFFFE587E).withValues(alpha: 0.16)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      _isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: _isRecording
                          ? const Color(0xFFFE587E)
                          : const Color(0xFF757575),
                      size: 24,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Text Field
              Expanded(
                child: TextField(
                  key: const ValueKey('chat_input_field'),
                  controller: _textController,
                  onSubmitted: (_) {
                    if (_canSend) _sendMessage();
                  },
                  textInputAction: TextInputAction.send,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2C302E),
                  ),
                  decoration: InputDecoration(
                    hintText: _isRecording
                        ? "Listening to voice input..."
                        : "Write something...",
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      color: _isRecording
                          ? const Color(0xFFFE587E)
                          : const Color(0xFF9E9E9E),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Send Button (Disabled when empty, active when text is entered)
              GestureDetector(
                key: const ValueKey('chat_send_button'),
                onTap: _canSend ? _sendMessage : null,
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _canSend
                        ? const Color(0xFFFE587E)
                        : const Color(0xFFECEFF1),
                    shape: BoxShape.circle,
                    boxShadow: _canSend
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFE587E)
                                  .withValues(alpha: 0.40),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.arrow_upward_rounded,
                      color: _canSend
                          ? Colors.white
                          : const Color(0xFFB0BEC5),
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
