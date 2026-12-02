import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Logo SmartEnergy: panel gelap seperti meteran, dengan petir amber.
class AppMark extends StatelessWidget {
  final double size;
  const AppMark({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.meterPanel,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(
        Icons.bolt_rounded,
        color: AppColors.meterDigit,
        size: size * 0.6,
      ),
    );
  }
}
