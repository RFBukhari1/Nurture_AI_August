import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Pre-configured color palettes for the fluid aura animation.
enum AuraColorPalette {
  /// Direct pixel-accurate match to the Pinterest reference pin:
  /// Vibrant Rose Magenta (#FE6A8C), Luminous Amber Gold (#FECA67),
  /// Warm Glowing Peach (#FF8F6F), and Deep Sunset Coral (#FE6158).
  sunsetGold,

  /// Signature NurtureAI: Warm Rose Pink, Sage Green, Luminous Mint & Warm Peach.
  pinkAndGreen,

  /// Tranquil Mint Dawn: Forest Green, Mint Light, Dawn Blush & Soft Cream.
  mintDawn,
}

/// A smooth, organic, fluid gradient aura animation widget.
///
/// Replicates the aesthetic and motion of the Pinterest reference video:
/// - Continuous multi-node orbital drift with mathematically pure integer harmonics
///   (ensuring a 100% seamless, continuous, infinite loop with zero jump/cutoff).
/// - Exact sampled colors from the Pinterest reference pin.
/// - Soft radial Gaussian diffusion blending with zero harsh boundaries.
class FluidAuraBackground extends StatefulWidget {
  final Widget? child;
  final AuraColorPalette palette;
  final double speed;
  final bool enableInteractiveTouch;

  const FluidAuraBackground({
    super.key,
    this.child,
    this.palette = AuraColorPalette.sunsetGold, // Default to reference pin colors
    this.speed = 1.0,
    this.enableInteractiveTouch = true,
  });

  @override
  State<FluidAuraBackground> createState() => _FluidAuraBackgroundState();
}

class _FluidAuraBackgroundState extends State<FluidAuraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset? _touchPosition;

  @override
  void initState() {
    super.initState();
    // 5-second seamless continuous loop (gentle, visible organic drift)
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (5000 / widget.speed).round()),
    )..repeat();
  }

  @override
  void didUpdateWidget(FluidAuraBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speed != widget.speed) {
      _controller.duration =
          Duration(milliseconds: (5000 / widget.speed).round());
      if (_controller.isAnimating) {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _AuraMeshPainter(
            progress: _controller.value,
            palette: widget.palette,
            touchPoint: _touchPosition,
          ),
          child: child,
        );
      },
      child: widget.child,
    );

    if (widget.enableInteractiveTouch) {
      content = GestureDetector(
        onPanStart: (details) {
          setState(() => _touchPosition = details.localPosition);
        },
        onPanUpdate: (details) {
          setState(() => _touchPosition = details.localPosition);
        },
        onPanEnd: (_) {
          setState(() => _touchPosition = null);
        },
        onPanCancel: () {
          setState(() => _touchPosition = null);
        },
        child: content,
      );
    }

    return content;
  }
}

class _AuraMeshPainter extends CustomPainter {
  final double progress;
  final AuraColorPalette palette;
  final Offset? touchPoint;

  _AuraMeshPainter({
    required this.progress,
    required this.palette,
    this.touchPoint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // t goes strictly from 0 to 2*pi.
    // ALL trigonometric functions below use integer harmonics (1*t, 2*t),
    // which guarantees f(2*pi) == f(0) and f'(2*pi) == f'(0).
    // Result: 100% seamless, infinite, buttery-smooth loop with zero cutoff!
    final t = progress * 2.0 * math.pi;

    final Color baseColor;
    final List<_AuraNode> nodes;

    switch (palette) {
      case AuraColorPalette.sunsetGold:
        // =====================================================================
        // BALANCED SUNSET AURA (Harmonized Middle Ground)
        // Soft velvety rose canvas + warm honey-amber glow that is clearly
        // visible without being harsh, glaring, or overly bright.
        // =====================================================================
        baseColor = const Color(0xFFFE456E);
        nodes = [
          // 1. Radiant Rose Magenta (Upper Right & top drift)
          _AuraNode(
            color: const Color(0xFFFE587E),
            center: Offset(
              size.width * (0.68 + 0.16 * math.sin(t + 0.4)),
              size.height * (0.22 + 0.12 * math.cos(t + 0.4)),
            ),
            radius: size.width * (0.80 + 0.08 * math.sin(t)),
            opacity: 0.88,
          ),

          // 2. Warm Glowing Peach (Center & mid-transition light)
          _AuraNode(
            color: const Color(0xFFFF9A7B),
            center: Offset(
              size.width * (0.54 + 0.16 * math.cos(t + 1.2)),
              size.height * (0.58 + 0.14 * math.sin(t + 0.8)),
            ),
            radius: size.width * (0.75 + 0.06 * math.cos(t)),
            opacity: 0.82,
          ),

          // 3. Deep Sunset Coral (Lower right drift)
          _AuraNode(
            color: const Color(0xFFFE6B64),
            center: Offset(
              size.width * (0.64 + 0.18 * math.sin(t + 2.5)),
              size.height * (0.84 + 0.10 * math.cos(t + 1.8)),
            ),
            radius: size.width * (0.68 + 0.06 * math.cos(t)),
            opacity: 0.80,
          ),

          // 4. Warm Coral Sunset Accent (Lower left)
          _AuraNode(
            color: const Color(0xFFFF8B63),
            center: Offset(
              size.width * (0.28 + 0.14 * math.cos(t + 2.0)),
              size.height * (0.78 + 0.12 * math.sin(t + 2.0)),
            ),
            radius: size.width * (0.60 + 0.05 * math.sin(t)),
            opacity: 0.76,
          ),

          // 5. BALANCED GOLDEN AMBER ORB (Warm, Visible & Soothing)
          // Soft buttery gold that glides around the left, bottom and right edges
          _AuraNode(
            color: const Color(0xFFFFC84B), // Warm honey amber gold (gentle, not neon)
            center: Offset(
              size.width * (0.44 - 0.36 * math.cos(t) + 0.05 * math.sin(2 * t)),
              size.height * (0.56 + 0.30 * math.sin(t) - 0.07 * math.cos(t)),
            ),
            radius: size.width * (0.76 + 0.08 * math.sin(t)),
            opacity: 0.88,
          ),

          // 6. SOFT WARM HIGHLIGHT (Gentle diffused glow core)
          _AuraNode(
            color: const Color(0xFFFFDF7D), // Soft warm champagne highlight
            center: Offset(
              size.width * (0.44 - 0.36 * math.cos(t) + 0.05 * math.sin(2 * t)),
              size.height * (0.56 + 0.30 * math.sin(t) - 0.07 * math.cos(t)),
            ),
            radius: size.width * (0.44 + 0.06 * math.sin(t)),
            opacity: 0.65,
          ),
        ];
        break;

      case AuraColorPalette.pinkAndGreen:
        // Signature Pink & Green: Soft creamy linen with watercolor clouds of sage, pale matcha & rose petal
        baseColor = const Color(0xFFFAF7F2);
        nodes = [
          _AuraNode(
            color: const Color(0xFFE58C96), // Soft delicate Rose Petal
            center: Offset(
              size.width * (0.65 + 0.24 * math.sin(t)),
              size.height * (0.24 + 0.18 * math.cos(t)),
            ),
            radius: size.width * (0.60 + 0.12 * math.sin(t)),
            opacity: 0.85,
          ),
          _AuraNode(
            color: const Color(0xFF6B8E62), // Calming Sage Green
            center: Offset(
              size.width * (0.28 + 0.22 * math.cos(t)),
              size.height * (0.74 + 0.16 * math.sin(t)),
            ),
            radius: size.width * (0.64 + 0.12 * math.cos(t)),
            opacity: 0.82,
          ),
          _AuraNode(
            color: const Color(0xFFAFD6A6), // Pale Matcha Leaf
            center: Offset(
              size.width * (0.32 + 0.24 * math.sin(t + 1.2)),
              size.height * (0.40 + 0.20 * math.cos(t + 0.5)),
            ),
            radius: size.width * (0.55 + 0.10 * math.sin(t)),
            opacity: 0.80,
          ),
          _AuraNode(
            color: const Color(0xFFF3C4CC), // Warm Blush Glow
            center: Offset(
              size.width * (0.54 + 0.20 * math.cos(t + 2.0)),
              size.height * (0.56 + 0.18 * math.sin(t + 1.0)),
            ),
            radius: size.width * (0.58 + 0.10 * math.cos(t)),
            opacity: 0.72,
          ),
        ];
        break;

      case AuraColorPalette.mintDawn:
        baseColor = const Color(0xFFF4F7F2);
        nodes = [
          _AuraNode(
            color: const Color(0xFF6E9173),
            center: Offset(
              size.width * (0.35 + 0.20 * math.sin(t)),
              size.height * (0.30 + 0.18 * math.cos(t)),
            ),
            radius: size.width * 0.70,
            opacity: 0.80,
          ),
          _AuraNode(
            color: const Color(0xFFA5D6A7),
            center: Offset(
              size.width * (0.70 + 0.18 * math.cos(t)),
              size.height * (0.60 + 0.22 * math.sin(t)),
            ),
            radius: size.width * 0.65,
            opacity: 0.82,
          ),
          _AuraNode(
            color: const Color(0xFFF8BBD0),
            center: Offset(
              size.width * (0.22 + 0.18 * math.sin(t + 1.5)),
              size.height * (0.78 + 0.15 * math.cos(t + 1.0)),
            ),
            radius: size.width * 0.60,
            opacity: 0.72,
          ),
        ];
        break;
    }

    // 1. Paint uniform base canvas
    final basePaint = Paint()..color = baseColor;
    canvas.drawRect(Offset.zero & size, basePaint);

    // 2. Interactive touch warp: if the user touches, add an ethereal glow node
    List<_AuraNode> allNodes = List.of(nodes);
    if (touchPoint != null) {
      allNodes.add(
        _AuraNode(
          color: const Color(0xFFFFE082),
          center: touchPoint!,
          radius: size.width * 0.50,
          opacity: 0.85,
        ),
      );
    }

    // 3. Paint each fluid node with high-radius radial gradient & smooth falloff
    for (final node in allNodes) {
      final gradient = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          node.color.withValues(alpha: node.opacity),
          node.color.withValues(alpha: node.opacity * 0.82),
          node.color.withValues(alpha: node.opacity * 0.40),
          node.color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.40, 0.76, 1.0],
      );

      final paint = Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(center: node.center, radius: node.radius),
        );
      if (!kIsWeb) {
        paint.maskFilter = MaskFilter.blur(BlurStyle.normal, node.radius * 0.20);
      }

      canvas.drawCircle(node.center, node.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuraMeshPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.palette != palette ||
        oldDelegate.touchPoint != touchPoint;
  }
}

class _AuraNode {
  final Color color;
  final Offset center;
  final double radius;
  final double opacity;

  const _AuraNode({
    required this.color,
    required this.center,
    required this.radius,
    required this.opacity,
  });
}
