import 'package:flutter/material.dart';

import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

/// Tracks nesting depth inside a generated visual surface so cards nested
/// inside cards switch to subtle tonal sub-surfaces instead of stacking
/// duplicate outer borders and padding.
class VisualSurfaceScope extends InheritedWidget {
  const VisualSurfaceScope({
    super.key,
    required this.depth,
    required super.child,
  });

  final int depth;

  static int depthOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<VisualSurfaceScope>()?.depth ??
      0;

  @override
  bool updateShouldNotify(VisualSurfaceScope oldWidget) =>
      oldWidget.depth != depth;
}

/// Use the surface's available width (including nested cards), and reserve more
/// room per column when the user increases their text size.
class VisualGrid extends StatelessWidget {
  const VisualGrid({
    super.key,
    required this.children,
    this.minWidth = 240,
    this.maxColumns = 3,
  });

  final List<Widget> children;
  final double minWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (children.isEmpty) return const SizedBox.shrink();
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final columns = ((constraints.maxWidth + 12) / (minWidth * scale + 12))
          .floor()
          .clamp(1, children.length.clamp(1, maxColumns));
      final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

class VisualPanel extends StatelessWidget {
  const VisualPanel({
    super.key,
    required this.child,
    this.highlighted = false,
    this.incrementDepth = true,
  });

  final Widget child;
  final bool highlighted;
  final bool incrementDepth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final depth = VisualSurfaceScope.depthOf(context);
    final nested = depth > 0;
    final fill = highlighted
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: nested ? 0.10 : 0.07),
            nested ? scheme.surfaceContainer : scheme.surfaceContainerLow,
          )
        : (nested ? scheme.surfaceContainer : scheme.surfaceContainerLow);
    final radius = BorderRadius.circular(nested ? 12 : 16);
    final side = highlighted
        ? BorderSide(color: scheme.primary, width: 1.5)
        : nested
        ? BorderSide.none
        : BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.75));
    final content = Padding(
      padding: EdgeInsets.all(nested ? 12 : 16),
      child: SizedBox(width: double.infinity, child: child),
    );
    return Material(
      color: fill,
      shape: RoundedRectangleBorder(borderRadius: radius, side: side),
      clipBehavior: Clip.antiAlias,
      child: incrementDepth
          ? VisualSurfaceScope(depth: depth + 1, child: content)
          : content,
    );
  }
}

/// Calm shimmer placeholder displayed while a visual surface is being prepared.
class VisualSkeletonCard extends StatefulWidget {
  const VisualSkeletonCard({super.key});

  @override
  State<VisualSkeletonCard> createState() => _VisualSkeletonCardState();
}

class _VisualSkeletonCardState extends State<VisualSkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final alpha = 0.35 + 0.35 * Curves.easeInOut.transform(_pulse.value);
        final barColor = scheme.surfaceContainerHighest.withValues(
          alpha: alpha,
        );
        return VisualPanel(
          incrementDepth: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                spacing: 8,
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    size: 16,
                    color: scheme.primary.withValues(alpha: 0.85),
                  ),
                  Expanded(
                    child: Text(
                      l10n.visualPreparing,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              _SkeletonBar(widthFactor: 0.45, height: 14, color: barColor),
              _SkeletonBar(widthFactor: 0.92, height: 11, color: barColor),
              _SkeletonBar(widthFactor: 0.72, height: 11, color: barColor),
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.widthFactor,
    required this.height,
    required this.color,
  });

  final double widthFactor;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    alignment: Alignment.centerLeft,
    widthFactor: widthFactor,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: SizedBox(height: height, width: double.infinity),
    ),
  );
}
