import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_empty_state.dart';
import '../../models/pd_tank_order.dart';
import '../../state/pd_app_scope.dart';

class AdminLiveTrackingScreen extends StatelessWidget {
  const AdminLiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final orders = appState.orders;

    final liveOrders = orders.where((o) {
      return o.hasDriverLocation &&
          !o.isDelivered &&
          !o.isCancelled;
    }).toList();

    if (liveOrders.isEmpty) {
      return const Center(
        child: PDEmptyState(
          icon: Icons.map_outlined,
          title: 'No Live Drivers',
          message: 'No drivers are currently sharing their live location.',
        ),
      );
    }

    final double avgLat = liveOrders.fold<double>(
          0,
          (sum, o) => sum + o.driverLatitude!,
        ) /
        liveOrders.length;
    final double avgLng = liveOrders.fold<double>(
          0,
          (sum, o) => sum + o.driverLongitude!,
        ) /
        liveOrders.length;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: PDSpacing.lg,
            vertical: PDSpacing.sm,
          ),
          color: PDColors.successLight,
          child: Text(
            '${liveOrders.length} driver(s) sharing live location',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PDColors.success,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
        Expanded(
          child: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(avgLat, avgLng),
              initialZoom: 12,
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
                markers: liveOrders.map((order) {
                  return Marker(
                    point: LatLng(
                      order.driverLatitude!,
                      order.driverLongitude!,
                    ),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _showDriverInfo(context, order),
                      child: const Icon(
                        Icons.local_shipping_rounded,
                        color: PDColors.primary,
                        size: 36,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDriverInfo(BuildContext context, PDTankOrder order) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(order.driverName),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order: ${order.id}'),
              const SizedBox(height: 4),
              Text('Tank: ${order.tankTitle}'),
              const SizedBox(height: 4),
              Text('Drop-off: ${order.deliveryAddress}'),
              const SizedBox(height: 4),
              Text('Status: ${order.status}'),
              if (order.driverLocationUpdatedAtIso != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Last updated: ${order.driverLocationUpdatedLabel}',
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
