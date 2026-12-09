import 'package:flutter/material.dart';

enum SkeletonLayout { dashboard, insights, settings }

/// A single animation for an entire skeleton, not one ticker per placeholder.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({required this.layout, super.key});

  final SkeletonLayout layout;

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        TickerMode.of(context) && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget block(double height, {double? width}) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
    final content = ListView(
      padding: const EdgeInsets.all(24),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        block(24, width: 132),
        const SizedBox(height: 14),
        block(34, width: 238),
        const SizedBox(height: 12),
        block(16, width: 190),
        const SizedBox(height: 24),
        if (widget.layout != SkeletonLayout.settings) ...[
          block(widget.layout == SkeletonLayout.dashboard ? 144 : 210),
          const SizedBox(height: 20),
        ],
        for (var i = 0; i < 4; i++) ...[
          block(widget.layout == SkeletonLayout.settings ? 96 : 64),
          const SizedBox(height: 12),
        ],
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      label:
          Localizations.localeOf(context).languageCode == 'ar'
              ? 'جارٍ التحميل'
              : 'Loading',
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            child: content,
            builder: (context, child) {
              if (MediaQuery.disableAnimationsOf(context) ||
                  !TickerMode.of(context)) {
                return child!;
              }
              final shift = -2 + 4 * _controller.value;
              return ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback:
                    (bounds) => LinearGradient(
                      begin: Alignment(shift - 1, 0),
                      end: Alignment(shift + 1, 0),
                      colors: [
                        Colors.transparent,
                        scheme.onSurface.withValues(alpha: 0.07),
                        Colors.transparent,
                      ],
                    ).createShader(bounds),
                child: child,
              );
            },
          ),
        ),
      ),
    );
  }
}
