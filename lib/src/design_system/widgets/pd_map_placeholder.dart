import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_radius.dart';
import '../tokens/pd_spacing.dart';

class PDMapPlaceholder extends StatelessWidget {
  const PDMapPlaceholder({
    super.key,
    required this.pickupAddress,
    required this.deliveryAddress,
    this.statusLabel,
  });

  final String pickupAddress;
  final String deliveryAddress;
  final String? statusLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PDSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: PDRadius.radiusXl,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PDColors.primaryLight,
            PDColors.secondaryLight,
          ],
        ),
        border: Border.all(color: PDColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.map_rounded,
                color: PDColors.primary,
                size: 30,
              ),
              const SizedBox(width: PDSpacing.sm),
              Expanded(
                child: Text(
                  'Route Preview',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: PDColors.textPrimary,
                  ),
                ),
              ),
              if (statusLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PDSpacing.sm,
                    vertical: PDSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: PDColors.white,
                    borderRadius: PDRadius.radiusPill,
                  ),
                  child: Text(
                    statusLabel!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: PDColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: PDSpacing.lg),
          _RoutePoint(
            icon: Icons.upload_rounded,
            title: 'Pickup',
            address: pickupAddress,
          ),
          const Padding(
            padding: EdgeInsets.only(left: 13),
            child: SizedBox(
              height: 32,
              child: VerticalDivider(
                width: 1,
                thickness: 2,
                color: PDColors.primary,
              ),
            ),
          ),
          _RoutePoint(
            icon: Icons.location_on_rounded,
            title: 'Drop-off',
            address: deliveryAddress,
          ),
          const SizedBox(height: PDSpacing.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(PDSpacing.md),
            decoration: BoxDecoration(
              color: PDColors.white.withOpacity(0.80),
              borderRadius: PDRadius.radiusLg,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: PDColors.textSecondary,
                  size: 18,
                ),
                const SizedBox(width: PDSpacing.xs),
                Expanded(
                  child: Text(
                    'Live Google Maps tracking will be connected in backend/maps phase.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: PDColors.textSecondary,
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

class _RoutePoint extends StatelessWidget {
  const _RoutePoint({
    required this.icon,
    required this.title,
    required this.address,
  });

  final IconData icon;
  final String title;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: PDColors.primary,
          child: Icon(
            icon,
            color: PDColors.white,
            size: 16,
          ),
        ),
        const SizedBox(width: PDSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: PDSpacing.xxs),
              Text(
                address,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PDColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}