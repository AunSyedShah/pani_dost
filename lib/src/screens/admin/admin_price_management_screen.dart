import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../state/pd_app_scope.dart';

class AdminPriceManagementScreen extends StatelessWidget {
  const AdminPriceManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final packages = appState.tankPackages;

    return ListView.separated(
      padding: const EdgeInsets.all(PDSpacing.lg),
      itemCount: packages.length,
      separatorBuilder: (_, __) => const SizedBox(height: PDSpacing.md),
      itemBuilder: (context, index) {
        final package = packages[index];

        return PDCard(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PDColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  package.icon,
                  color: PDColors.primary,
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
                      '${package.capacityLabel} • ${package.formattedPrice}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: PDColors.textSecondary),
                    ),
                  ],
                ),
              ),
              PDButton(
                label: 'Edit',
                variant: PDButtonVariant.ghost,
                icon: const Icon(Icons.edit_rounded, size: 18),
                onPressed: () => _editPrice(context, package.id),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editPrice(BuildContext context, String packageId) async {
    final appState = PDAppScope.read(context);
    final package = appState.findTankPackageById(packageId);

    if (package == null) return;

    final controller = TextEditingController(
      text: package.basePrice.toString(),
    );

    final newPrice = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Set Price for ${package.title}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Capacity: ${package.capacityLabel}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: PDSpacing.md),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Base Price (Rs.)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final price = int.tryParse(controller.text.trim());

                if (price != null && price > 0) {
                  Navigator.pop(ctx, price);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (newPrice == null || !context.mounted) return;

    final state = PDAppScope.read(context);

    await state.setBasePrice(
      packageId: packageId,
      newPrice: newPrice,
    );
  }
}
