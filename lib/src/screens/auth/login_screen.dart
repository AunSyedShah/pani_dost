import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_text_field.dart';
import '../../models/pd_user.dart';
import '../../utils/pd_validators.dart';
import 'admin_email_login_screen.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String selectedRole = PDUser.customerRole;
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void _continueToOtp() {
    final bool isValid = formKey.currentState?.validate() ?? false;

    if (!isValid) {
      setState(() {
        autovalidateMode = AutovalidateMode.onUserInteraction;
      });

      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OTPScreen(
          name: nameController.text.trim(),
          phoneNumber: phoneController.text.trim(),
          role: selectedRole,
        ),
      ),
    );
  }

  String get roleDescription {
    if (selectedRole == PDUser.driverRole) {
      return 'Driver accounts require admin approval before accepting deliveries.';
    }

    if (selectedRole == PDUser.adminRole) {
      return 'Admin access is controlled by approved phone numbers and Firebase user role.';
    }

    return 'Customer account can book water tanker delivery and track orders.';
  }

  IconData get roleIcon {
    if (selectedRole == PDUser.driverRole) {
      return Icons.local_shipping_rounded;
    }

    if (selectedRole == PDUser.adminRole) {
      return Icons.admin_panel_settings_rounded;
    }

    return Icons.person_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDriver = selectedRole == PDUser.driverRole;
    final bool isAdmin = selectedRole == PDUser.adminRole;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: formKey,
          autovalidateMode: autovalidateMode,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(PDSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: PDSpacing.xxl),
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: PDColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    roleIcon,
                    color: PDColors.primary,
                    size: 40,
                  ),
                ),
                const SizedBox(height: PDSpacing.xl),
                Text(
                  'Welcome to\nPaani Dost',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: PDSpacing.sm),
                Text(
                  'Choose your role and continue to the water tank delivery marketplace.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: PDColors.textSecondary,
                  ),
                ),
                const SizedBox(height: PDSpacing.xl),
                Text(
                  'Continue as',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: PDSpacing.sm),
                Wrap(
                  spacing: PDSpacing.sm,
                  runSpacing: PDSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: const Text('Customer'),
                      selected: selectedRole == PDUser.customerRole,
                      onSelected: (_) {
                        setState(() {
                          selectedRole = PDUser.customerRole;
                        });
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Driver'),
                      selected: selectedRole == PDUser.driverRole,
                      onSelected: (_) {
                        setState(() {
                          selectedRole = PDUser.driverRole;
                        });
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Admin'),
                      selected: selectedRole == PDUser.adminRole,
                      onSelected: (_) {
                        setState(() {
                          selectedRole = PDUser.adminRole;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: PDSpacing.sm),
                Text(
                  roleDescription,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textSecondary,
                  ),
                ),
                const SizedBox(height: PDSpacing.xxl),
                PDTextField(
                  label: 'Full Name',
                  hint: isDriver
                      ? 'Enter driver name'
                      : isAdmin
                      ? 'Enter admin name'
                      : 'Enter customer name',
                  controller: nameController,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  validator: PDValidators.name,
                ),
                const SizedBox(height: PDSpacing.md),
                PDTextField(
                  label: 'Phone Number',
                  hint: '0300 1234567',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  validator: PDValidators.phone,
                ),
                const SizedBox(height: PDSpacing.xl),
                PDButton(
                  label: 'Continue',
                  icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                  onPressed: _continueToOtp,
                ),
                const SizedBox(height: PDSpacing.lg),
                Center(
                  child: Text(
                    'By continuing, you agree to Paani Dost marketplace terms.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: PDColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: PDSpacing.lg),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.admin_panel_settings_rounded, size: 18),
                    label: const Text('Sign in as Admin'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminEmailLoginScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}