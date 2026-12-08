import 'package:alcohol_health_app/features/home/data/sample_home_dashboard_data.dart';
import 'package:alcohol_health_app/features/home/domain/home_dashboard_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the Home Dashboard state using sample data only in Phase 04.
///
/// Keeping state in Riverpod ensures UI widgets contain zero business logic
/// and makes switching to local SQLite + API sync seamless in later phases.
class HomeDashboardNotifier extends Notifier<AsyncValue<HomeDashboardData>> {
  @override
  AsyncValue<HomeDashboardData> build() {
    return AsyncData(SampleHomeDashboardData.populated());
  }

  void reloadSample() {
    state = AsyncData(SampleHomeDashboardData.populated());
  }
}

final homeDashboardProvider =
    NotifierProvider<HomeDashboardNotifier, AsyncValue<HomeDashboardData>>(
  HomeDashboardNotifier.new,
);
