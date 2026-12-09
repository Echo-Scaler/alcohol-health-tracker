enum SyncStatus {
  idle,
  syncing,
  synced,
  offline,
  error,
}

class SyncState {
  const SyncState({
    required this.status,
    this.pendingCount = 0,
    this.lastSyncedAt,
    this.errorMessage,
  });

  const SyncState.initial()
      : status = SyncStatus.idle,
        pendingCount = 0,
        lastSyncedAt = null,
        errorMessage = null;

  final SyncStatus status;
  final int pendingCount;
  final DateTime? lastSyncedAt;
  final String? errorMessage;

  SyncState copyWith({
    SyncStatus? status,
    int? pendingCount,
    DateTime? lastSyncedAt,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SyncState(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
