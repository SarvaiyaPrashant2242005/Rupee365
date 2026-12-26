import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Displays the official Rupee365 logo asset inside a rounded frame.
class Rupee365Logo extends StatelessWidget {
  const Rupee365Logo({super.key, this.size = 64});

  final double size;

  static const String assetPath = 'assets/icons/rupee365_logo.png';

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.24);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: AppColors.forestGreen,
            alignment: Alignment.center,
            child: Text(
              '₹',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: size * 0.54,
                fontWeight: FontWeight.w800,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
