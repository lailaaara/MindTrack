import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Shared multi-layered forest emerald gradient background used across all screens.
class AppGradientBackground extends StatelessWidget {
  final Widget child;

  const AppGradientBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Subscribe to Theme changes so Light/Dark switch updates immediately
    Theme.of(context);
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight,
            AppColors.backgroundLight,
            AppColors.background,
            AppColors.backgroundDark,
          ],
          stops: const [0.0, 0.36, 0.70, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top-right soft emerald-mint ambient aurora glow
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.88, -0.78),
                  radius: 1.05,
                  colors: [
                    AppColors.accentEmerald.withAlpha(AppColors.isDark ? 52 : 30),
                    AppColors.accentMint.withAlpha(AppColors.isDark ? 18 : 15),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),
          ),
          // Lower-left subtle mint atmospheric mist for depth near cards & navbar
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.90, 0.65),
                  radius: 0.95,
                  colors: [
                    AppColors.accentMint.withAlpha(AppColors.isDark ? 26 : 20),
                    AppColors.backgroundLight.withAlpha(AppColors.isDark ? 35 : 20),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
