import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../models/pd_tank_package.dart';
import '../../state/pd_app_scope.dart';

class DriverPriceScreen extends StatefulWidget {
  const DriverPriceScreen({super.key});

  @override
  State<DriverPriceScreen> createState() => _DriverPriceScreenState();
}

class _DriverPriceScreenState extends State<DriverPriceScreen> {
  Future<void> _suggestPrice(PDTankPackage package) async {
    final controller = TextEditingController();

    final newPrice = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Suggest Price for ${package.title}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Current price: ${package.formattedPrice}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: PDSpacing.md),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'New Price (Rs.)',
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
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (newPrice == null || !mounted) return;

    final appState = PDAppScope.read(context);

    await appState.suggestPrice(
      packageId: package.id,
      newPrice: newPrice,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Price suggestion for ${package.title} submitted for admin approval.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final packages = appState.tankPackages;

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Suggest Prices',
        subtitle: 'Propose new prices for admin approval',
        showBackButton: true,
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(PDSpacing.lg),
          itemCount: packages.length,
          separatorBuilder: (_, __) => const SizedBox(height: PDSpacing.md),
          itemBuilder: (context, index) {
            final package = packages[index];

            return PDCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                              style:
                                  Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              package.capacityLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: PDColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            package.formattedPrice,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: PDColors.primary,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          if (package.hasPendingSuggestion) ...[
                            const SizedBox(height: PDSpacing.xxs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: PDColors.warningLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Pending',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: PDColors.warning,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: PDSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: Text(
                        package.hasPendingSuggestion
                            ? 'Suggestion Pending'
                            : 'Suggest New Price',
                      ),
                      onPressed: package.hasPendingSuggestion
                          ? null
                          : () => _suggestPrice(package),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
