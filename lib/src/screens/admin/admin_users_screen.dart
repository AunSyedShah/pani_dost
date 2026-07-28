import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_card.dart';
import '../../design_system/widgets/pd_empty_state.dart';
import '../../design_system/widgets/pd_status_chip.dart';
import '../../design_system/widgets/pd_sync_banner.dart';
import '../../models/pd_user.dart';
import '../../models/pd_user_profile.dart';
import '../../state/pd_app_scope.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String selectedFilter = 'all';

  List<PDUserProfile> _filteredUsers(List<PDUserProfile> users) {
    switch (selectedFilter) {
      case 'pending':
        return users.where((user) => !user.isApproved).toList();
      case 'drivers':
        return users.where((user) => user.isDriver).toList();
      case 'customers':
        return users.where((user) => user.isCustomer).toList();
      case 'admins':
        return users.where((user) => user.isAdmin).toList();
      default:
        return users;
    }
  }

  PDStatusType _approvalStatusType(PDUserProfile user) {
    if (!user.isApproved) return PDStatusType.warning;
    return PDStatusType.success;
  }

  PDStatusType _roleStatusType(PDUserProfile user) {
    if (user.isAdmin) return PDStatusType.error;
    if (user.isDriver) return PDStatusType.info;
    return PDStatusType.success;
  }

  Future<void> _approveUser(BuildContext context, PDUserProfile user) async {
    await PDAppScope.read(context).approveUserProfile(user.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${user.name} approved successfully.'),
      ),
    );
  }

  Future<void> _suspendUser(BuildContext context, PDUserProfile user) async {
    await PDAppScope.read(context).suspendUserProfile(user.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${user.name} has been moved to pending approval.'),
      ),
    );
  }

  Future<void> _verifyTank({
    required BuildContext context,
    required PDUserProfile user,
    required bool isVerified,
  }) async {
    await PDAppScope.read(context).verifyDriverTank(
      userId: user.id,
      isVerified: isVerified,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isVerified
              ? '${user.name} tank verified successfully.'
              : '${user.name} tank verification removed.',
        ),
      ),
    );
  }

  Future<void> _addDriverDeposit({
    required BuildContext context,
    required PDUserProfile user,
    required int amount,
  }) async {
    await PDAppScope.read(context).addDriverDeposit(
      userId: user.id,
      amount: amount,
    );

    if (!context.mounted) return;

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rs. $amount deposit added to ${user.name}.'),
      ),
    );
  }

  void _openDepositSheet(BuildContext context, PDUserProfile user) {
    final TextEditingController amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: PDSpacing.lg,
              right: PDSpacing.lg,
              top: PDSpacing.lg,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom +
                  PDSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Driver Deposit',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: PDSpacing.sm),
                Text(
                  '${user.name} • Current Deposit: ${user.formattedDriverDepositBalance}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: PDColors.textSecondary,
                      ),
                ),
                const SizedBox(height: PDSpacing.lg),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Deposit Amount',
                    hintText: 'Example: 1000',
                    prefixText: 'Rs. ',
                  ),
                ),
                const SizedBox(height: PDSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: PDButton(
                    label: 'Add Deposit',
                    icon: const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 18,
                    ),
                    onPressed: () {
                      final int amount = int.tryParse(
                            amountController.text.trim(),
                          ) ??
                          0;

                      if (amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter a valid amount.'),
                          ),
                        );
                        return;
                      }

                      _addDriverDeposit(
                        context: context,
                        user: user,
                        amount: amount,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(amountController.dispose);
  }

  Future<void> _saveTankDetails({
    required BuildContext context,
    required PDUserProfile user,
    required String tankLicenseNumber,
    required String tankNumberPlate,
    required String tankCapacityLabel,
    required String tankType,
    required String tankDriverImageUrl,
    required String tankImageUrl,
  }) async {
    await PDAppScope.read(context).updateDriverTankDetails(
      userId: user.id,
      tankLicenseNumber: tankLicenseNumber,
      tankNumberPlate: tankNumberPlate,
      tankCapacityLabel: tankCapacityLabel,
      tankType: tankType,
      tankDriverImageUrl: tankDriverImageUrl,
      tankImageUrl: tankImageUrl,
    );

    if (!context.mounted) return;

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${user.name} tank details saved.'),
      ),
    );
  }

  void _openTankDetailsSheet(BuildContext context, PDUserProfile user) {
    final TextEditingController licenseController =
        TextEditingController(text: user.tankLicenseNumber);
    final TextEditingController plateController =
        TextEditingController(text: user.tankNumberPlate);
    final TextEditingController capacityController =
        TextEditingController(text: user.tankCapacityLabel);
    final TextEditingController typeController =
        TextEditingController(text: user.tankType);
    final TextEditingController driverImageController =
        TextEditingController(text: user.tankDriverImageUrl);
    final TextEditingController tankImageController =
        TextEditingController(text: user.tankImageUrl);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: PDSpacing.lg,
              right: PDSpacing.lg,
              top: PDSpacing.lg,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom +
                  PDSpacing.lg,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Driver Tank Details',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: PDSpacing.sm),
                  Text(
                    '${user.name} • ${user.phone}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: PDColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: PDSpacing.lg),
                  TextField(
                    controller: licenseController,
                    decoration: const InputDecoration(
                      labelText: 'Tank License Number',
                      hintText: 'Example: LIC-12345',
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
                      icon: const Icon(
                        Icons.save_rounded,
                        size: 18,
                      ),
                      onPressed: () {
                        if (licenseController.text.trim().isEmpty ||
                            plateController.text.trim().isEmpty ||
                            capacityController.text.trim().isEmpty ||
                            typeController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please add license, plate, capacity and type.',
                              ),
                            ),
                          );
                          return;
                        }

                        _saveTankDetails(
                          context: context,
                          user: user,
                          tankLicenseNumber: licenseController.text,
                          tankNumberPlate: plateController.text,
                          tankCapacityLabel: capacityController.text,
                          tankType: typeController.text,
                          tankDriverImageUrl: driverImageController.text,
                          tankImageUrl: tankImageController.text,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {
      licenseController.dispose();
      plateController.dispose();
      capacityController.dispose();
      typeController.dispose();
      driverImageController.dispose();
      tankImageController.dispose();
    });
  }

  Future<void> _changeRole({
    required BuildContext context,
    required PDUserProfile user,
    required String role,
  }) async {
    await PDAppScope.read(context).updateUserRole(
      userId: user.id,
      role: role,
    );

    if (!context.mounted) return;

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${user.name} role updated.'),
      ),
    );
  }

  void _openRoleSheet(BuildContext context, PDUserProfile user) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(PDSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Change Role',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: PDSpacing.sm),
                Text(
                  '${user.name} • ${user.phone}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PDColors.textSecondary,
                  ),
                ),
                const SizedBox(height: PDSpacing.lg),
                _RoleActionTile(
                  icon: Icons.person_rounded,
                  title: 'Make Customer',
                  subtitle: 'Can place and track water tanker orders.',
                  onTap: () {
                    _changeRole(
                      context: context,
                      user: user,
                      role: PDUser.customerRole,
                    );
                  },
                ),
                _RoleActionTile(
                  icon: Icons.local_shipping_rounded,
                  title: 'Make Driver',
                  subtitle: 'Can accept and deliver customer bookings.',
                  onTap: () {
                    _changeRole(
                      context: context,
                      user: user,
                      role: PDUser.driverRole,
                    );
                  },
                ),
                _RoleActionTile(
                  icon: Icons.admin_panel_settings_rounded,
                  title: 'Make Admin',
                  subtitle: 'Can access admin dashboard and user management.',
                  onTap: () {
                    _changeRole(
                      context: context,
                      user: user,
                      role: PDUser.adminRole,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = PDAppScope.watch(context);
    final users = _filteredUsers(appState.userProfiles);

    return Scaffold(
      appBar: const PDAppBar(
        title: 'Users',
        subtitle: 'Approve drivers and manage app roles',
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
              Row(
                children: [
                  Expanded(
                    child: _UserStatCard(
                      title: 'Total Users',
                      value: '${appState.userProfiles.length}',
                      icon: Icons.people_rounded,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: _UserStatCard(
                      title: 'Pending',
                      value: '${appState.pendingUserProfiles.length}',
                      icon: Icons.hourglass_top_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PDSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _UserStatCard(
                      title: 'Drivers',
                      value: '${appState.driverProfiles.length}',
                      icon: Icons.local_shipping_rounded,
                    ),
                  ),
                  const SizedBox(width: PDSpacing.md),
                  Expanded(
                    child: _UserStatCard(
                      title: 'Customers',
                      value: '${appState.customerProfiles.length}',
                      icon: Icons.person_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PDSpacing.xl),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      value: 'all',
                      selectedValue: selectedFilter,
                      onSelected: _setFilter,
                    ),
                    _FilterChip(
                      label: 'Pending',
                      value: 'pending',
                      selectedValue: selectedFilter,
                      onSelected: _setFilter,
                    ),
                    _FilterChip(
                      label: 'Drivers',
                      value: 'drivers',
                      selectedValue: selectedFilter,
                      onSelected: _setFilter,
                    ),
                    _FilterChip(
                      label: 'Customers',
                      value: 'customers',
                      selectedValue: selectedFilter,
                      onSelected: _setFilter,
                    ),
                    _FilterChip(
                      label: 'Admins',
                      value: 'admins',
                      selectedValue: selectedFilter,
                      onSelected: _setFilter,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PDSpacing.xl),
              if (users.isEmpty)
                const PDEmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No Users Found',
                  message:
                  'Users will appear here after they login or create an account.',
                )
              else
                ...users.map(
                      (user) => Padding(
                    padding: const EdgeInsets.only(bottom: PDSpacing.md),
                    child: PDCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: user.isAdmin
                                      ? PDColors.errorLight
                                      : user.isDriver
                                      ? PDColors.infoLight
                                      : PDColors.primaryLight,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  user.isAdmin
                                      ? Icons.admin_panel_settings_rounded
                                      : user.isDriver
                                      ? Icons.local_shipping_rounded
                                      : Icons.person_rounded,
                                  color: user.isAdmin
                                      ? PDColors.error
                                      : user.isDriver
                                      ? PDColors.info
                                      : PDColors.primary,
                                ),
                              ),
                              const SizedBox(width: PDSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name.isEmpty
                                          ? 'Unnamed User'
                                          : user.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: PDSpacing.xxs),
                                    Text(
                                      user.phone,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                        color: PDColors.textSecondary,
                                      ),
                                    ),
                                  ],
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
                                label: user.roleLabel,
                                type: _roleStatusType(user),
                                icon: user.isAdmin
                                    ? Icons.admin_panel_settings_rounded
                                    : user.isDriver
                                    ? Icons.local_shipping_rounded
                                    : Icons.person_rounded,
                              ),
                              PDStatusChip(
                                label: user.approvalLabel,
                                type: _approvalStatusType(user),
                                icon: user.isApproved
                                    ? Icons.verified_rounded
                                    : Icons.hourglass_top_rounded,
                              ),
                            ],
                          ),
                          if (user.isDriver) ...[
                            const SizedBox(height: PDSpacing.md),
                            _DriverTankInfo(user: user),
                          ],
                          const SizedBox(height: PDSpacing.md),
                          Text(
                            'Created: ${user.createdAtIso}',
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: PDColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: PDSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                child: PDButton(
                                  label: user.isApproved
                                      ? 'Suspend'
                                      : 'Approve',
                                  variant: user.isApproved
                                      ? PDButtonVariant.outline
                                      : PDButtonVariant.primary,
                                  icon: Icon(
                                    user.isApproved
                                        ? Icons.block_rounded
                                        : Icons.verified_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    if (user.isApproved) {
                                      _suspendUser(context, user);
                                    } else {
                                      _approveUser(context, user);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: PDSpacing.sm),
                              Expanded(
                                child: PDButton(
                                  label: 'Role',
                                  variant: PDButtonVariant.outline,
                                  icon: const Icon(
                                    Icons.manage_accounts_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _openRoleSheet(context, user);
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (user.isDriver) ...[
                            const SizedBox(height: PDSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: PDButton(
                                    label: 'Add Deposit',
                                    variant: PDButtonVariant.outline,
                                    icon: const Icon(
                                      Icons.account_balance_wallet_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _openDepositSheet(context, user);
                                    },
                                  ),
                                ),
                                const SizedBox(width: PDSpacing.sm),
                                Expanded(
                                  child: PDButton(
                                    label: user.isTankVerified
                                        ? 'Unverify Tank'
                                        : 'Verify Tank',
                                    variant: user.isTankVerified
                                        ? PDButtonVariant.outline
                                        : PDButtonVariant.primary,
                                    icon: Icon(
                                      user.isTankVerified
                                          ? Icons.close_rounded
                                          : Icons.verified_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _verifyTank(
                                        context: context,
                                        user: user,
                                        isVerified: !user.isTankVerified,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: PDSpacing.sm),
                            SizedBox(
                              width: double.infinity,
                              child: PDButton(
                                label: 'Tank Details',
                                variant: PDButtonVariant.outline,
                                icon: const Icon(
                                  Icons.assignment_rounded,
                                  size: 18,
                                ),
                                onPressed: () {
                                  _openTankDetailsSheet(context, user);
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _setFilter(String value) {
    setState(() {
      selectedFilter = value;
    });
  }
}

class _DriverTankInfo extends StatelessWidget {
  const _DriverTankInfo({
    required this.user,
  });

  final PDUserProfile user;

  PDStatusType get _tankStatusType {
    if (!user.isTankRegistered) return PDStatusType.warning;
    if (!user.isTankVerified) return PDStatusType.warning;
    return PDStatusType.success;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PDSpacing.md),
      decoration: BoxDecoration(
        color: PDColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: PDColors.primaryLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: PDSpacing.sm,
            runSpacing: PDSpacing.sm,
            children: [
              PDStatusChip(
                label: user.tankVerificationLabel,
                type: _tankStatusType,
                icon: user.isTankVerified
                    ? Icons.verified_rounded
                    : Icons.local_shipping_rounded,
              ),
              PDStatusChip(
                label: 'Deposit ${user.formattedDriverDepositBalance}',
                type: user.driverDepositBalance > 0
                    ? PDStatusType.success
                    : PDStatusType.warning,
                icon: Icons.account_balance_wallet_rounded,
              ),
            ],
          ),
          const SizedBox(height: PDSpacing.md),
          _InfoLine(
            label: 'Tank License',
            value: user.tankLicenseNumber.isEmpty
                ? 'Not added'
                : user.tankLicenseNumber,
          ),
          _InfoLine(
            label: 'Number Plate',
            value: user.tankNumberPlate.isEmpty
                ? 'Not added'
                : user.tankNumberPlate,
          ),
          _InfoLine(
            label: 'Capacity',
            value: user.tankCapacityLabel.isEmpty
                ? 'Not added'
                : user.tankCapacityLabel,
          ),
          _InfoLine(
            label: 'Tank Type',
            value: user.tankType.isEmpty ? 'Not added' : user.tankType,
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PDSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PDColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.selectedValue,
    required this.onSelected,
  });

  final String label;
  final String value;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: PDSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: value == selectedValue,
        onSelected: (_) {
          onSelected(value);
        },
      ),
    );
  }
}

class _UserStatCard extends StatelessWidget {
  const _UserStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PDCard(
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: PDColors.primary,
            size: 30,
          ),
          const SizedBox(height: PDSpacing.sm),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: PDColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: PDSpacing.xxs),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: PDColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleActionTile extends StatelessWidget {
  const _RoleActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: PDColors.primary,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}