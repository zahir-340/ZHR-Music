
import 'package:flutter/material.dart';
import '../common/bouncing_tap_widget.dart';

class SettingRow extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = trailing != null &&
            (constraints.maxWidth < 420 ||
                MediaQuery.textScalerOf(context).scale(14) > 17);

        Widget buildLeading() {
          if (leading == null) return const SizedBox.shrink();

          if (leading is Icon) {
            return Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconTheme(
                data: IconThemeData(
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                child: leading!,
              ),
            );
          }

          return leading!;
        }

        Widget buildText() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: stacked ? 4 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          );
        }

        final Widget content = Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: const BoxDecoration(
            color: Colors.transparent,
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (leading != null) ...[
                          buildLeading(),
                          const SizedBox(width: 10),
                        ],
                        Expanded(child: buildText()),
                      ],
                    ),
                    if (trailing != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: trailing!,
                      ),
                    ],
                  ],
                )
              : Row(
                  children: [
                    if (leading != null) ...[
                      buildLeading(),
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: buildText()),
                    if (trailing != null) ...[
                      const SizedBox(width: 12),
                      Flexible(child: trailing!),
                    ],
                  ],
                ),
        );

        if (onTap != null) {
          return BouncingTapWidget(
            onTap: onTap!,
            scaleFactor: 0.98,
            child: content,
          );
        }

        return content;
      },
    );
  }
}
