import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../backend/pd_firebase_service.dart';
import '../../config/pd_admin_config.dart';
import '../../design_system/tokens/pd_colors.dart';
import '../../design_system/tokens/pd_spacing.dart';
import '../../design_system/widgets/pd_app_bar.dart';
import '../../design_system/widgets/pd_button.dart';
import '../../design_system/widgets/pd_text_field.dart';
import '../../models/pd_user.dart';
import '../../models/pd_user_profile.dart';
import '../../state/pd_app_scope.dart';
import '../admin/admin_shell_screen.dart';

class AdminEmailLoginScreen extends StatefulWidget {
  const AdminEmailLoginScreen({super.key});

  @override
  State<AdminEmailLoginScreen> createState() => _AdminEmailLoginScreenState();
}

class _AdminEmailLoginScreenState extends State<AdminEmailLoginScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController(
    text: PDAdminConfig.adminEmail,
  );
  final TextEditingController passwordController = TextEditingController();

  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  bool isLoading = false;
  String? errorMessage;
  bool _isCreatingUser = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final bool isValid = formKey.currentState?.validate() ?? false;

    if (!isValid) {
      setState(() => autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' && kDebugMode) {
        setState(() => _isCreatingUser = true);

        try {
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text,
          );
        } catch (createError) {
          if (!mounted) return;
          setState(() {
            errorMessage = _errorMessage(createError);
            isLoading = false;
            _isCreatingUser = false;
          });
          return;
        }

        setState(() => _isCreatingUser = false);
      } else {
        if (!mounted) return;
        setState(() {
          errorMessage = _errorMessage(e);
          isLoading = false;
        });
        return;
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage = _errorMessage(error);
        isLoading = false;
      });
      return;
    }

    if (!mounted) return;

    try {
      final User firebaseUser = FirebaseAuth.instance.currentUser!;
      final String authUid = firebaseUser.uid;

      PDUserProfile? existingProfile;
      try {
        final authDoc = await PDFirebaseService.getAuthUserByUid(authUid);

        if (authDoc != null && authDoc['userId']?.toString().isNotEmpty == true) {
          existingProfile = await PDFirebaseService.getUserProfile(
            authDoc['userId'].toString(),
          );
        }
      } catch (_) {}

      if (!mounted) return;

      final appState = PDAppScope.read(context);

      if (existingProfile != null && existingProfile.isAdmin) {
        await appState.login(
          name: existingProfile.name,
          phone: existingProfile.phone,
          role: PDUser.adminRole,
        );
      } else {
        final String adminPhone = PDAdminConfig.allowedAdminPhones.last;

        await appState.login(
          name: 'Admin',
          phone: adminPhone,
          role: PDUser.adminRole,
        );
      }

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const AdminShellScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage = _errorMessage(error);
        isLoading = false;
      });
    }
  }

  String _errorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'Admin account not found. It must be created first in Firebase Console.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Invalid email or password.';
        case 'invalid-email':
          return 'Invalid email format.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait and try again.';
        default:
          return error.message ?? 'Admin login failed.';
      }
    }

    return error.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PDAppBar(
        title: 'Admin Sign In',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          autovalidateMode: autovalidateMode,
          child: ListView(
            padding: const EdgeInsets.all(PDSpacing.lg),
            children: [
              const SizedBox(height: PDSpacing.xl),
              const Icon(
                Icons.admin_panel_settings_rounded,
                color: PDColors.primary,
                size: 64,
              ),
              const SizedBox(height: PDSpacing.lg),
              Text(
                'Admin Login',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: PDSpacing.sm),
              Text(
                'Sign in with the designated admin email and password.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: PDColors.textSecondary,
                ),
              ),
              const SizedBox(height: PDSpacing.xxl),
              PDTextField(
                label: 'Admin Email',
                hint: 'admin@example.com',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: PDSpacing.md),
              PDTextField(
                label: 'Password',
                hint: 'Enter password',
                controller: passwordController,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: PDSpacing.xl),
              PDButton(
                label: _isCreatingUser
                    ? 'Creating account...'
                    : isLoading
                        ? 'Signing in...'
                        : 'Sign In',
                icon: const Icon(Icons.login_rounded, size: 20),
                isLoading: isLoading || _isCreatingUser,
                onPressed: (isLoading || _isCreatingUser) ? null : _signIn,
              ),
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
              const SizedBox(height: PDSpacing.xl),
              Container(
                padding: const EdgeInsets.all(PDSpacing.md),
                decoration: BoxDecoration(
                  color: PDColors.infoLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PDColors.info),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'First time setup (one-time):',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: PDColors.info,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Go to Firebase Console → Authentication → Add user.\n'
                      'Email: aunsyedsyed@gmail.com\n'
                      'Set your own password.\n\n'
                      'In debug/emulator mode, the account is created automatically with the password you enter.',
                      style: TextStyle(
                        fontSize: 12,
                        color: PDColors.info,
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
