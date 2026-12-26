import 'package:flutter/material.dart';

import '../../app/theme/app_dimensions.dart';

/// Shared breakpoints for mobile, tablet, and desktop/web layouts.
abstract final class AppBreakpoints {
  static const double tablet = 600;
  static const double rail = 840;
  static const double desktop = 1000;
  static const double wideContentMaxWidth = 1240;
  static const double formMaxWidth = 720;
}

/// Centers content horizontally with a maximum width and adaptive padding.
class AppResponsiveContainer extends StatelessWidget {
  const AppResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.formMaxWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width >= AppBreakpoints.tablet
        ? AppDimensions.space24
        : AppDimensions.screenPadding;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding:
              padding ?? EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: child,
        ),
      ),
    );
  }
}
