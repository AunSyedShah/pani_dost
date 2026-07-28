import 'package:flutter/material.dart';

import '../../backend/pd_payment_service.dart';
import '../../data/pd_demo_data.dart';
import '../../state/pd_app_state.dart';
import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_quantity_stepper.dart';
import '../../design_system/widgets/pd_section_header.dart';
import '../../design_system/widgets/pd_text_field.dart';
import '../../models/pd_tank_order.dart';
import '../../models/pd_tank_package.dart';
import '../../services/pd_browser_location_service.dart';
import '../../state/pd_app_scope.dart';
import '../../utils/pd_validators.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.tankPackage,
  });

  final PDTankPackage tankPackage;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController deliveryAddressController = TextEditingController(
    text: 'House 12, Street 4, Lahore',
  );

  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  int tankCount = 1;
  String selectedPickup = PDDemoData.pickupLocations.first;
  String selectedSlot = PDDemoData.deliverySlots.first;
  String selectedPayment = PDDemoData.paymentMethods.first;
  bool isLoading = false;

  @override
  void dispose() {
    deliveryAddressController.dispose();
    super.dispose();
  }

  int get customerTotal => widget.tankPackage.basePrice * tankCount;

  int get adminCustomerCommission =>
      (customerTotal * PDTankOrder.customerCommissionRate).round();

  int get driverGrossAmount => customerTotal - adminCustomerCommission;

  int get adminDriverCommission =>
      (driverGrossAmount * PDTankOrder.driverAcceptanceCommissionRate).round();

  int get driverNetAmount => driverGrossAmount - adminDriverCommission;

  int get adminTotalEarning {
    return adminCustomerCommission + adminDriverCommission;
  }

  Future<void> _confirmOrder() async {
    final bool isValid = formKey.currentState?.validate() ?? false;

    if (!isValid) {
      setState(() {
        autovalidateMode = AutovalidateMode.onUserInteraction;
      });

      return;
    }

    setState(() {
      isLoading = true;
    });

    final appState = PDAppScope.read(context);

    double? customerLat;
    double? customerLng;
    try {
      final loc = await PDBrowserLocationService.getCurrentLocation();
      if (loc != null) {
        customerLat = loc.latitude;
        customerLng = loc.longitude;
      }
    } catch (_) {}

    String? paymentTxnRef;

    if (selectedPayment == 'JazzCash' || selectedPayment == 'EasyPaisa') {
      final bool paymentSuccess = await _processDigitalPayment(appState);

      if (!paymentSuccess) {
        if (!mounted) return;
        setState(() {
          isLoading = false;
        });
        return;
      }

      paymentTxnRef = _lastPaymentTxnRef;
    }

    await appState.placeTankOrder(
      tankPackage: widget.tankPackage,
      tankCount: tankCount,
      pickupAddress: selectedPickup,
      deliveryAddress: deliveryAddressController.text,
      deliverySlot: selectedSlot,
      paymentMethod: selectedPayment,
      paymentTxnRef: paymentTxnRef,
      customerLatitude: customerLat,
      customerLongitude: customerLng,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    _showSuccessDialog();
  }

  String? _lastPaymentTxnRef;

  Future<bool> _processDigitalPayment(PDAppState appState) async {
    final String customerPhone = appState.user?.phone ?? '';
    final String customerName = appState.user?.name ?? 'Customer';
    final int amount = customerTotal;

    try {
      final PDPaymentResult result = await PDPaymentService.initiateJazzCashPayment(
        amount: amount,
        customerPhone: customerPhone,
        customerName: customerName,
        orderId: 'ORDER-${DateTime.now().millisecondsSinceEpoch}',
        billReference: 'BILL-${DateTime.now().millisecondsSinceEpoch}',
        description: 'Paani Dost - ${widget.tankPackage.title} x $tankCount',
      );

      if (result.isInitiated) {
        _lastPaymentTxnRef = result.transactionRef;

        if (!mounted) return false;
        await _showPaymentSentDialog(result);
        return true;
      }

      if (!mounted) return false;
      await _showPaymentErrorDialog(result.responseMessage ?? 'Payment could not be initiated.');
      return false;
    } catch (error) {
      if (!mounted) return false;
      await _showPaymentErrorDialog(
        PDPaymentService.errorMessage(error),
      );
      return false;
    }
  }

  Future<void> _showPaymentSentDialog(PDPaymentResult result) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.payments_rounded,
            color: PDColors.success,
            size: 48,
          ),
          title: const Text('Payment Initiated'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('A payment request has been sent to your JazzCash app.'),
              const SizedBox(height: PDSpacing.md),
              if (result.transactionRef != null)
                Text(
                  'Ref: ${result.transactionRef}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textSecondary,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showPaymentErrorDialog(String message) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.error_outline_rounded,
            color: PDColors.error,
            size: 48,
          ),
          title: const Text('Payment Failed'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: PDColors.success,
            size: 48,
          ),
          title: const Text('Booking Placed'),
          content: Text(
            'Your booking for $tankCount x ${widget.tankPackage.title} has been placed successfully.\n\nDriver is not assigned yet.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  Widget _choiceList({
    required List<String> items,
    required String selectedValue,
    required ValueChanged<String> onChanged,
  }) {
    return Wrap(
      spacing: PDSpacing.sm,
      runSpacing: PDSpacing.sm,
      children: items.map((item) {
        return ChoiceChip(
          label: Text(item),
          selected: selectedValue == item,
          onSelected: (_) {
            onChanged(item);
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PDAppBar(
        title: 'Book Water Tank',
        subtitle: 'Confirm delivery and payment details',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          autovalidateMode: autovalidateMode,
          child: ListView(
            padding: const EdgeInsets.all(PDSpacing.lg),
            children: [
              const PDSectionHeader(
                title: 'Selected Tanker',
              ),
              PDCard(
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: PDColors.primaryLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        widget.tankPackage.icon,
                        color: PDColors.primary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: PDSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.tankPackage.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: PDSpacing.xxs),
                          Text(
                            widget.tankPackage.capacityLabel,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                              color: PDColors.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: PDSpacing.xxs),
                          Text(
                            widget.tankPackage.estimatedDeliveryTime,
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: PDColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      widget.tankPackage.formattedPrice,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: PDColors.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Number of Tankers',
              ),
              PDCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tank quantity',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    PDQuantityStepper(
                      value: tankCount,
                      onChanged: (value) {
                        setState(() {
                          tankCount = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Pickup Location',
                subtitle: 'Supplier or tanker hub location.',
              ),
              _choiceList(
                items: PDDemoData.pickupLocations,
                selectedValue: selectedPickup,
                onChanged: (value) {
                  setState(() {
                    selectedPickup = value;
                  });
                },
              ),
              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Delivery Address',
              ),
              PDTextField(
                label: 'Customer Address',
                hint: 'Enter complete delivery address',
                controller: deliveryAddressController,
                maxLines: 3,
                prefixIcon: const Icon(Icons.location_on_outlined),
                validator: PDValidators.address,
              ),
              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Delivery Slot',
              ),
              _choiceList(
                items: PDDemoData.deliverySlots,
                selectedValue: selectedSlot,
                onChanged: (value) {
                  setState(() {
                    selectedSlot = value;
                  });
                },
              ),
              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Payment Method',
              ),
              _choiceList(
                items: PDDemoData.paymentMethods,
                selectedValue: selectedPayment,
                onChanged: (value) {
                  setState(() {
                    selectedPayment = value;
                  });
                },
              ),
              const SizedBox(height: PDSpacing.xxl),

              const PDSectionHeader(
                title: 'Commission Summary',
                subtitle: '12% customer commission is included in total.',
              ),
              PDCard(
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'Customer Total',
                      value: 'Rs. $customerTotal',
                    ),
                    _SummaryRow(
                      label: 'Admin 12% from Customer',
                      value: 'Rs. $adminCustomerCommission',
                    ),
                    _SummaryRow(
                      label: 'Driver Gross Amount',
                      value: 'Rs. $driverGrossAmount',
                    ),
                    _SummaryRow(
                      label: 'Admin 8% from Driver',
                      value: 'Rs. $adminDriverCommission',
                    ),
                    _SummaryRow(
                      label: 'Driver Net Earning',
                      value: 'Rs. $driverNetAmount',
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _SummaryRow(
                      label: 'Admin Total Earning',
                      value: 'Rs. $adminTotalEarning',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xl),

              PDButton(
                label: 'Confirm Booking',
                icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                isLoading: isLoading,
                onPressed: isLoading
                    ? null
                    : () {
                  _confirmOrder();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isTotal ? PDColors.primary : PDColors.textPrimary,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
