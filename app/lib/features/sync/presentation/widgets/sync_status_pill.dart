import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/sync/domain/sync_state.dart';
import 'package:alcohol_health_app/features/sync/presentation/sync_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncStatusPill extends ConsumerWidget {
  const SyncStatusPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncControllerProvider);
    final theme = Theme.of(context);

    final (label, icon, accent) = switch (syncState.status) {
      SyncStatus.syncing => (
          'Syncing',
          Icons.sync_rounded,
          theme.colorScheme.primary,
        ),
      SyncStatus.offline => (
          syncState.pendingCount > 0
              ? 'Offline (${syncState.pendingCount})'
              : 'Offline',
          Icons.cloud_off_rounded,
          theme.colorScheme.onSurfaceVariant,
        ),
      SyncStatus.error => (
          'Retry',
          Icons.sync_problem_rounded,
          theme.colorScheme.error,
        ),
      SyncStatus.synced => (
          syncState.pendingCount > 0
              ? 'Pending (${syncState.pendingCount})'
              : 'Synced',
          syncState.pendingCount > 0
              ? Icons.cloud_upload_outlined
              : Icons.cloud_done_outlined,
          syncState.pendingCount > 0
              ? AppColors.alcoholAmber
              : AppColors.primaryTeal,
        ),
      SyncStatus.idle => (
          syncState.pendingCount > 0
              ? 'Pending (${syncState.pendingCount})'
              : 'Sync',
          syncState.pendingCount > 0
              ? Icons.cloud_upload_outlined
              : Icons.cloud_queue_rounded,
          syncState.pendingCount > 0
              ? AppColors.alcoholAmber
              : theme.colorScheme.onSurfaceVariant,
        ),
    };

    return Tooltip(
      message: syncState.errorMessage ?? 'Tap to sync with server',
      child: InkWell(
        key: const Key('sync_status_pill'),
        borderRadius: BorderRadius.circular(20),
        onTap: syncState.status == SyncStatus.syncing
            ? null
            : () => ref.read(syncControllerProvider.notifier).syncNow(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.24)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (syncState.status == SyncStatus.syncing)
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: accent,
                    ),
                  )
                else
                  Icon(icon, size: 15, color: accent),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
