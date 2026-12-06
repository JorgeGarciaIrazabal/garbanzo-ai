import 'package:flutter/material.dart';

import 'package:garbanzo_ai/features/topics/models/active_context.dart';
import 'package:garbanzo_ai/features/topics/models/topic_node.dart';

class TopicStatusPill extends StatelessWidget {
  const TopicStatusPill({super.key, required this.status, this.parentLabel});

  final TopicContextStatus status;
  final String? parentLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isPreparing = status == TopicContextStatus.preparing;

    final isUuid =
        parentLabel != null &&
        parentLabel!.contains('-') &&
        parentLabel!.length >= 32;
    final displayDomain = isUuid ? null : parentLabel;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isPreparing
                ? cs.tertiaryContainer.withValues(alpha: 0.5)
                : cs.secondaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPreparing
                  ? cs.tertiary.withValues(alpha: 0.3)
                  : cs.secondary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isPreparing)
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.4, end: 1.0),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeInOut,
                  builder: (context, anim, child) => Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.tertiary.withValues(alpha: anim),
                      boxShadow: [
                        BoxShadow(
                          color: cs.tertiary.withValues(alpha: anim * 0.6),
                          blurRadius: 4 + anim * 4,
                          spreadRadius: anim,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green.shade600,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.shade600.withValues(alpha: 0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 7),
              Text(
                isPreparing ? 'Preparing context...' : 'Context ready',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isPreparing
                      ? cs.onTertiaryContainer
                      : cs.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
        if (displayDomain != null && displayDomain.isNotEmpty) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Domain: $displayDomain',
              style: theme.textTheme.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class ContextPillBadge extends StatelessWidget {
  const ContextPillBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: accentColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class ContextItemTile extends StatelessWidget {
  const ContextItemTile({super.key, required this.item});

  final ActiveContextItem item;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPinned = item.state == ActiveContextItemState.pinned;
    return _ContextFactTile(
      icon: isPinned ? Icons.push_pin_rounded : Icons.auto_awesome_rounded,
      iconColor: isPinned ? Colors.purple.shade400 : cs.primary,
      text: item.highLevelSentence,
      badgeLabel:
          item.categoryLabel ?? (isPinned ? 'Pinned Fact' : 'Active Context'),
      badgeBackground: (isPinned ? Colors.purple : cs.primary).withValues(
        alpha: 0.1,
      ),
      badgeForeground: isPinned ? Colors.purple.shade700 : cs.primary,
    );
  }
}

class ContextSentenceTile extends StatelessWidget {
  const ContextSentenceTile({super.key, required this.sentence});

  final String sentence;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return _ContextFactTile(
      icon: Icons.check_circle_outline_rounded,
      iconColor: cs.primary,
      text: sentence,
      badgeLabel: 'Topic Knowledge',
      badgeBackground: cs.primary.withValues(alpha: 0.1),
      badgeForeground: cs.primary,
    );
  }
}

class _ContextFactTile extends StatelessWidget {
  const _ContextFactTile({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.badgeLabel,
    required this.badgeBackground,
    required this.badgeForeground,
  });

  final IconData icon;
  final Color iconColor;
  final String text;
  final String badgeLabel;
  final Color badgeBackground;
  final Color badgeForeground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 15, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badgeLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: badgeForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StarterPromptCard extends StatelessWidget {
  const StarterPromptCard({
    super.key,
    required this.prompt,
    required this.onTap,
  });

  final String prompt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(
              alpha: isDark ? 0.35 : 0.45,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.4),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 15, color: cs.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  prompt,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: cs.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
