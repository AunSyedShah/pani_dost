import 'package:flutter/material.dart';

import '../../models/pd_tank_order.dart';
import '../tokens/pd_colors.dart';
import '../tokens/pd_spacing.dart';

class PDOrderTimeline extends StatelessWidget {
  const PDOrderTimeline({
    super.key,
    required this.status,
  });

  final String status;

  int get _currentIndex {
    switch (status) {
      case PDTankOrder.statusPending:
        return 0;
      case PDTankOrder.statusAccepted:
        return 1;
      case PDTankOrder.statusPickedUp:
        return 2;
      case PDTankOrder.statusOnTheWay:
        return 3;
      case PDTankOrder.statusDelivered:
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (status == PDTankOrder.statusCancelled) {
      return Row(
        children: [
          const Icon(
            Icons.cancel_rounded,
            color: PDColors.error,
          ),
          const SizedBox(width: PDSpacing.sm),
          Expanded(
            child: Text(
              'This order has been cancelled.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: PDColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }

    final steps = [
      _TimelineStepData(
        title: 'Pending',
        subtitle: 'Waiting for driver',
        icon: Icons.schedule_rounded,
      ),
      _TimelineStepData(
        title: 'Accepted',
        subtitle: 'Driver assigned',
        icon: Icons.check_circle_outline_rounded,
      ),
      _TimelineStepData(
        title: 'Picked Up',
        subtitle: 'Tanker picked up',
        icon: Icons.inventory_2_outlined,
      ),
      _TimelineStepData(
        title: 'On the Way',
        subtitle: 'Driver is coming',
        icon: Icons.route_rounded,
      ),
      _TimelineStepData(
        title: 'Delivered',
        subtitle: 'Order completed',
        icon: Icons.done_all_rounded,
      ),
    ];

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final bool isCompleted = index < _currentIndex;
        final bool isCurrent = index == _currentIndex;
        final bool isLast = index == steps.length - 1;

        final Color color = isCompleted || isCurrent
            ? PDColors.primary
            : PDColors.textMuted;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor:
                  isCompleted || isCurrent ? PDColors.primary : PDColors.border,
                  child: Icon(
                    isCompleted ? Icons.check_rounded : step.icon,
                    color: isCompleted || isCurrent
                        ? PDColors.white
                        : PDColors.textMuted,
                    size: 18,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 36,
                    color: isCompleted ? PDColors.primary : PDColors.border,
                  ),
              ],
            ),
            const SizedBox(width: PDSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: PDSpacing.xxs),
                    Text(
                      step.subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: PDColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _TimelineStepData {
  const _TimelineStepData({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}