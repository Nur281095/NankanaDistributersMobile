import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/app_routes.dart';
import '../../core/theme/theme.dart';

/// Splash Loading — Figma node `1:283` (390×884 reference frame).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _DecorativeBackground(),
          Padding(
            padding: EdgeInsets.only(bottom: 88.39 + bottomInset),
            child: Column(
              children: [
                const SizedBox(height: 32),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LogoTile(),
                        const SizedBox(height: 24),
                        Text(
                          'Nankana Distributors',
                          textAlign: TextAlign.center,
                          style: AppTypography.h1(color: Colors.white).copyWith(
                            letterSpacing: -0.6,
                            height: 32 / 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Opacity(
                            opacity: 0.9,
                            child: Column(
                              children: [
                                Text(
                                  'Order wholesale brands for your',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.input(
                                    color: AppColors.splashSubtitle,
                                  ).copyWith(height: 24 / 16),
                                ),
                                Text(
                                  'shop',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.input(
                                    color: AppColors.splashSubtitle,
                                  ).copyWith(height: 24 / 16),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 24, 0, 32),
                  child: Container(
                    width: 52,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAFB),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                offset: Offset(0, 20),
                blurRadius: 25,
                spreadRadius: -5,
              ),
              BoxShadow(
                color: Color(0x1A000000),
                offset: Offset(0, 8),
                blurRadius: 10,
                spreadRadius: -6,
              ),
            ],
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/images/splash_logo_icon.svg',
              width: 40,
              height: 40,
            ),
          ),
        ),
      ),
    );
  }
}

class _DecorativeBackground extends StatelessWidget {
  const _DecorativeBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.2,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -78,
              top: -176.8,
              child: _BlurredBlob(
                width: 234,
                height: 530.39,
                blurSigma: 50,
              ),
            ),
            Positioned(
              right: -78,
              top: 530.39,
              child: _BlurredBlob(
                width: 195,
                height: 442,
                blurSigma: 60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlurredBlob extends StatelessWidget {
  const _BlurredBlob({
    required this.width,
    required this.height,
    required this.blurSigma,
  });

  final double width;
  final double height;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: blurSigma,
        sigmaY: blurSigma,
      ),
      child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          color: AppColors.splashGlow,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
