import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_radius.dart';
import '../tokens/pd_spacing.dart';
import '../tokens/pd_typography.dart';

enum PDButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  danger,
}

class PDButton extends StatelessWidget {
  const PDButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PDButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final PDButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final bool fullWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null || isLoading;

    final Widget child = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: isLoading
          ? const SizedBox(
        key: ValueKey('loader'),
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: PDColors.white,
        ),
      )
          : Row(
        key: const ValueKey('content'),
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: PDSpacing.xs),
          ],
          Text(label),
        ],
      ),
    );

    final Widget button = switch (variant) {
      PDButtonVariant.primary => ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: PDColors.primary,
          foregroundColor: PDColors.white,
          disabledBackgroundColor: PDColors.surfaceSoft,
          disabledForegroundColor: PDColors.textMuted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
        child: child,
      ),
      PDButtonVariant.secondary => ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: PDColors.secondary,
          foregroundColor: PDColors.white,
          disabledBackgroundColor: PDColors.surfaceSoft,
          disabledForegroundColor: PDColors.textMuted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
        child: child,
      ),
      PDButtonVariant.danger => ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: PDColors.error,
          foregroundColor: PDColors.white,
          disabledBackgroundColor: PDColors.surfaceSoft,
          disabledForegroundColor: PDColors.textMuted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
        child: child,
      ),
      PDButtonVariant.outline => OutlinedButton(
        onPressed: isDisabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: PDColors.primary,
          side: const BorderSide(color: PDColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
        child: child,
      ),
      PDButtonVariant.ghost => TextButton(
        onPressed: isDisabled ? null : onPressed,
        style: TextButton.styleFrom(
          foregroundColor: PDColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
        child: child,
      ),
    };

    if (!fullWidth) {
      return SizedBox(height: height, child: button);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth.isInfinite) {
          return SizedBox(height: height, child: button);
        }

        return SizedBox(
          width: constraints.maxWidth,
          height: height,
          child: button,
        );
      },
    );
  }
}