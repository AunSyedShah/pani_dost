import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../design_system/widgets/pd_sync_banner.dart';
import '../../models/pd_user_profile.dart';
import '../../state/pd_app_scope.dart';

class DriverTankRegistrationScreen extends StatefulWidget {
  const DriverTankRegistrationScreen({super.key});

  @override
  State<DriverTankRegistrationScreen> createState() {
    return _DriverTankRegistrationScreenState();
  }
}

class _DriverTankRegistrationScreenState
    extends State<DriverTankRegistrationScreen> {
  final TextEditingController licenseController = TextEditingController();
  final TextEditingController plateController = TextEditingController();
  final TextEditingController capacityController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController driverImageController = TextEditingController();
  final TextEditingController tankImageController = TextEditingController();

  bool didFillOnce = false;

  @override
  void dispose() {
    licenseController.dispose();
    plateController.dispose();
    capacityController.dispose();
    typeController.dispose();
    driverImageController.dispose();
    tankImageController.dispose();
    super.dispose();
  }

  void _fillControllers(PDUserProfile? profile) {
    if (didFillOnce || profile == null) return;

    licenseController.text = profile.tankLicenseNumber;
    plateController.text = profile.tankNumberPlate;
    capacityController.text = profile.tankCapacityLabel;
    typeController.text = profile.tankType;
    driverImageController.text = profile.tankDriverImageUrl;
    tankImageController.text = profile.tankImageUrl;

    didFillOnce = true;
  }

  Future<void> _saveTankDetails(BuildContext context) async {
    final appState = PDAppScope.read(context);
    final PDUserProfile? profile = appState.userProfile;

    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Driver profile is loading. Please try again.'),
        ),
      );
      return;
    }

    if (licenseController.text.trim().isEmpty ||
        plateController.text.trim().isEmpty ||
        capacityController.text.trim().isEmpty ||
        typeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please add license, number plate, tank capacity and tank type.',
          ),
        ),
      );
      return;
    }

    await appState.updateDriverTankDetails(
      userId: profile.id,
      tankLicenseNumber: licenseController.text,
      tankNumberPlate: plateController.text,
      tankCapacityLabel: capacityController.text,
      tankType: typeController.text,
      tankDriverImageUrl: driverImageController.text,
      tankImageUrl: tankImageController.text,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Tank details saved. Admin verification is now required.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final PDUserProfile? profile = appState.userProfile;

    _fillControllers(profile);

    return Scaffold(
      appBar: const PDAppBar(
        title: 'My Tank',
        subtitle: 'Register your water tank details',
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
                            'Tank Status',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PDSpacing.md),
                    Wrap(
                      spacing: PDSpacing.sm,
                      runSpacing: PDSpacing.sm,
                      children: [
                        PDStatusChip(
                          label: profile?.tankRegistrationLabel ??
                              'Tank Not Registered',
                          type: profile?.isTankRegistered == true
                              ? PDStatusType.success
                              : PDStatusType.warning,
                          icon: profile?.isTankRegistered == true
                              ? Icons.check_circle_rounded
                              : Icons.pending_actions_rounded,
                        ),
                        PDStatusChip(
                          label: profile?.tankVerificationLabel ??
                              'Tank Verification Pending',
                          type: profile?.isTankVerified == true
                              ? PDStatusType.success
                              : PDStatusType.warning,
                          icon: profile?.isTankVerified == true
                              ? Icons.verified_rounded
                              : Icons.hourglass_top_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: PDSpacing.md),
                    Text(
                      profile?.isTankVerified == true
                          ? 'Your tank is verified. You can accept orders if deposit is available.'
                          : 'After saving details, admin will verify your tank before you can accept orders.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: PDColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xl),
              PDCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tank Details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: PDSpacing.lg),
                    TextField(
                      controller: licenseController,
                      decoration: const InputDecoration(
                        labelText: 'Tank License Number',
                        hintText: 'Example: LIC-5000',
                      ),
                    ),
                    const SizedBox(height: PDSpacing.md),
                    TextField(
                      controller: plateController,
                      decoration: const InputDecoration(
                        labelText: 'Tank Number Plate',
                        hintText: 'Example: ABC-123',
                      ),
                    ),
                    const SizedBox(height: PDSpacing.md),
                    TextField(
                      controller: capacityController,
                      decoration: const InputDecoration(
                        labelText: 'Tank Capacity',
                        hintText: 'Example: 5000 Liters',
                      ),
                    ),
                    const SizedBox(height: PDSpacing.md),
                    TextField(
                      controller: typeController,
                      decoration: const InputDecoration(
                        labelText: 'Tank Type',
                        hintText: 'Example: Water Tanker',
                      ),
                    ),
                    const SizedBox(height: PDSpacing.md),
                    TextField(
                      controller: driverImageController,
                      decoration: const InputDecoration(
                        labelText: 'Driver Image URL',
                        hintText: 'Optional for now',
                      ),
                    ),
                    const SizedBox(height: PDSpacing.md),
                    TextField(
                      controller: tankImageController,
                      decoration: const InputDecoration(
                        labelText: 'Tank Image URL',
                        hintText: 'Optional for now',
                      ),
                    ),
                    const SizedBox(height: PDSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: PDButton(
                        label: 'Save Tank Details',
                        icon: const Icon(Icons.save_rounded, size: 18),
                        onPressed: () {
                          _saveTankDetails(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xl),
              PDCard(
                showShadow: false,
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: PDColors.primary,
                    ),
                    const SizedBox(width: PDSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Driver Deposit',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: PDSpacing.xxs),
                          Text(
                            profile?.formattedDriverDepositBalance ?? 'Rs. 0',
                            style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: PDColors.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: PDSpacing.xxs),
                          Text(
                            'Admin adds deposit. 2% commission is deducted when you accept an order.',
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: PDColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}