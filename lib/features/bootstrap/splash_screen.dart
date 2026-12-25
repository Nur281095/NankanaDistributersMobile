import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import 'bootstrap_service.dart';

/// Splash Loading — Figma node `1:283` (390×884 reference frame).
///
/// Runs Phase 1 bootstrap: health → settings → session restore → route.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _minDisplay = Duration(milliseconds: 900);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final started = DateTime.now();
    final result = await ref.read(bootstrapServiceProvider).run();

    final elapsed = DateTime.now().difference(started);
    if (elapsed < _minDisplay) {
      await Future<void>.delayed(_minDisplay - elapsed);
    }
    if (!mounted) return;

    switch (result.destination) {
      case BootstrapDestination.offline:
        Navigator.of(context).pushReplacementNamed(AppRoutes.offline);
        return;
      case BootstrapDestination.welcome:
        Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
        return;
      case BootstrapDestination.home:
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        return;
      case BootstrapDestination.changePassword:
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.changePassword,
          arguments: {'forced': true},
        );
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131618),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF35211F), Color(0xFF14191F), Color(0xFF171C35)],
            stops: [0, 0.48, 1],
          ),
        ),
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.asset(
                        'assets/images/al_basit_brand.png',
                        fit: BoxFit.contain,
                        semanticLabel: 'Al Basit Traders, Nankana Sahib',
                      ),
                    ),
                  ),
                ),
              ),
              const Positioned(
                bottom: 48,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFE8AA56),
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
}
