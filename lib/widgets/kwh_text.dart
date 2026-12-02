import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';

/// Angka energi bergaya readout meteran: angka mono + satuan kWh kecil.
class KwhText extends StatelessWidget {
  final double value;
  final double size;
  final Color color;
  final Color unitColor;

  const KwhText(
    this.value, {
    super.key,
    this.size = 16,
    this.color = AppColors.ink,
    this.unitColor = AppColors.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: Fmt.kwh(value),
            style: readoutStyle(size, color: color),
          ),
          TextSpan(
            text: ' kWh',
            style: readoutStyle(size * 0.62, color: unitColor),
          ),
        ],
      ),
      maxLines: 1,
    );
  }
}
