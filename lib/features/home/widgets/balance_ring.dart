import 'package:flutter/material.dart';

import '../../../core/constants.dart';

/// A circular progress indicator that animates smoothly and changes colour
/// when the progress crosses the 80 % threshold.  Intended for displaying
/// how much of the monthly limit has been spent.
class BalanceRing extends StatelessWidget {
  final double progress;

  const BalanceRing({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    // Determine the colour based on the progress.
    Color targetColour;
    if (progress < 0.8) {
      targetColour = AppColors.primary;
    } else {
      final t = ((progress - 0.8) / 0.2).clamp(0.0, 1.0);
      targetColour = Color.lerp(AppColors.primary, AppColors.secondary, t)!;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, _) {
        return TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: AppColors.primary, end: targetColour),
          duration: const Duration(milliseconds: 800),
          builder: (context, colour, __) {
            return CircularProgressIndicator(
              value: value,
              strokeWidth: 8,
              backgroundColor: colour!.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(colour),
            );
          },
        );
      },
    );
  }
}