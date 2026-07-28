import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_radius.dart';
import '../tokens/pd_spacing.dart';
import '../tokens/pd_typography.dart';

enum PDStatusType {
  success,
  warning,
  error,
  info,
  neutral,
}

class PDStatusChip extends StatelessWidget {
  const PDStatusChip({
    super.key,
    required this.label,
    this.type = PDStatusType.neutral,
    this.icon,
  });

  final String label;
  final PDStatusType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color textColor = _textColor();
    final Color backgroundColor = _backgroundColor();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PDSpacing.sm,
        vertical: PDSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: PDRadius.radiusPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: textColor,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: PDTypography.textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Color _textColor() {
    return switch (type) {
      PDStatusType.success => PDColors.success,
      PDStatusType.warning => PDColors.warning,
      PDStatusType.error => PDColors.error,
      PDStatusType.info => PDColors.info,
      PDStatusType.neutral => PDColors.textSecondary,
    };
  }

  Color _backgroundColor() {
    return switch (type) {
      PDStatusType.success => PDColors.successLight,
      PDStatusType.warning => PDColors.warningLight,
      PDStatusType.error => PDColors.errorLight,
      PDStatusType.info => PDColors.infoLight,
      PDStatusType.neutral => PDColors.surfaceSoft,
    };
  }
}