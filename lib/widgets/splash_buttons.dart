import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Row of bottom interactive buttons for Screen 1 (Splash Screen):
/// 1. Pink rounded capsule button ("let's begin →") with press scale down effect.
/// 2. Separate white circular arrow button with tap elevation effect.
class SplashButtonsRow extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback? onQuizTap;

  const SplashButtonsRow({
    super.key,
    required this.onTap,
    this.onQuizTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Bottom left: Large rounded pink button
        _PinkLetsBeginButton(onTap: onTap),
        const SizedBox(width: 14),
        // To its right: Separate white circular button with dark arrow
        _WhiteArrowButton(onTap: onQuizTap ?? onTap),
      ],
    );
  }
}

class _PinkLetsBeginButton extends StatefulWidget {
  final VoidCallback onTap;

  const _PinkLetsBeginButton({
    required this.onTap,
  });

  @override
  State<_PinkLetsBeginButton> createState() => _PinkLetsBeginButtonState();
}

class _PinkLetsBeginButtonState extends State<_PinkLetsBeginButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 56, // +2 pt height
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFD7797E),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD7797E).withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "let's begin",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 21, // +2 pt font size
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 20, // +2 pt icon size
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhiteArrowButton extends StatefulWidget {
  final VoidCallback onTap;

  const _WhiteArrowButton({
    required this.onTap,
  });

  @override
  State<_WhiteArrowButton> createState() => _WhiteArrowButtonState();
}

class _WhiteArrowButtonState extends State<_WhiteArrowButton> {
  bool _isElevated = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isElevated = true),
      onTapUp: (_) {
        setState(() => _isElevated = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isElevated = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _isElevated ? -3 : 0, 0),
        width: 56, // +2 pt width
        height: 56, // +2 pt height
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isElevated ? 0.20 : 0.08),
              blurRadius: _isElevated ? 16 : 8,
              offset: Offset(0, _isElevated ? 8 : 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.arrow_forward_rounded,
            color: Color(0xFF2F332D),
            size: 24, // +2 pt icon size
          ),
        ),
      ),
    );
  }
}
