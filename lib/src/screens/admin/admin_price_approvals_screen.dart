import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../state/pd_app_scope.dart';

class AdminPriceApprovalsScreen extends StatelessWidget {
  const AdminPriceApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final pending = appState.pendingPriceSuggestions;

    if (pending.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: PDColors.success,
              size: 64,
            ),
            SizedBox(height: PDSpacing.md),
            Text(
              'No pending price suggestions',
              style: TextStyle(
                fontSize: 16,
                color: PDColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(PDSpacing.lg),
      itemCount: pending.length,
      separatorBuilder: (_, __) => const SizedBox(height: PDSpacing.md),
      itemBuilder: (context, index) {
        final package = pending[index];

        return PDCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: PDColors.warningLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.pending_actions_rounded,
                      color: PDColors.warning,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          package.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          package.capacityLabel,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: PDColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PDSpacing.md),
              _PriceRow(
                label: 'Current Price',
                price: package.formattedPrice,
              ),
              _PriceRow(
                label: 'Suggested Price',
                price: package.formattedSuggestedPrice,
                highlight: true,
              ),
              if (package.suggestedByDriverName != null)
                _PriceRow(
                  label: 'Suggested By',
                  price: package.suggestedByDriverName!,
                ),
              const SizedBox(height: PDSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: PDButton(
                      label: 'Approve',
                      icon: const Icon(Icons.check_rounded, size: 18),
                      onPressed: () async {
                        final state = PDAppScope.read(context);

                        await state.approvePriceSuggestion(package.id);
                      },
                    ),
                  ),
                  const SizedBox(width: PDSpacing.sm),
                  Expanded(
                    child: PDButton(
                      label: 'Reject',
                      variant: PDButtonVariant.outline,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () async {
                        final state = PDAppScope.read(context);

                        await state.rejectPriceSuggestion(package.id);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.price,
    this.highlight = false,
  });

  final String label;
  final String price;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PDSpacing.xs),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: PDColors.textSecondary),
          ),
          const Spacer(),
          Text(
            price,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: highlight ? PDColors.success : PDColors.textPrimary,
                  fontWeight: highlight ? FontWeight.w900 : FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
