import 'package:flutter/material.dart';

import '../../backend/pd_firebase_service.dart';
import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../models/pd_commission_config.dart';
import '../../state/pd_app_scope.dart';

class AdminCommissionScreen extends StatefulWidget {
  const AdminCommissionScreen({super.key});

  @override
  State<AdminCommissionScreen> createState() => _AdminCommissionScreenState();
}

class _AdminCommissionScreenState extends State<AdminCommissionScreen> {
  final TextEditingController customerRateController = TextEditingController();
  final TextEditingController driverRateController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final config = await PDFirebaseService.getCommissionConfig();
    customerRateController.text = config.customerRatePercent.toString();
    driverRateController.text = config.driverRatePercent.toString();
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _saveConfig() async {
    final int? customerRate = int.tryParse(customerRateController.text.trim());
    final int? driverRate = int.tryParse(driverRateController.text.trim());

    if (customerRate == null ||
        driverRate == null ||
        customerRate < 0 ||
        customerRate > 100 ||
        driverRate < 0 ||
        driverRate > 100) {
      setState(() => _message = 'Rates must be between 0 and 100.');
      return;
    }

    setState(() {
      _isSaving = true;
      _message = null;
    });

    try {
      final config = PDCommissionConfig(
        customerCommissionRate: customerRate / 100,
        driverCommissionRate: driverRate / 100,
      );

      await PDFirebaseService.saveCommissionConfig(config);

      final appState = PDAppScope.read(context);
      await appState.refreshFromFirebase();

      if (!mounted) return;
      setState(() => _message = 'Commission rates saved successfully.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _message = 'Failed to save. Check your connection.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    customerRateController.dispose();
    driverRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
      padding: const EdgeInsets.all(PDSpacing.lg),
      children: [
        PDCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set Commission Rates',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: PDSpacing.xs),
              Text(
                'These rates apply to all future orders. Existing orders are not affected.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: PDColors.textSecondary,
                    ),
              ),
              const SizedBox(height: PDSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Customer Rate (%)',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: PDColors.textSecondary,
                              ),
                        ),
                        const SizedBox(height: PDSpacing.xxs),
                        TextField(
                          controller: customerRateController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            suffixText: '%',
                            border: OutlineInputBorder(),
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Driver Rate (%)',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: PDColors.textSecondary,
                              ),
                        ),
                        const SizedBox(height: PDSpacing.xxs),
                        TextField(
                          controller: driverRateController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            suffixText: '%',
                            border: OutlineInputBorder(),
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PDSpacing.lg),
              PDButton(
                label: _isSaving ? 'Saving...' : 'Save Rates',
                icon: const Icon(Icons.save_rounded, size: 20),
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _saveConfig,
              ),
            ],
          ),
        ),
        if (_message != null) ...[
          const SizedBox(height: PDSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(PDSpacing.md),
            decoration: BoxDecoration(
              color: _message!.contains('success')
                  ? PDColors.successLight
                  : PDColors.errorLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _message!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _message!.contains('success')
                        ? PDColors.success
                        : PDColors.error,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
        const SizedBox(height: PDSpacing.lg),
        PDCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How Commission Works',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: PDSpacing.md),
              _RuleItem('1', 'Customer places an order at the base price.'),
              _RuleItem(
                  '2', 'Admin takes the customer commission percentage from the total.'),
              _RuleItem('3',
                  'Driver gross = Customer total minus customer commission.'),
              _RuleItem(
                  '4', 'Admin takes the driver commission percentage from driver gross.'),
              _RuleItem(
                  '5', 'Driver net = Driver gross minus driver commission.'),
              _RuleItem(
                  '6', 'Admin total = Customer commission + Driver commission.'),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Commission Rates',
        subtitle: 'Set customer and driver commission percentages',
        showBackButton: true,
      ),
      body: body,
    );
  }
}

class _RuleItem extends StatelessWidget {
  const _RuleItem(this.number, this.text);

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PDSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: PDColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: PDColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
          ),
          const SizedBox(width: PDSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PDColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
