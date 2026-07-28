import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_spacing.dart';
import 'pd_card.dart';
import 'pd_status_chip.dart';

class PDTankPackageCard extends StatelessWidget {
  const PDTankPackageCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.capacity,
    required this.price,
    required this.icon,
    this.badge,
    this.deliveryLabel,
    this.isSelected = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String capacity;
  final String price;
  final IconData icon;
  final String? badge;
  final String? deliveryLabel;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      onTap: onTap,
      showShadow: isSelected,
      borderColor: isSelected ? PDColors.primary : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: isSelected ? PDColors.primary : PDColors.primaryLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              color: isSelected ? PDColors.white : PDColors.primary,
              size: 30,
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
                  capacity,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: PDColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: PDSpacing.xxs),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textSecondary,
                  ),
                ),
                if (deliveryLabel != null) ...[
                  const SizedBox(height: PDSpacing.xs),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 16,
                        color: PDColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          deliveryLabel!,
                          style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: PDColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: PDSpacing.sm),

          Text(
            price,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: PDColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}