import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class HomeDashboardSkeleton extends StatelessWidget {
  const HomeDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final shimmerColor =
        Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.6,
            );

    return Column(
      key: const Key('home_dashboard_skeleton'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SkeletonBox(height: 210, color: shimmerColor),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: _SkeletonBox(height: 132, color: shimmerColor)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _SkeletonBox(height: 132, color: shimmerColor)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _SkeletonBox(height: 76, color: shimmerColor),
        const SizedBox(height: AppSpacing.sm),
        _SkeletonBox(height: 76, color: shimmerColor),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.height,
    required this.color,
  });

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
