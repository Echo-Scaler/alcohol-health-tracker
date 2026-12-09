import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Minimalist geometric wellness monogram used on Branded Splash & Auth screens.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 48,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? AppColors.primaryBotanicalLight.withValues(alpha: 0.16)
        : AppColors.primaryBotanical;
    final fg = isDark ? AppColors.primaryBotanicalLight : Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: isDark
              ? AppColors.primaryBotanicalLight.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.water_drop_outlined,
        color: fg,
        size: size * 0.50,
      ),
    );
  }
}
