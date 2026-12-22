import 'dart:ui';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'platform_ios_check.dart';

/// True only on physical iOS devices & iOS Simulators (false on Web, Windows,
/// and non-iOS tests), enabling authentic Apple UIKit Liquid Glass views.
bool get useNativeAppleLiquidGlass => !kIsWeb && isRealIosDevice;

/// Native Apple iOS 26+ `UIGlassEffect` surface via `UiKitView`, with a clean
/// translucent Flutter fallback on Web/Windows/tests.
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final BorderRadiusGeometry? customBorderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color tintColor;
  final double tintOpacity;
  final bool darkStyle;
  final bool clearStyle;
  final bool isInteractive;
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
    this.clearStyle = false,
    this.isInteractive = false,
    this.shadows,
    this.rimWidth = 1.25,
  });

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final resolvedRadius =
        (customBorderRadius ?? BorderRadius.circular(borderRadius))
            .resolve(textDirection);

    if (useNativeAppleLiquidGlass) {
      final isCapsule = customBorderRadius == null && borderRadius >= 100;
      final topOnly = customBorderRadius != null &&
          resolvedRadius.topLeft.x > 0 &&
          resolvedRadius.bottomLeft.x == 0 &&
          resolvedRadius.bottomRight.x == 0;
      final effectiveRadius = topOnly ? resolvedRadius.topLeft.x : borderRadius;

      final tintArg = clearStyle || (tintColor == Colors.white && !darkStyle)
          ? null
          : tintColor.withValues(alpha: tintOpacity.clamp(0.0, 0.45)).toARGB32();

      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: UiKitView(
                viewType: 'travelapp/native_glass_surface',
                creationParamsCodec: const StandardMessageCodec(),
                creationParams: <String, Object?>{
                  'style': clearStyle ? 'clear' : 'regular',
                  'isInteractive': isInteractive,
                  'isCapsule': isCapsule,
                  'topOnly': topOnly,
                  'cornerRadius': effectiveRadius,
                  'tintArgb': tintArg,
                },
              ),
            ),
          ),
          Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
        ],
      );
    }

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
                          Color.lerp(tintColor, Colors.black, 0.22)!.withValues(
                            alpha: (tintOpacity + 0.06).clamp(0.0, 1.0),
                          ),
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

/// Interactive native Apple `UIButton.Configuration.glass()` / `.prominentGlass()`
/// capsule button on iOS, with a responsive Flutter fallback elsewhere.
class LiquidGlassButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget? child;
  final String? label;
  final String? sfSymbol;
  final bool prominent;
  final double? width;
  final double height;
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
    this.child,
    this.label,
    this.sfSymbol,
    this.prominent = false,
    this.width,
    this.height = 50,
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
    if (useNativeAppleLiquidGlass &&
        (widget.label != null || widget.sfSymbol != null)) {
      return SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height,
        child: _NativeGlassButton(
          title: widget.label,
          sfSymbol: widget.sfSymbol,
          iconSize: 16,
          prominent: widget.prominent,
          tintColor: widget.prominent ? widget.tintColor : null,
          foregroundColor:
              widget.prominent ? Colors.white : const Color(0xFF1C1C1E),
          onPressed: widget.onPressed,
        ),
      );
    }

    final content = widget.child ??
        Text(
          widget.label ?? '',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            color: widget.darkStyle ? Colors.white : const Color(0xFF1C1C1E),
          ),
        );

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
          isInteractive: true,
          shadows: widget.shadows,
          child: content,
        ),
      ),
    );
  }
}

/// Fixed-size circular native Apple Liquid Glass icon button.
class LiquidGlassIconButton extends StatelessWidget {
  final IconData icon;
  final String? sfSymbol;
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
    this.sfSymbol,
    required this.onPressed,
    this.size = 42,
    this.iconSize = 20,
    this.iconColor = const Color(0xFF1C1C1E),
    this.tintColor = Colors.white,
    this.tintOpacity = 0.74,
    this.darkStyle = false,
    this.tooltip,
  });

  String _inferSfSymbol() {
    if (sfSymbol != null) return sfSymbol!;
    if (icon == CupertinoIcons.search) return 'magnifyingglass';
    if (icon == CupertinoIcons.xmark) return 'xmark';
    if (icon == CupertinoIcons.chevron_back) return 'chevron.left';
    if (icon == CupertinoIcons.info) return 'info';
    if (icon == CupertinoIcons.bookmark_fill) return 'bookmark.fill';
    if (icon == CupertinoIcons.bookmark) return 'bookmark';
    if (icon == CupertinoIcons.person_crop_circle) return 'person.crop.circle';
    return 'circle';
  }

  @override
  Widget build(BuildContext context) {
    final Widget button;
    if (useNativeAppleLiquidGlass) {
      button = SizedBox(
        width: size,
        height: size,
        child: _NativeGlassButton(
          sfSymbol: _inferSfSymbol(),
          iconSize: iconSize - 2,
          prominent: false,
          tintColor: darkStyle
              ? tintColor.withValues(alpha: tintOpacity.clamp(0.0, 0.55))
              : null,
          foregroundColor: iconColor,
          onPressed: onPressed,
        ),
      );
    } else {
      button = LiquidGlassButton(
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
    }

    if (tooltip == null) return button;
    return Tooltip(
      message: tooltip!,
      child: button,
    );
  }
}

class _NativeGlassButton extends StatefulWidget {
  final String? title;
  final String? sfSymbol;
  final double iconSize;
  final bool prominent;
  final Color? tintColor;
  final Color? foregroundColor;
  final VoidCallback onPressed;

  const _NativeGlassButton({
    this.title,
    this.sfSymbol,
    required this.iconSize,
    required this.prominent,
    this.tintColor,
    this.foregroundColor,
    required this.onPressed,
  });

  @override
  State<_NativeGlassButton> createState() => _NativeGlassButtonState();
}

class _NativeGlassButtonState extends State<_NativeGlassButton> {
  MethodChannel? _channel;

  Map<String, Object?> _buildParams() => <String, Object?>{
        'title': widget.title,
        'sfSymbol': widget.sfSymbol,
        'iconSize': widget.iconSize,
        'prominent': widget.prominent,
        'tintArgb': widget.tintColor?.toARGB32(),
        'foregroundArgb': widget.foregroundColor?.toARGB32(),
      };

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('travelapp/native_glass_button_$viewId');
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onPressed') {
        widget.onPressed();
      }
    });
    _channel = channel;
  }

  @override
  void didUpdateWidget(covariant _NativeGlassButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title ||
        oldWidget.sfSymbol != widget.sfSymbol ||
        oldWidget.iconSize != widget.iconSize ||
        oldWidget.prominent != widget.prominent ||
        oldWidget.tintColor != widget.tintColor ||
        oldWidget.foregroundColor != widget.foregroundColor) {
      _channel?.invokeMethod<void>('update', _buildParams());
    }
  }

  @override
  Widget build(BuildContext context) {
    return UiKitView(
      viewType: 'travelapp/native_glass_button',
      creationParamsCodec: const StandardMessageCodec(),
      creationParams: _buildParams(),
      onPlatformViewCreated: _onPlatformViewCreated,
    );
  }
}

/// Native Apple iOS 26+ `UISegmentedControl` (sliding Liquid Glass capsule)
/// on iOS, with a matching Flutter animated pill bar fallback elsewhere.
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
    if (useNativeAppleLiquidGlass) {
      return SizedBox(
        height: 36,
        width: double.infinity,
        child: _NativeSegmentedControl(
          labels: labels,
          selectedIndex: selectedIndex,
          apportionsByContent: !fullWidth,
          onChanged: onChanged,
        ),
      );
    }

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

class _NativeSegmentedControl extends StatefulWidget {
  final List<String> labels;
  final int selectedIndex;
  final bool apportionsByContent;
  final ValueChanged<int> onChanged;

  const _NativeSegmentedControl({
    required this.labels,
    required this.selectedIndex,
    required this.apportionsByContent,
    required this.onChanged,
  });

  @override
  State<_NativeSegmentedControl> createState() =>
      _NativeSegmentedControlState();
}

class _NativeSegmentedControlState extends State<_NativeSegmentedControl> {
  MethodChannel? _channel;

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('travelapp/native_segmented_control_$viewId');
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onValueChanged') {
        final index = call.arguments as int?;
        if (index != null) {
          widget.onChanged(index);
        }
      }
    });
    _channel = channel;
  }

  @override
  void didUpdateWidget(covariant _NativeSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _channel?.invokeMethod<void>('setSelectedIndex', widget.selectedIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UiKitView(
      viewType: 'travelapp/native_segmented_control',
      creationParamsCodec: const StandardMessageCodec(),
      creationParams: <String, Object?>{
        'labels': widget.labels,
        'selectedIndex': widget.selectedIndex,
        'apportionsByContent': widget.apportionsByContent,
      },
      onPlatformViewCreated: _onPlatformViewCreated,
    );
  }
}

/// Native Apple iOS 26+ floating Liquid Glass `UITabBar` on iOS, with a
/// Flutter glass capsule fallback on Web/Windows/tests.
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
    if (useNativeAppleLiquidGlass) {
      return SizedBox(
        height: 74,
        width: double.infinity,
        child: _NativeTabBar(
          currentIndex: currentIndex,
          onTap: onTap,
        ),
      );
    }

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

class _NativeTabBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _NativeTabBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<_NativeTabBar> createState() => _NativeTabBarState();
}

class _NativeTabBarState extends State<_NativeTabBar> {
  MethodChannel? _channel;

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('travelapp/native_tab_bar_$viewId');
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onTabSelected') {
        final index = call.arguments as int?;
        if (index != null) {
          widget.onTap(index);
        }
      }
    });
    _channel = channel;
  }

  @override
  void didUpdateWidget(covariant _NativeTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _channel?.invokeMethod<void>('setSelectedIndex', widget.currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UiKitView(
      viewType: 'travelapp/native_tab_bar',
      creationParamsCodec: const StandardMessageCodec(),
      creationParams: <String, Object?>{
        'selectedIndex': widget.currentIndex,
        'items': const [
          {
            'title': 'Otkrij',
            'sfSymbol': 'sparkles',
            'selectedSfSymbol': 'sparkles',
          },
          {
            'title': 'Mapa',
            'sfSymbol': 'map',
            'selectedSfSymbol': 'map.fill',
          },
          {
            'title': 'Historija',
            'sfSymbol': 'clock.arrow.circlepath',
            'selectedSfSymbol': 'clock.arrow.circlepath',
          },
        ],
      },
      onPlatformViewCreated: _onPlatformViewCreated,
    );
  }
}
