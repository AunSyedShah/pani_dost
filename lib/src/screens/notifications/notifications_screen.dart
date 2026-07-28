import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_empty_state.dart';
import '../../design_system/widgets/pd_sync_banner.dart';
import '../../models/pd_notification.dart';
import '../../state/pd_app_scope.dart';
import '../tracking/order_tracking_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case PDNotification.typeNewOrder:
        return Icons.add_shopping_cart_rounded;
      case PDNotification.typeOrderAccepted:
        return Icons.verified_rounded;
      case PDNotification.typeOrderPickedUp:
        return Icons.inventory_2_rounded;
      case PDNotification.typeOrderOnTheWay:
        return Icons.local_shipping_rounded;
      case PDNotification.typeOrderDelivered:
        return Icons.done_all_rounded;
      case PDNotification.typeOrderCancelled:
        return Icons.cancel_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final notifications = appState.currentUserNotifications;

    return Scaffold(
      appBar: PDAppBar(
        title: 'Notifications',
        subtitle: '${appState.unreadNotificationCount} unread update(s)',
        actions: [
          TextButton(
            onPressed: notifications.isEmpty
                ? null
                : () {
              PDAppScope.read(context).markAllNotificationsRead();
            },
            child: const Text('Mark all'),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () {
            return PDAppScope.read(context).refreshFromFirebase();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(PDSpacing.lg),
            children: [
              PDSyncBanner(
                isSyncing: appState.isSyncing,
                errorMessage: appState.syncError,
                onRetry: () {
                  PDAppScope.read(context).refreshFromFirebase();
                },
              ),
              if (notifications.isEmpty)
                const PDEmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'No Notifications Yet',
                  message:
                  'Order updates, driver actions, and admin alerts will appear here.',
                )
              else
                ...notifications.map(
                      (notification) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: PDSpacing.md),
                      child: PDCard(
                        showShadow: !notification.isRead,
                        onTap: () {
                          PDAppScope.read(context).markNotificationRead(
                            notification.id,
                          );

                          if (notification.orderId.trim().isNotEmpty) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => OrderTrackingScreen(
                                  orderId: notification.orderId,
                                ),
                              ),
                            );
                          }
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: notification.isRead
                                    ? PDColors.surface
                                    : PDColors.primaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _iconForType(notification.type),
                                color: PDColors.primary,
                              ),
                            ),
                            const SizedBox(width: PDSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notification.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                            fontWeight:
                                            notification.isRead
                                                ? FontWeight.w700
                                                : FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      if (!notification.isRead)
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: PDColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: PDSpacing.xs),
                                  Text(
                                    notification.message,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                      color: PDColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: PDSpacing.sm),
                                  Text(
                                    notification.dateLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                      color: PDColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}