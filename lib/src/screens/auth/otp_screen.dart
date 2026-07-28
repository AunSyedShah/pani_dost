import 'package:flutter/material.dart';

import '../../backend/pd_auth_service.dart';
import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_text_field.dart';
import '../../models/pd_user.dart';
import '../../state/pd_app_scope.dart';
import '../admin/admin_shell_screen.dart';
import '../driver/driver_shell_screen.dart';
import '../main/main_shell_screen.dart';
import 'pending_approval_screen.dart';

enum OtpMethod { sms, whatsapp }

class OTPScreen extends StatefulWidget {
  const OTPScreen({
    super.key,
    required this.name,
    required this.phoneNumber,
    required this.role,
  });

  final String name;
  final String phoneNumber;
  final String role;

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController otpController = TextEditingController();

  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  OtpMethod? _selectedMethod;
  bool _isSending = false;
  bool _isVerifying = false;
  bool _otpSent = false;

  String? errorMessage;

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  String get roleLabel {
    if (widget.role == PDUser.driverRole) return 'Driver';
    if (widget.role == PDUser.adminRole) return 'Admin';
    return 'Customer';
  }

  String get displayPhone {
    final String raw = widget.phoneNumber.trim();

    if (raw.startsWith('+')) return raw;

    if (raw.startsWith('0') && raw.length >= 11) {
      return '+92 ${raw.substring(1, 4)} ${raw.substring(4, 7)} ${raw.substring(7)}';
    }

    return raw;
  }

  Future<void> _sendOtp(OtpMethod method) async {
    setState(() {
      _selectedMethod = method;
      _isSending = true;
      errorMessage = null;
    });

    try {
      if (method == OtpMethod.whatsapp) {
        await PDAuthService.sendOtp(phone: widget.phoneNumber);
      } else {
        await PDAuthService.sendSmsOtp(phone: widget.phoneNumber);
      }

      if (!mounted) return;

      setState(() {
        _otpSent = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            method == OtpMethod.whatsapp
                ? 'WhatsApp OTP sent to $displayPhone'
                : 'SMS OTP sent to $displayPhone',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = PDAuthService.errorMessage(error);
        _selectedMethod = null;
        _otpSent = false;
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isSending = false;
      });
    }
  }

  Future<void> _verifyOtp() async {
    final bool isValid = formKey.currentState?.validate() ?? false;

    if (!isValid) {
      setState(() {
        autovalidateMode = AutovalidateMode.onUserInteraction;
      });

      return;
    }

    setState(() {
      _isVerifying = true;
      errorMessage = null;
    });

    try {
      final OtpMethod method = _selectedMethod!;

      if (method == OtpMethod.whatsapp) {
        await PDAuthService.verifyOtp(
          smsCode: otpController.text.trim(),
          phone: widget.phoneNumber,
        );
      } else {
        await PDAuthService.verifySmsOtp(
          smsCode: otpController.text.trim(),
        );
      }

      final appState = PDAppScope.read(context);

      await appState.login(
        name: widget.name,
        phone: widget.phoneNumber,
        role: widget.role,
      );

      if (!mounted) return;

      Widget nextScreen = const MainShellScreen();

      if (appState.isPendingApproval) {
        nextScreen = const PendingApprovalScreen();
      } else if (appState.user?.role == PDUser.driverRole) {
        nextScreen = const DriverShellScreen();
      } else if (appState.user?.role == PDUser.adminRole) {
        nextScreen = const AdminShellScreen();
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => nextScreen,
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = PDAuthService.errorMessage(error);
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isVerifying = false;
      });
    }
  }

  String? _otpValidator(String? value) {
    final String otp = value?.trim() ?? '';

    if (otp.isEmpty) {
      return 'Please enter OTP code';
    }

    if (otp.length < 4 || otp.length > 6) {
      return 'OTP should be 4 to 6 digits';
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(otp)) {
      return 'OTP should contain digits only';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool isBusy = _isSending || _isVerifying;

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Verify Number',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          autovalidateMode: autovalidateMode,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(PDSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: PDSpacing.xl),
                Text(
                  'Verify $displayPhone',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: PDSpacing.sm),
                Text(
                  'You are logging in as $roleLabel. Choose how to receive the OTP.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: PDColors.textSecondary,
                  ),
                ),
                const SizedBox(height: PDSpacing.xxl),

                Row(
                  children: [
                    Expanded(
                      child: _MethodCard(
                        icon: Icons.chat_rounded,
                        title: 'WhatsApp',
                        subtitle: 'Receive via WhatsApp',
                        isSelected: _selectedMethod == OtpMethod.whatsapp,
                        isLoading: _selectedMethod == OtpMethod.whatsapp &&
                            _isSending,
                        onTap: _otpSent
                            ? null
                            : () => _sendOtp(OtpMethod.whatsapp),
                      ),
                    ),
                    const SizedBox(width: PDSpacing.md),
                    Expanded(
                      child: _MethodCard(
                        icon: Icons.sms_rounded,
                        title: 'SMS',
                        subtitle: 'Receive via SMS',
                        isSelected: _selectedMethod == OtpMethod.sms,
                        isLoading: _selectedMethod == OtpMethod.sms &&
                            _isSending,
                        onTap: _otpSent
                            ? null
                            : () => _sendOtp(OtpMethod.sms),
                      ),
                    ),
                  ],
                ),
                if (_selectedMethod != null && _otpSent) ...[
                  const SizedBox(height: PDSpacing.lg),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(PDSpacing.md),
                    decoration: BoxDecoration(
                      color: PDColors.successLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PDColors.success),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: PDColors.success,
                          size: 20,
                        ),
                        const SizedBox(width: PDSpacing.sm),
                        Expanded(
                          child: Text(
                            _selectedMethod == OtpMethod.whatsapp
                                ? 'WhatsApp OTP sent! Check your WhatsApp messages.'
                                : 'SMS OTP sent! Check your phone messages.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: PDColors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PDSpacing.xxl),
                  PDTextField(
                    label: 'OTP Code',
                    hint: 'Enter 4-6 digit code',
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    validator: _otpValidator,
                  ),
                  const SizedBox(height: PDSpacing.xl),
                  PDButton(
                    label:
                        _isVerifying ? 'Verifying...' : 'Verify & Continue',
                    icon:
                        const Icon(Icons.verified_rounded, size: 20),
                    isLoading: _isVerifying,
                    onPressed:
                        isBusy ? null : _verifyOtp,
                  ),
                  const SizedBox(height: PDSpacing.md),
                  Center(
                    child: TextButton.icon(
                      onPressed: isBusy
                          ? null
                          : () {
                        _sendOtp(_selectedMethod!);
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Resend OTP'),
                    ),
                  ),
                ],
                if (errorMessage != null) ...[
                  const SizedBox(height: PDSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(PDSpacing.md),
                    decoration: BoxDecoration(
                      color: PDColors.errorLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PDColors.error),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: PDColors.error,
                          size: 20,
                        ),
                        const SizedBox(width: PDSpacing.sm),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: PDColors.error,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_otpSent) ...[
                  const SizedBox(height: PDSpacing.lg),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(PDSpacing.md),
                    decoration: BoxDecoration(
                      color: PDColors.infoLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PDColors.info),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: PDColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: PDSpacing.sm),
                        Expanded(
                          child: Text(
                            _selectedMethod == OtpMethod.sms
                                ? 'For development: use Firebase Auth test codes or the emulator. In production, check your SMS.'
                                : 'Development test codes:\n'
                                    'Admin 03332396714 → 1234\n'
                                    'Customer 1 03330000001 → 111111\n'
                                    'Customer 2 03330000002 → 222222\n'
                                    'Driver 03330000003 → 1234',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: PDColors.info,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.isLoading,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      showShadow: false,
      onTap: onTap,
      padding: const EdgeInsets.all(PDSpacing.lg),
      borderColor: isSelected ? PDColors.primary : null,
      child: Column(
        children: [
          if (isLoading)
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          else
            Icon(
              icon,
              color: isSelected ? PDColors.primary : PDColors.textSecondary,
              size: 32,
            ),
          const SizedBox(height: PDSpacing.sm),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color:
                  isSelected ? PDColors.primary : PDColors.textPrimary,
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: PDSpacing.xxs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: PDColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
