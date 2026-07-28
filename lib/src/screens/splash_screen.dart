import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../design_system/tokens/pd_colors.dart';
import '../design_system/tokens/pd_spacing.dart';
import '../state/pd_app_scope.dart';
import 'auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_started) {
      _started = true;

      SchedulerBinding.instance.addPostFrameCallback((_) {
        _bootstrapApp();
      });
    }
  }

  Future<void> _bootstrapApp() async {
    final appState = PDAppScope.read(context);

    await Future.wait([
      appState.load(),
      Future.delayed(const Duration(milliseconds: 1400)),
    ]);

    if (!mounted) return;

    Widget nextScreen = const LoginScreen();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          icon: const Icon(
            Icons.local_offer_rounded,
            color: PDColors.primary,
            size: 48,
          ),
          title: const Text('Special Offer!'),
          content: const Text(
            'Get 20% OFF on your first water tank delivery order!\n\n'
            'Limited time offer — book now and save.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Maybe Later'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK, Got It!'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => nextScreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PDColors.primary,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(PDSpacing.xxl),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              PDColors.primary,
              PDColors.secondary,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: PDColors.white.withOpacity(0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: PDColors.white.withOpacity(0.30),
                ),
              ),
              child: const Icon(
                Icons.local_shipping_rounded,
                size: 56,
                color: PDColors.white,
              ),
            ),
            const SizedBox(height: PDSpacing.xl),
            Text(
              'Paani Dost',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: PDColors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: PDSpacing.sm),
            Text(
              'Water tank delivery marketplace',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: PDColors.white.withOpacity(0.90),
              ),
            ),
            const SizedBox(height: PDSpacing.xxl),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: PDColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}