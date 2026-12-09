import 'dart:async';

import 'package:alcohol_health_app/core/network/api_exception.dart';
import 'package:alcohol_health_app/features/auth/domain/auth_state.dart';
import 'package:alcohol_health_app/features/auth/presentation/auth_controller.dart';
import 'package:alcohol_health_app/features/check_in/presentation/check_in_controller.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:alcohol_health_app/features/goals/presentation/goal_controller.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/heart_rate_controller.dart';
import 'package:alcohol_health_app/features/sleep/presentation/sleep_controller.dart';
import 'package:alcohol_health_app/features/sync/data/sync_service.dart';
import 'package:alcohol_health_app/features/sync/domain/sync_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncController extends Notifier<SyncState> {
  bool _isRunning = false;

  @override
  SyncState build() {
    ref.listen<AuthStatus>(
      authControllerProvider.select((s) => s.status),
      (previous, next) {
        if (previous != AuthStatus.authenticated &&
            next == AuthStatus.authenticated) {
          unawaited(syncNow());
        }
      },
    );

    ref.listen(drinkLogControllerProvider, (_, _) {
      unawaited(refreshPendingCount());
    });
    ref.listen(sleepControllerProvider, (_, _) {
      unawaited(refreshPendingCount());
    });
    ref.listen(heartRateControllerProvider, (_, _) {
      unawaited(refreshPendingCount());
    });
    ref.listen(goalControllerProvider, (_, _) {
      unawaited(refreshPendingCount());
    });
    ref.listen(checkInControllerProvider, (_, _) {
      unawaited(refreshPendingCount());
    });

    unawaited(Future<void>.microtask(refreshPendingCount));
    return const SyncState.initial();
  }

  Future<void> refreshPendingCount() async {
    try {
      final count = await ref.read(syncServiceProvider).countPending();
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(pendingCount: count);
    } catch (_) {
      // Ignore count refresh failures when local store is in an error test state.
    }
  }

  Future<void> syncNow() async {
    if (_isRunning) {
      return;
    }
    _isRunning = true;
    state = state.copyWith(status: SyncStatus.syncing, clearError: true);

    try {
      final outcome = await ref.read(syncServiceProvider).syncAll();
      if (!ref.mounted) {
        return;
      }

      await Future.wait([
        ref.read(drinkLogControllerProvider.notifier).refresh(),
        ref.read(sleepControllerProvider.notifier).refresh(),
        ref.read(heartRateControllerProvider.notifier).refresh(),
        ref.read(goalControllerProvider.notifier).refresh(),
        ref.read(checkInControllerProvider.notifier).refresh(),
      ]);

      if (!ref.mounted) {
        return;
      }

      state = state.copyWith(
        status: outcome.isOffline ? SyncStatus.offline : SyncStatus.synced,
        pendingCount: outcome.pendingRemaining,
        lastSyncedAt: outcome.isOffline ? state.lastSyncedAt : outcome.syncedAt,
        clearError: true,
      );
    } on ApiException catch (error) {
      if (!ref.mounted) {
        return;
      }
      final pending = await _safePendingCount();
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: SyncStatus.error,
        pendingCount: pending,
        errorMessage: error.message,
      );
    } catch (_) {
      if (!ref.mounted) {
        return;
      }
      final pending = await _safePendingCount();
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: SyncStatus.error,
        pendingCount: pending,
        errorMessage: 'Sync failed. Pull to try again.',
      );
    } finally {
      _isRunning = false;
    }
  }

  Future<int> _safePendingCount() async {
    try {
      return await ref.read(syncServiceProvider).countPending();
    } catch (_) {
      return state.pendingCount;
    }
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);
