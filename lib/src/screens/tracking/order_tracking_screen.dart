import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_order_timeline.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../models/pd_tank_order.dart';
import '../../state/pd_app_scope.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  PDStatusType _statusType(PDTankOrder order) {
    if (order.isDelivered) return PDStatusType.success;
    if (order.isPending) return PDStatusType.warning;
    if (order.isCancelled) return PDStatusType.error;
    return PDStatusType.info;
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final PDTankOrder? order = appState.findOrderById(widget.orderId);

    if (order == null) {
      return const Scaffold(
        appBar: PDAppBar(
          title: 'Track Order',
          showBackButton: true,
        ),
        body: Center(
          child: Text('Order not found'),
        ),
      );
    }

    final double defaultLat =
        order.hasDriverLocation ? order.driverLatitude! : 31.5204;
    final double defaultLng =
        order.hasDriverLocation ? order.driverLongitude! : 74.3587;

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Track Order',
        subtitle: 'Live status and driver location',
        showBackButton: true,
      ),
      body: RefreshIndicator(
        onRefresh: () {
          return PDAppScope.read(context).refreshFromFirebase();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(PDSpacing.lg),
          children: [
            SizedBox(
              height: 220,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(defaultLat, defaultLng),
                    initialZoom: 14,
                    minZoom: 8,
                    maxZoom: 18,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.paanidost',
                    ),
                    MarkerLayer(
                      markers: [
                        if (order.hasDriverLocation)
                          Marker(
                            point: LatLng(
                              order.driverLatitude!,
                              order.driverLongitude!,
                            ),
                            width: 36,
                            height: 36,
                            child: const Icon(
                              Icons.local_shipping_rounded,
                              color: PDColors.primary,
                              size: 32,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            PDCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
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
                ],
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const PDSectionHeader(
              title: 'Driver Live Location',
              subtitle:
                  'Location updates appear here after the driver shares GPS from the delivery screen.',
            ),
            _CustomerLocationCard(order: order),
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
                    icon: Icons.person_rounded,
                    title: 'Driver',
                    value: order.driverName,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerLocationCard extends StatelessWidget {
  const _CustomerLocationCard({
    required this.order,
  });

  final PDTankOrder order;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: PDColors.primary,
              ),
              const SizedBox(width: PDSpacing.sm),
              Expanded(
                child: Text(
                  'Driver Location',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PDStatusChip(
                label: order.hasDriverLocation ? 'Available' : 'Waiting',
                type: order.hasDriverLocation
                    ? PDStatusType.success
                    : PDStatusType.warning,
                icon: order.hasDriverLocation
                    ? Icons.my_location_rounded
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
          const SizedBox(height: PDSpacing.md),
          Text(
            order.hasDriverLocation
                ? 'Copy/open this OpenStreetMap link in your browser:'
                : 'The driver has not shared live location yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: PDColors.textSecondary,
                ),
          ),
          if (order.hasDriverLocation) ...[
            const SizedBox(height: PDSpacing.sm),
            SelectableText(
              order.openStreetMapUrl,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ],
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
                value.trim().isEmpty ? 'Not available' : value,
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
