import 'dart:ui';
import 'package:flutter/material.dart';

/// iOS 26-inspired Liquid Glass surface with backdrop blur, specular rim
/// highlight, and translucent inner lens sheen.
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color tintColor;
  final double tintOpacity;
  final bool darkStyle;
  final List<BoxShadow>? shadows;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.blurSigma = 26,
    this.padding,
    this.tintColor = Colors.white,
    this.tintOpacity = 0.58,
    this.darkStyle = false,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final effectiveShadows = shadows ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: darkStyle ? 0.24 : 0.10),
            blurRadius: 24,
            spreadRadius: -2,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: darkStyle ? 0.08 : 0.45),
            blurRadius: 1,
            spreadRadius: 0,
            offset: const Offset(0, -0.5),
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: effectiveShadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: CustomPaint(
            foregroundPainter: _LiquidGlassRimPainter(
              borderRadius: borderRadius,
              darkStyle: darkStyle,
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: darkStyle
                      ? [
                          Colors.white.withValues(alpha: 0.22),
                          tintColor.withValues(alpha: tintOpacity),
                          Colors.black.withValues(alpha: 0.28),
                        ]
                      : [
                          Colors.white.withValues(alpha: (tintOpacity + 0.24).clamp(0.0, 1.0)),
                          tintColor.withValues(alpha: tintOpacity),
                          Colors.white.withValues(alpha: (tintOpacity - 0.14).clamp(0.0, 1.0)),
                        ],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws a directional specular highlight border mimicking iOS 26 Liquid Glass
/// edge refraction (bright top-left glint, soft bottom-right reflection).
class _LiquidGlassRimPainter extends CustomPainter {
  final double borderRadius;
  final bool darkStyle;

  const _LiquidGlassRimPainter({
    required this.borderRadius,
    required this.darkStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.6),
      Radius.circular(borderRadius),
    );

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: darkStyle
            ? [
                Colors.white.withValues(alpha: 0.65),
                Colors.white.withValues(alpha: 0.12),
                Colors.white.withValues(alpha: 0.35),
              ]
            : [
                Colors.white.withValues(alpha: 0.95),
                Colors.white.withValues(alpha: 0.30),
                const Color(0xFFB8D4FF).withValues(alpha: 0.45),
                Colors.white.withValues(alpha: 0.85),
              ],
        stops: darkStyle ? const [0.0, 0.5, 1.0] : const [0.0, 0.4, 0.72, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.darkStyle != darkStyle;
  }
}

/// Interactive Liquid Glass capsule button with subtle press scaling.
class LiquidGlassButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Color tintColor;
  final double tintOpacity;
  final bool darkStyle;

  const LiquidGlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.borderRadius = 999,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    this.tintColor = Colors.white,
    this.tintOpacity = 0.62,
    this.darkStyle = false,
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: LiquidGlassSurface(
          borderRadius: widget.borderRadius,
          padding: widget.padding,
          tintColor: widget.tintColor,
          tintOpacity: widget.tintOpacity,
          darkStyle: widget.darkStyle,
          child: widget.child,
        ),
      ),
    );
  }
}
