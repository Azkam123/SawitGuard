// lib/screens/splash/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/animated_logo.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Logo muncul dan mengapung, lalu pecah jadi partikel dan menyatu lagi
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    _burst.forward();
    await Future.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;
    var loggedIn = false;
    try {
      loggedIn = context.read<AuthProvider>().isLoggedIn;
    } catch (e) {
      debugPrint('SplashScreen navigation fallback: $e');
    }
    Navigator.pushReplacementNamed(context, loggedIn ? '/dashboard' : '/login');
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedLogo(burst: _burst),
            const SizedBox(height: 28),
            // Tempatnya sudah dipesan sejak awal agar logo tidak bergeser
            FadeTransition(
              opacity: CurvedAnimation(
                parent: _burst,
                curve: const Interval(0.55, 1),
              ),
              child: Column(
                children: [
                  Text(
                    'SawitGuard',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Penjaga perimeter kebun sawit',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
