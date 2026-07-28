import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../services/pd_routing_service.dart';
import '../../state/pd_app_scope.dart';

class AdminOrderDetailScreen extends StatefulWidget {
  const AdminOrderDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  List<LatLng> _routePoints = [];
  bool _isLoadingRoute = false;
  bool _routeLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  Future<void> _loadRoute() async {
    final appState = PDAppScope.read(context);
    final order = appState.findOrderById(widget.orderId);
    if (order == null) return;

    if (!order.hasDriverLocation || !order.hasCustomerLocation) return;

    setState(() => _isLoadingRoute = true);

    final points = await PDRoutingService.getRoute(
      fromLat: order.driverLatitude!,
      fromLng: order.driverLongitude!,
      toLat: order.customerLatitude!,
      toLng: order.customerLongitude!,
    );

    if (!mounted) return;
    setState(() {
      _routePoints = points;
      _isLoadingRoute = false;
      _routeLoaded = true;
    });
  }

  PDStatusType _statusType(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return PDStatusType.success;
      case 'pending':
        return PDStatusType.warning;
      case 'cancelled':
        return PDStatusType.error;
      default:
        return PDStatusType.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final order = appState.findOrderById(widget.orderId);

    if (order == null) {
      return const Scaffold(
        appBar: PDAppBar(
          title: 'Order Detail',
          showBackButton: true,
        ),
        body: Center(
          child: Text('Order not found'),
        ),
      );
    }

    final bool canShowMap = order.hasDriverLocation || order.hasCustomerLocation;

    final List<Marker> mapMarkers = [];
    final List<LatLng> boundsPoints = [];

    if (order.hasDriverLocation) {
      mapMarkers.add(
        Marker(
          point: LatLng(order.driverLatitude!, order.driverLongitude!),
          width: 36,
          height: 36,
          child: const Icon(
            Icons.local_shipping_rounded,
            color: PDColors.primary,
            size: 32,
          ),
        ),
      );
      boundsPoints.add(LatLng(order.driverLatitude!, order.driverLongitude!));
    }

    if (order.hasCustomerLocation) {
      mapMarkers.add(
        Marker(
          point: LatLng(order.customerLatitude!, order.customerLongitude!),
          width: 36,
          height: 36,
          child: const Icon(
            Icons.location_on_rounded,
            color: PDColors.error,
            size: 32,
          ),
        ),
      );
      boundsPoints.add(LatLng(order.customerLatitude!, order.customerLongitude!));
    }

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Order Detail',
        subtitle: 'Admin order management',
        showBackButton: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PDSpacing.lg),
          children: [
            PDCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.receipt_long_rounded,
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
                        type: _statusType(order.status),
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
                    '${order.capacityLabel} • ${order.tankCount} tanker(s)',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PDColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            if (canShowMap) ...[
              const PDSectionHeader(
                title: 'Live Route',
                subtitle: 'Driver to customer delivery route',
              ),
              PDCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 300,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: boundsPoints.length == 2
                                ? LatLng(
                                    (boundsPoints[0].latitude +
                                            boundsPoints[1].latitude) /
                                        2,
                                    (boundsPoints[0].longitude +
                                            boundsPoints[1].longitude) /
                                        2,
                                  )
                                : boundsPoints.isNotEmpty
                                    ? boundsPoints.first
                                    : const LatLng(31.5204, 74.3587),
                            initialZoom: 13,
                            minZoom: 4,
                            maxZoom: 18,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.example.paanidost',
                            ),
                            if (_routePoints.length > 1)
                              PolylineLayer(
                                polylines: [
                                  Polyline(
                                    points: _routePoints,
                                    color: PDColors.primary,
                                    strokeWidth: 3,
                                  ),
                                ],
                              ),
                            MarkerLayer(
                              markers: mapMarkers,
                            ),
                            if (_isLoadingRoute)
                              const Align(
                                alignment: Alignment.topCenter,
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: PDSpacing.md),
                    Row(
                      children: [
                        _MapLegendItem(
                          icon: Icons.local_shipping_rounded,
                          color: PDColors.primary,
                          label: 'Driver',
                        ),
                        const SizedBox(width: PDSpacing.lg),
                        _MapLegendItem(
                          icon: Icons.location_on_rounded,
                          color: PDColors.error,
                          label: 'Customer',
                        ),
                        if (_routePoints.length > 1) ...[
                          const SizedBox(width: PDSpacing.lg),
                          _MapLegendItem(
                            icon: Icons.route_rounded,
                            color: PDColors.primary,
                            label: 'Route',
                          ),
                        ],
                      ],
                    ),
                    if (!_routeLoaded && !_isLoadingRoute && canShowMap)
                      Padding(
                        padding: const EdgeInsets.only(top: PDSpacing.sm),
                        child: Text(
                          'Tap refresh to load route',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: PDColors.textSecondary),
                        ),
                      ),
                    if (_routeLoaded && _routePoints.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: PDSpacing.sm),
                        child: Text(
                          'Route could not be calculated',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: PDColors.textSecondary),
                        ),
                      ),
                    const SizedBox(height: PDSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: PDButton(
                        label: 'Refresh Route',
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        isLoading: _isLoadingRoute,
                        onPressed: _isLoadingRoute ? null : _loadRoute,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xxl),
            ],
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
                    title: 'Payment Method',
                    value: order.paymentMethod,
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Driver Details',
            ),
            PDCard(
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.person_pin_circle_outlined,
                    title: 'Driver Name',
                    value: order.driverName,
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    title: 'Driver Phone',
                    value: order.driverPhone.isEmpty
                        ? 'Not assigned'
                        : order.driverPhone,
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Commission Breakdown',
              subtitle: '12% customer commission included, 8% driver commission deducted.',
            ),
            PDCard(
              child: Column(
                children: [
                  _MoneyRow(
                    label: 'Customer Total',
                    value: order.formattedCustomerTotal,
                  ),
                  _MoneyRow(
                    label: 'Admin 12% from Customer',
                    value: order.formattedAdminCustomerCommission,
                  ),
                  _MoneyRow(
                    label: 'Driver Gross',
                    value: order.formattedDriverGrossAmount,
                  ),
                  _MoneyRow(
                    label: 'Admin 8% from Driver',
                    value: order.formattedAdminDriverCommission,
                  ),
                  _MoneyRow(
                    label: 'Driver Net',
                    value: order.formattedDriverNetAmount,
                  ),
                  const Divider(height: PDSpacing.xxl),
                  _MoneyRow(
                    label: 'Admin Total Earning',
                    value: order.formattedAdminTotalEarning,
                    isTotal: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            if (!order.isCancelled && !order.isDelivered)
              PDButton(
                label: 'Cancel Order',
                variant: PDButtonVariant.danger,
                icon: const Icon(Icons.cancel_outlined, size: 20),
                onPressed: () async {
                  await appState.cancelOrder(order.id);

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Order cancelled by admin.'),
                    ),
                  );
                },
              ),
            if (order.isCancelled) ...[
              PDButton(
                label: 'Reset to Pending',
                variant: PDButtonVariant.outline,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: () async {
                  await appState.resetOrderToPending(order.id);

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Order reset to pending.'),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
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

class _MapLegendItem extends StatelessWidget {
  const _MapLegendItem({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: PDSpacing.xxs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: PDColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
