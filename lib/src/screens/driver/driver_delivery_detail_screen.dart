import 'dart:async';

import 'package:flutter/material.dart';

import '../../backend/pd_firebase_service.dart';
import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_order_timeline.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../models/pd_tank_order.dart';
import '../../models/pd_user_profile.dart';
import '../../services/pd_browser_location_service.dart';
import '../../state/pd_app_scope.dart';

class DriverDeliveryDetailScreen extends StatefulWidget {
  const DriverDeliveryDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<DriverDeliveryDetailScreen> createState() =>
      _DriverDeliveryDetailScreenState();
}

class _DriverDeliveryDetailScreenState
    extends State<DriverDeliveryDetailScreen> {
  Timer? _locationTimer;
  bool _isAutoSharing = false;

  @override
  void initState() {
    super.initState();
    _startAutoLocation();
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  void _startAutoLocation() {
    _locationTimer?.cancel();
    _emitLocation();
    _locationTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _emitLocation(),
    );
  }

  Future<void> _emitLocation() async {
    if (!mounted) return;

    final appState = PDAppScope.read(context);
    final PDTankOrder? order = appState.findOrderById(widget.orderId);

    if (order == null) return;

    if (order.isDelivered || order.isCancelled) {
      _locationTimer?.cancel();
      if (mounted) setState(() => _isAutoSharing = false);
      return;
    }

    final PDLocationResult? location =
        await PDBrowserLocationService.getCurrentLocation();

    if (location == null) return;
    if (!mounted) return;

    final PDTankOrder updatedOrder = order.copyWith(
      driverLatitude: location.latitude,
      driverLongitude: location.longitude,
      driverLocationUpdatedAtIso: DateTime.now().toIso8601String(),
    );

    await PDFirebaseService.saveOrder(updatedOrder);

    if (mounted) setState(() => _isAutoSharing = true);
  }

  PDStatusType _statusType(PDTankOrder order) {
    if (order.isDelivered) return PDStatusType.success;
    if (order.isPending) return PDStatusType.warning;
    if (order.isCancelled) return PDStatusType.error;
    return PDStatusType.info;
  }

  Future<void> _updateDriverLocation({
    required BuildContext context,
    required PDTankOrder order,
  }) async {
    final PDLocationResult? location =
        await PDBrowserLocationService.getCurrentLocation();

    if (!context.mounted) return;

    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location permission denied or not available on this device.',
          ),
        ),
      );
      return;
    }

    final PDTankOrder updatedOrder = order.copyWith(
      driverLatitude: location.latitude,
      driverLongitude: location.longitude,
      driverLocationUpdatedAtIso: DateTime.now().toIso8601String(),
    );

    await PDFirebaseService.saveOrder(updatedOrder);

    if (context.mounted) {
      setState(() => _isAutoSharing = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final PDTankOrder? order = appState.findOrderById(widget.orderId);
    final PDUserProfile? driverProfile = appState.userProfile;

    if (order == null) {
      return const Scaffold(
        appBar: PDAppBar(
          title: 'Delivery Detail',
          showBackButton: true,
        ),
        body: Center(
          child: Text('Order not found'),
        ),
      );
    }

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Delivery Detail',
        subtitle: 'Manage this water tank delivery',
        showBackButton: true,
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
              _DriverLocationCard(
                order: order,
                isAutoSharing: _isAutoSharing,
                onUpdateLocation: () {
                  _updateDriverLocation(
                    context: context,
                    order: order,
                  );
                },
              ),

              const SizedBox(height: PDSpacing.xxl),

              PDCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_rounded,
                          color: PDColors.primary,
                        ),
                        const SizedBox(width: PDSpacing.sm),
                        Expanded(
                          child: Text(
                            order.id,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        PDStatusChip(
                          label: order.status,
                          type: _statusType(order),
                          icon: Icons.circle_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: PDSpacing.md),
                    Text(
                      order.tankTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: PDSpacing.xs),
                    Text(
                      '${order.capacityLabel} \u2022 ${order.tankCount} tanker(s)',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: PDColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: PDSpacing.sm),
                    Text(
                      'Customer: ${order.customerName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: PDColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Driver Readiness',
                subtitle:
                    'Tank verification and deposit are required before accepting jobs.',
              ),
              _DriverReadinessCard(
                profile: driverProfile,
                order: order,
              ),

              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Delivery Timeline',
              ),
              PDCard(
                child: PDOrderTimeline(
                  status: order.status,
                ),
              ),

              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Route Details',
              ),
              PDCard(
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.upload_rounded,
                      title: 'Pickup',
                      value: order.pickupAddress,
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      title: 'Drop-off',
                      value: order.deliveryAddress,
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _DetailRow(
                      icon: Icons.access_time_rounded,
                      title: 'Delivery Slot',
                      value: order.deliverySlot,
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _DetailRow(
                      icon: Icons.payments_outlined,
                      title: 'Payment',
                      value: order.paymentMethod,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Driver Deposit & Commission',
                subtitle:
                    'Customer pays no platform commission. Admin 2% is deducted from driver deposit when the driver accepts.',
              ),
              PDCard(
                child: Column(
                  children: [
                    _MoneyRow(
                      label: 'Customer Total',
                      value: order.formattedCustomerTotal,
                    ),
                    _MoneyRow(
                      label: 'Driver Payout',
                      value: order.formattedDriverNetAmount,
                    ),
                    _MoneyRow(
                      label: 'Admin 2% Deposit Cut',
                      value: order.formattedDriverAcceptanceCommission,
                    ),
                    _MoneyRow(
                      label: 'Current Driver Deposit',
                      value:
                          driverProfile?.formattedDriverDepositBalance ??
                              'Rs. 0',
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _MoneyRow(
                      label: 'Required Before Accepting',
                      value: order.formattedDriverAcceptanceCommission,
                      isTotal: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: PDSpacing.xxl),

              _ActionButtons(
                order: order,
                driverProfile: driverProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriverLocationCard extends StatelessWidget {
  const _DriverLocationCard({
    required this.order,
    required this.isAutoSharing,
    required this.onUpdateLocation,
  });

  final PDTankOrder order;
  final bool isAutoSharing;
  final VoidCallback onUpdateLocation;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.my_location_rounded,
                color: PDColors.primary,
              ),
              const SizedBox(width: PDSpacing.sm),
              Expanded(
                child: Text(
                  'Live Driver Location',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PDStatusChip(
                label: order.hasDriverLocation ? 'Shared' : 'Not Shared',
                type: order.hasDriverLocation
                    ? PDStatusType.success
                    : PDStatusType.warning,
                icon: order.hasDriverLocation
                    ? Icons.location_on_rounded
                    : Icons.location_off_rounded,
              ),
            ],
          ),
          const SizedBox(height: PDSpacing.md),
          _DetailRow(
            icon: Icons.pin_drop_outlined,
            title: 'Coordinates',
            value: order.formattedDriverLocation,
          ),
          const Divider(height: PDSpacing.xxl),
          _DetailRow(
            icon: Icons.update_rounded,
            title: 'Last Updated',
            value: order.driverLocationUpdatedLabel,
          ),
          if (order.hasDriverLocation) ...[
            const Divider(height: PDSpacing.xxl),
            SelectableText(
              order.openStreetMapUrl,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
          const SizedBox(height: PDSpacing.sm),
          Row(
            children: [
              if (isAutoSharing)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: PDColors.successLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 10,
                        height: 10,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: PDColors.success,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Auto every 15s',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: PDColors.success,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Update Now'),
                onPressed: onUpdateLocation,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriverReadinessCard extends StatelessWidget {
  const _DriverReadinessCard({
    required this.profile,
    required this.order,
  });

  final PDUserProfile? profile;
  final PDTankOrder order;

  String _message() {
    final PDUserProfile? currentProfile = profile;

    if (currentProfile == null) {
      return 'Driver profile is loading. Pull to refresh if needed.';
    }

    if (!currentProfile.isApproved) {
      return 'Your driver account is pending admin approval.';
    }

    if (!currentProfile.isTankRegistered) {
      return 'Your tank details are not registered yet. Add them from the Tank tab.';
    }

    if (!currentProfile.isTankVerified) {
      return 'Your tank details are registered but admin verification is pending.';
    }

    if (currentProfile.driverDepositBalance < order.adminDriverCommission) {
      return 'Your deposit is low. Required ${order.formattedDriverAcceptanceCommission}, available ${currentProfile.formattedDriverDepositBalance}.';
    }

    return 'You are ready to accept this delivery. ${order.formattedDriverAcceptanceCommission} will be deducted from your deposit.';
  }

  PDStatusType _statusType() {
    final PDUserProfile? currentProfile = profile;

    if (currentProfile == null) return PDStatusType.warning;

    final bool hasEnoughDeposit =
        currentProfile.driverDepositBalance >= order.adminDriverCommission;

    if (currentProfile.isApproved &&
        currentProfile.isTankRegistered &&
        currentProfile.isTankVerified &&
        hasEnoughDeposit) {
      return PDStatusType.success;
    }

    return PDStatusType.warning;
  }

  String _label() {
    final PDUserProfile? currentProfile = profile;

    if (currentProfile == null) return 'Loading';

    final bool hasEnoughDeposit =
        currentProfile.driverDepositBalance >= order.adminDriverCommission;

    if (currentProfile.isApproved &&
        currentProfile.isTankRegistered &&
        currentProfile.isTankVerified &&
        hasEnoughDeposit) {
      return 'Ready';
    }

    return 'Action Required';
  }

  @override
  Widget build(BuildContext context) {
    final PDUserProfile? currentProfile = profile;

    return PDCard(
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_rounded,
                color: PDColors.primary,
              ),
              const SizedBox(width: PDSpacing.sm),
              Expanded(
                child: Text(
                  'Acceptance Check',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PDStatusChip(
                label: _label(),
                type: _statusType(),
                icon: _statusType() == PDStatusType.success
                    ? Icons.check_circle_rounded
                    : Icons.warning_rounded,
              ),
            ],
          ),
          const SizedBox(height: PDSpacing.md),
          Text(
            _message(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: PDColors.textSecondary,
                ),
          ),
          const SizedBox(height: PDSpacing.md),
          Wrap(
            spacing: PDSpacing.sm,
            runSpacing: PDSpacing.sm,
            children: [
              PDStatusChip(
                label: currentProfile?.approvalLabel ?? 'Approval Pending',
                type: currentProfile?.isApproved == true
                    ? PDStatusType.success
                    : PDStatusType.warning,
                icon: currentProfile?.isApproved == true
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
              ),
              PDStatusChip(
                label: currentProfile?.tankRegistrationLabel ??
                    'Tank Not Registered',
                type: currentProfile?.isTankRegistered == true
                    ? PDStatusType.success
                    : PDStatusType.warning,
                icon: currentProfile?.isTankRegistered == true
                    ? Icons.local_shipping_rounded
                    : Icons.pending_actions_rounded,
              ),
              PDStatusChip(
                label: currentProfile?.tankVerificationLabel ??
                    'Tank Verification Pending',
                type: currentProfile?.isTankVerified == true
                    ? PDStatusType.success
                    : PDStatusType.warning,
                icon: currentProfile?.isTankVerified == true
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.order,
    required this.driverProfile,
  });

  final PDTankOrder order;
  final PDUserProfile? driverProfile;

  String? _acceptBlockReason() {
    final PDUserProfile? profile = driverProfile;

    if (profile == null) {
      return 'Driver profile is loading. Please refresh and try again.';
    }

    if (!profile.isApproved) {
      return 'Your driver account is pending admin approval.';
    }

    if (!profile.isTankRegistered) {
      return 'Your tank details are not registered yet.';
    }

    if (!profile.isTankVerified) {
      return 'Your tank details are waiting for admin verification.';
    }

    if (profile.driverDepositBalance < order.adminDriverCommission) {
      return 'Insufficient deposit. Required ${order.formattedDriverAcceptanceCommission}, available ${profile.formattedDriverDepositBalance}.';
    }

    return null;
  }

  Future<void> _runAction({
    required BuildContext context,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    await action();

    if (!context.mounted) return;

    final String? errorMessage = PDAppScope.read(context).syncError;

    if (errorMessage != null && errorMessage.trim().isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(successMessage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.read(context);

    if (order.isDelivered) {
      return const PDButton(
        label: 'Delivery Completed',
        icon: Icon(Icons.done_all_rounded, size: 20),
        onPressed: null,
      );
    }

    if (order.isCancelled) {
      return const PDButton(
        label: 'Order Cancelled',
        variant: PDButtonVariant.danger,
        icon: Icon(Icons.cancel_rounded, size: 20),
        onPressed: null,
      );
    }

    if (order.isPending) {
      final String? blockReason = _acceptBlockReason();

      if (blockReason != null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PDButton(
              label: 'Cannot Accept Yet',
              variant: PDButtonVariant.outline,
              icon: const Icon(Icons.lock_outline_rounded, size: 20),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(blockReason),
                  ),
                );
              },
            ),
            const SizedBox(height: PDSpacing.sm),
            Text(
              blockReason,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        );
      }

      return PDButton(
        label: 'Accept Delivery - Cut ${order.formattedDriverAcceptanceCommission}',
        icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
        onPressed: () async {
          await _runAction(
            context: context,
            action: () {
              return appState.acceptOrder(order.id);
            },
            successMessage:
                'Delivery accepted. ${order.formattedDriverAcceptanceCommission} deducted from your deposit.',
          );
        },
      );
    }

    if (order.isAccepted) {
      return PDButton(
        label: 'Mark Picked Up',
        icon: const Icon(Icons.inventory_2_outlined, size: 20),
        onPressed: () async {
          await _runAction(
            context: context,
            action: () {
              return appState.markOrderPickedUp(order.id);
            },
            successMessage: 'Marked as picked up.',
          );
        },
      );
    }

    if (order.isPickedUp) {
      return PDButton(
        label: 'Start Delivery',
        icon: const Icon(Icons.route_rounded, size: 20),
        onPressed: () async {
          await _runAction(
            context: context,
            action: () {
              return appState.markOrderOnTheWay(order.id);
            },
            successMessage: 'Delivery started.',
          );
        },
      );
    }

    return PDButton(
      label: 'Mark Delivered',
      icon: const Icon(Icons.done_all_rounded, size: 20),
      onPressed: () async {
        await _runAction(
          context: context,
          action: () {
            return appState.markOrderDelivered(order.id);
          },
          successMessage: 'Delivery completed.',
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: PDColors.primary,
        ),
        const SizedBox(width: PDSpacing.md),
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
                value,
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

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PDSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PDColors.textSecondary,
                    fontWeight: isTotal ? FontWeight.w800 : FontWeight.w400,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isTotal ? PDColors.primary : PDColors.textPrimary,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}
