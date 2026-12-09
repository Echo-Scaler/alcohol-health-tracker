import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// 2026 Warm Editorial Bento Surface primitive with concentric radii,
/// hairline luminance border, and ultra-soft ambient depth in light mode.
class BentoSurface extends StatelessWidget {
  const BentoSurface({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.radius = AppRadii.card,
    this.accentTint,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? accentTint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseSurface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final decoration = BoxDecoration(
      color: accentTint == null ? baseSurface : null,
      gradient: accentTint != null
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  accentTint!.withValues(alpha: isDark ? 0.14 : 0.08),
                  baseSurface,
                ),
                baseSurface,
              ],
            )
          : null,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: isDark
          ? null
          : const [
              BoxShadow(
                color: Color(0x0A141B17),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
              BoxShadow(
                color: Color(0x05141B17),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Uppercase tracked editorial kicker label (Behance / Oura 2026 style).
class EditorialKicker extends StatelessWidget {
  const EditorialKicker(
    this.text, {
    super.key,
    this.color,
  });

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 1.15,
        color: color ?? theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
