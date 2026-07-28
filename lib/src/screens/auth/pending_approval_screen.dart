import 'package:flutter/material.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../state/pd_app_scope.dart';
import 'login_screen.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final appState = PDAppScope.read(context);

    await appState.logout();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  Future<void> _refresh(BuildContext context) async {
    await PDAppScope.read(context).refreshFromFirebase();
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final profile = appState.userProfile;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () {
            return _refresh(context);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(PDSpacing.lg),
            children: [
              const SizedBox(height: PDSpacing.xxxl),
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(
                    color: PDColors.warningLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    color: PDColors.warning,
                    size: 52,
                  ),
                ),
              ),
              const SizedBox(height: PDSpacing.xl),
              Text(
                'Approval Required',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: PDSpacing.sm),
              Text(
                appState.pendingApprovalMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: PDColors.textSecondary,
                ),
              ),
              const SizedBox(height: PDSpacing.xxl),
              PDCard(
                showShadow: false,
                child: Column(
                  children: [
                    _InfoRow(
                      label: 'Name',
                      value: profile?.name ?? 'N/A',
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _InfoRow(
                      label: 'Phone',
                      value: profile?.phone ?? 'N/A',
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _InfoRow(
                      label: 'Role',
                      value: profile?.roleLabel ?? 'N/A',
                    ),
                    const Divider(height: PDSpacing.xxl),
                    _InfoRow(
                      label: 'Status',
                      value: profile?.approvalLabel ?? 'Pending Approval',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xxl),
              PDButton(
                label: 'Refresh Approval Status',
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: () {
                  _refresh(context);
                },
              ),
              const SizedBox(height: PDSpacing.md),
              PDButton(
                label: 'Logout',
                variant: PDButtonVariant.outline,
                icon: const Icon(Icons.logout_rounded, size: 20),
                onPressed: () {
                  _logout(context);
                },
              ),
              const SizedBox(height: PDSpacing.xl),
              Text(
                'For now, admin can approve this account from Firebase Console > users collection by setting isApproved = true.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PDColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PDColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: PDColors.textPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}