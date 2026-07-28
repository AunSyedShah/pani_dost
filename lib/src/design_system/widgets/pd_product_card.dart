import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_spacing.dart';
import 'pd_card.dart';
import 'pd_status_chip.dart';

class PDProductCard extends StatelessWidget {
  const PDProductCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.icon,
    this.badge,
    this.isSelected = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String price;
  final IconData icon;
  final String? badge;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      onTap: onTap,
      showShadow: isSelected,
      borderColor: isSelected ? PDColors.primary : null,
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: isSelected ? PDColors.primary : PDColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: isSelected ? PDColors.white : PDColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: PDSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badge != null) ...[
                  PDStatusChip(
                    label: badge!,
                    type: PDStatusType.info,
                    icon: Icons.local_offer_rounded,
                  ),
                  const SizedBox(height: PDSpacing.xs),
                ],
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: PDSpacing.xxs),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: PDSpacing.sm),
          Text(
            price,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: PDColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}