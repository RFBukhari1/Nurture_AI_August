import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import '../models/companion_message.dart';
import '../services/companion_service.dart';

/// Screen: My Companion (AI Companion Chat Screen)
/// Replicates the EXACT image assets from Image 2 (organic_blobs.png & botanical_leaves.png),
/// scaled up generously with BoxFit.fill to ensure 100% visibility and maximum rich layout density.
class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final CompanionService _companionService = CompanionService();

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    await _companionService.sendMessage(text, true);
    _scrollToBottom();

    // Simulated warm companion reply
    Future.delayed(const Duration(milliseconds: 900), () async {
      if (!mounted) return;
      await _companionService.sendMessage(
        "Take a deep breath, mama. You're doing the best you can, and that is enough.",
        false,
      );
      _scrollToBottom();
    });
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
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFDF7F0);

    return Scaffold(
      backgroundColor: const Color(0xFFECE7DF),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 430,
            maxHeight: 932,
          ),
          width: double.infinity,
          height: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: backgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              return Stack(
                children: [
                  // LAYER 0: Scaled Up Top Background Texture Blob behind text
                  Positioned(
                    top: -40,
                    left: -30,
                    width: 360,
                    height: 360,
                    child: Opacity(
                      opacity: 0.35,
                      child: Image.asset(
                        'assets/images/organic_blobs.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.topLeft,
                      ),
                    ),
                  ),

                  // LAYER 1: Exact organic_blobs.png asset (Original Rich Opacity & Scaling)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    width: width * 0.75,
                    height: height * 0.78,
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.fill,
                      alignment: Alignment.bottomRight,
                    ),
                  ),

                  // LAYER 2: Exact botanical_leaves.png asset (Top Right - Scaled UP)
                  Positioned(
                    top: 10,
                    right: 0,
                    height: 290,
                    child: Image.asset(
                      'assets/images/botanical_leaves.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topRight,
                    ),
                  ),

                  // LAYER 3: Main Layout (Header, Chat list, Input bar)
                  SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Title: "my companion"
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 72.0, // Indent header slightly for back button
                            top: 22.0,
                            right: 28.0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "my",
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF233219),
                                  height: 1.05,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Text(
                                "companion",
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF233219),
                                  height: 1.05,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Chat Messages List
                        Expanded(
                          child: StreamBuilder<List<CompanionMessage>>(
                            stream: _companionService.getMessagesStream(),
                            builder: (context, snapshot) {
                              final _messages = snapshot.data ?? [];
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                _scrollToBottom();
                              });
                              return ListView.builder(
                                controller: _scrollController,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24.0,
                                  vertical: 10.0,
                                ),
                                itemCount: _messages.length,
                                itemBuilder: (context, index) {
                                  final msg = _messages[index];
                                  return _buildChatBubble(msg);
                                },
                              );
                            }
                          ),
                        ),

                        // Bottom Floating Capsule Input Bar
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                          child: Container(
                            height: 64,
                            padding: const EdgeInsets.only(left: 24, right: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(34),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _textController,
                                    onSubmitted: (_) => _sendMessage(),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF2C302E),
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Write something...",
                                      hintStyle: GoogleFonts.plusJakartaSans(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF9A9A9A),
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                // Pink Coral Action Circle Button
                                GestureDetector(
                                  onTap: _sendMessage,
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE27B80),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFE27B80)
                                              .withValues(alpha: 0.35),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // LAYER 4: Back Button placed LAST in Stack (Top-most Z-index)
                  Positioned(
                    top: 44,
                    left: 20,
                    child: GestureDetector(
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
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF2C302E),
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChatBubble(CompanionMessage message) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 250),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          decoration: BoxDecoration(
            color: isUser ? const Color(0xFF819266) : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(22),
              topRight: const Radius.circular(22),
              bottomLeft: Radius.circular(isUser ? 22 : 6),
              bottomRight: Radius.circular(isUser ? 6 : 22),
            ),
            boxShadow: isUser
                ? [
                    BoxShadow(
                      color: const Color(0xFF819266).withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: Text(
            message.text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15.5,
              height: 1.38,
              fontWeight: FontWeight.w700,
              color: isUser ? Colors.white : const Color(0xFF1C2516),
            ),
          ),
        ),
      ),
    );
  }
}
