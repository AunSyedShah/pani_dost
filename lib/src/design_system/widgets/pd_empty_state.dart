import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_spacing.dart';
import 'pd_button.dart';
import 'pd_card.dart';

class PDEmptyState extends StatelessWidget {
  const PDEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onButtonPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: PDCard(
        showShadow: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 58,
              color: PDColors.textMuted,
            ),
            const SizedBox(height: PDSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: PDSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: PDColors.textSecondary,
              ),
            ),
            if (buttonLabel != null && onButtonPressed != null) ...[
              const SizedBox(height: PDSpacing.lg),
              PDButton(
                label: buttonLabel!,
                fullWidth: false,
                icon: const Icon(Icons.add_rounded, size: 20),
                onPressed: onButtonPressed,
              ),
            ],
          ],
        ),
      ),
    );
  }
}