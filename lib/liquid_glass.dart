import 'dart:ui';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// iOS 27-inspired Liquid Glass surface with backdrop blur, directional
/// specular rim refraction, and translucent inner lens sheen.
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final BorderRadiusGeometry? customBorderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color tintColor;
  final double tintOpacity;
  final bool darkStyle;
  final List<BoxShadow>? shadows;
  final double rimWidth;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.customBorderRadius,
    this.blurSigma = 26,
    this.padding,
    this.tintColor = Colors.white,
    this.tintOpacity = 0.58,
    this.darkStyle = false,
    this.shadows,
    this.rimWidth = 1.25,
  });

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final resolvedRadius =
        (customBorderRadius ?? BorderRadius.circular(borderRadius))
            .resolve(textDirection);

    final effectiveShadows = shadows ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: darkStyle ? 0.22 : 0.09),
            blurRadius: 24,
            spreadRadius: -2,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: darkStyle ? 0.08 : 0.48),
            blurRadius: 1,
            spreadRadius: 0,
            offset: const Offset(0, -0.5),
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        boxShadow: effectiveShadows,
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: CustomPaint(
            foregroundPainter: _LiquidGlassRimPainter(
              borderRadius: resolvedRadius,
              darkStyle: darkStyle,
              rimWidth: rimWidth,
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: resolvedRadius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: darkStyle
                      ? [
                          Colors.white.withValues(alpha: 0.24),
                          tintColor.withValues(alpha: tintOpacity),
                          Color.lerp(tintColor, Colors.black, 0.22)!
                              .withValues(alpha: (tintOpacity + 0.06).clamp(0.0, 1.0)),
                        ]
                      : [
                          Colors.white.withValues(
                            alpha: (tintOpacity + 0.24).clamp(0.0, 1.0),
                          ),
                          tintColor.withValues(alpha: tintOpacity),
                          Colors.white.withValues(
                            alpha: (tintOpacity - 0.12).clamp(0.0, 1.0),
                          ),
                        ],
                  stops: const [0.0, 0.50, 1.0],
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

/// Draws a directional specular highlight border mimicking iOS 27 Liquid Glass
/// edge refraction (bright top-left glint, cool prismatic bottom-right rim).
class _LiquidGlassRimPainter extends CustomPainter {
  final BorderRadius borderRadius;
  final bool darkStyle;
  final double rimWidth;

  const _LiquidGlassRimPainter({
    required this.borderRadius,
    required this.darkStyle,
    required this.rimWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect.deflate(rimWidth * 0.5));

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = rimWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: darkStyle
            ? [
                Colors.white.withValues(alpha: 0.62),
                Colors.white.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.34),
              ]
            : [
                Colors.white.withValues(alpha: 0.96),
                Colors.white.withValues(alpha: 0.36),
                const Color(0xFFBED8FF).withValues(alpha: 0.48),
                Colors.white.withValues(alpha: 0.88),
              ],
        stops: darkStyle ? const [0.0, 0.5, 1.0] : const [0.0, 0.38, 0.72, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.darkStyle != darkStyle ||
        oldDelegate.rimWidth != rimWidth;
  }
}

/// Interactive Liquid Glass capsule button with tactile press scaling and
/// light haptic feedback.
class LiquidGlassButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Color tintColor;
  final double tintOpacity;
  final double blurSigma;
  final bool darkStyle;
  final List<BoxShadow>? shadows;

  const LiquidGlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.borderRadius = 999,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    this.tintColor = Colors.white,
    this.tintOpacity = 0.68,
    this.blurSigma = 24,
    this.darkStyle = false,
    this.shadows,
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.lightImpact();
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: LiquidGlassSurface(
          borderRadius: widget.borderRadius,
          blurSigma: widget.blurSigma,
          padding: widget.padding,
          tintColor: widget.tintColor,
          tintOpacity: widget.tintOpacity,
          darkStyle: widget.darkStyle,
          shadows: widget.shadows,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Fixed-size circular Liquid Glass toolbar button for search, back, close,
/// bookmark, and account actions.
class LiquidGlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final double size;
  final double iconSize;
  final Color iconColor;
  final Color tintColor;
  final double tintOpacity;
  final bool darkStyle;
  final String? tooltip;

  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 42,
    this.iconSize = 20,
    this.iconColor = const Color(0xFF1C1C1E),
    this.tintColor = Colors.white,
    this.tintOpacity = 0.74,
    this.darkStyle = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = LiquidGlassButton(
      borderRadius: 999,
      padding: EdgeInsets.zero,
      tintColor: tintColor,
      tintOpacity: tintOpacity,
      darkStyle: darkStyle,
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: darkStyle ? 0.22 : 0.08),
          blurRadius: 16,
          offset: const Offset(0, 5),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: darkStyle ? 0.08 : 0.55),
          blurRadius: 1,
          offset: const Offset(0, -0.5),
        ),
      ],
      onPressed: onPressed,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Icon(icon, size: iconSize, color: iconColor),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(
      message: tooltip!,
      child: button,
    );
  }
}

/// Liquid Glass segmented pill bar supporting both full-width equal segments
/// (Screen 6: Historija | Zabilježeno) and horizontally scrollable category
/// chips (Screen 1: Sve, Historija, Priroda, Kultura, Avantura).
class LiquidGlassSegmentedControl extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool fullWidth;

  const LiquidGlassSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    if (fullWidth) {
      return LiquidGlassSurface(
        borderRadius: 999,
        blurSigma: 20,
        tintColor: const Color(0xFFEEEEF3),
        tintOpacity: 0.84,
        padding: const EdgeInsets.all(4),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        child: SizedBox(
          height: 36,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final segmentWidth = constraints.maxWidth / labels.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    left: selectedIndex * segmentWidth,
                    top: 0,
                    bottom: 0,
                    width: segmentWidth,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.95),
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(labels.length, (index) {
                      final isSelected = index == selectedIndex;
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onChanged(index);
                          },
                          child: Center(
                            child: Text(
                              labels[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight:
                                    isSelected ? FontWeight.w600 : FontWeight.w500,
                                color: const Color(0xFF1C1C1E),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      );
    }

    return LiquidGlassSurface(
      borderRadius: 999,
      blurSigma: 20,
      tintColor: const Color(0xFFF0F0F5),
      tintOpacity: 0.82,
      padding: const EdgeInsets.all(4),
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: List.generate(labels.length, (index) {
            final isSelected = index == selectedIndex;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  border: isSelected
                      ? Border.all(
                          color: Colors.white.withValues(alpha: 0.95),
                          width: 0.8,
                        )
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  labels[index],
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: const Color(0xFF1C1C1E),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Floating iOS 27 Liquid Glass bottom tab capsule matching the reference
/// screens (`Otkrij`, `Mapa`, `Historija`).
class LiquidGlassTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const LiquidGlassTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color _iosBlue = Color(0xFF007AFF);
  static const Color _iosLabel = Color(0xFF1C1C1E);

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome,
        label: 'Otkrij',
      ),
      (
        icon: CupertinoIcons.map,
        activeIcon: CupertinoIcons.map_fill,
        label: 'Mapa',
      ),
      (
        icon: CupertinoIcons.clock,
        activeIcon: CupertinoIcons.clock_fill,
        label: 'Historija',
      ),
    ];

    return LiquidGlassSurface(
      borderRadius: 38,
      blurSigma: 28,
      tintColor: Colors.white,
      tintOpacity: 0.54,
      padding: const EdgeInsets.all(5),
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 28,
          spreadRadius: -4,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.55),
          blurRadius: 1,
          offset: const Offset(0, -0.5),
        ),
      ],
      child: SizedBox(
        height: 58,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = constraints.maxWidth / items.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  left: currentIndex * tabWidth,
                  top: 0,
                  bottom: 0,
                  width: tabWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.82),
                          const Color(0xFFEAF2FF).withValues(alpha: 0.56),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.88),
                        width: 0.9,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _iosBlue.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: List.generate(items.length, (index) {
                    final isActive = index == currentIndex;
                    final color = isActive ? _iosBlue : _iosLabel;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(index);
                        },
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedScale(
                                scale: isActive ? 1.07 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                child: Icon(
                                  isActive
                                      ? items[index].activeIcon
                                      : items[index].icon,
                                  color: color,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                items[index].label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isActive
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
