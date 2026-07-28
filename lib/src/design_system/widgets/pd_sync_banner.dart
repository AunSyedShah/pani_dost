import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_radius.dart';
import '../tokens/pd_spacing.dart';

class PDSyncBanner extends StatelessWidget {
  const PDSyncBanner({
    super.key,
    required this.isSyncing,
    required this.errorMessage,
    this.onRetry,
  });

  final bool isSyncing;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (!isSyncing && errorMessage == null) {
      return const SizedBox.shrink();
    }

    final bool hasError = errorMessage != null;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: PDSpacing.md),
      padding: const EdgeInsets.all(PDSpacing.md),
      decoration: BoxDecoration(
        color: hasError ? PDColors.errorLight : PDColors.infoLight,
        borderRadius: PDRadius.radiusLg,
        border: Border.all(
          color: hasError ? PDColors.error : PDColors.info,
        ),
      ),
      child: Row(
        children: [
          if (isSyncing && !hasError)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: PDColors.info,
              ),
            )
          else
            Icon(
              hasError ? Icons.error_outline_rounded : Icons.sync_rounded,
              color: hasError ? PDColors.error : PDColors.info,
              size: 20,
            ),
          const SizedBox(width: PDSpacing.sm),
          Expanded(
            child: Text(
              hasError ? errorMessage! : 'Syncing latest data from Firebase...',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: hasError ? PDColors.error : PDColors.info,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (hasError && onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}