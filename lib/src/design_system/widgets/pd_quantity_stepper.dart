import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_radius.dart';
import '../tokens/pd_spacing.dart';
import '../tokens/pd_typography.dart';

class PDQuantityStepper extends StatelessWidget {
  const PDQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PDSpacing.xs),
      decoration: BoxDecoration(
        color: PDColors.surfaceSoft,
        borderRadius: PDRadius.radiusPill,
        border: Border.all(color: PDColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove_rounded,
            onTap: value > min ? () => onChanged(value - 1) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PDSpacing.md),
            child: Text(
              value.toString(),
              style: PDTypography.textTheme.titleMedium,
            ),
          ),
          _StepperButton(
            icon: Icons.add_rounded,
            onTap: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool disabled = onTap == null;

    return InkWell(
      onTap: onTap,
      borderRadius: PDRadius.radiusPill,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: disabled ? PDColors.border : PDColors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: disabled ? PDColors.textMuted : PDColors.primary,
        ),
      ),
    );
  }
}