class ReminderSettings {
  const ReminderSettings({
    this.dailyCheckInEnabled = true,
    this.dailyCheckInTime = '21:00',
    this.waterReminderEnabled = false,
    this.waterReminderTime = '20:30',
    this.sleepReminderEnabled = false,
    this.sleepReminderTime = '22:30',
    this.goalProgressEnabled = true,
    this.goalProgressTime = '09:00',
  });

  final bool dailyCheckInEnabled;
  final String dailyCheckInTime;
  final bool waterReminderEnabled;
  final String waterReminderTime;
  final bool sleepReminderEnabled;
  final String sleepReminderTime;
  final bool goalProgressEnabled;
  final String goalProgressTime;

  ReminderSettings copyWith({
    bool? dailyCheckInEnabled,
    String? dailyCheckInTime,
    bool? waterReminderEnabled,
    String? waterReminderTime,
    bool? sleepReminderEnabled,
    String? sleepReminderTime,
    bool? goalProgressEnabled,
    String? goalProgressTime,
  }) {
    return ReminderSettings(
      dailyCheckInEnabled: dailyCheckInEnabled ?? this.dailyCheckInEnabled,
      dailyCheckInTime: dailyCheckInTime ?? this.dailyCheckInTime,
      waterReminderEnabled: waterReminderEnabled ?? this.waterReminderEnabled,
      waterReminderTime: waterReminderTime ?? this.waterReminderTime,
      sleepReminderEnabled: sleepReminderEnabled ?? this.sleepReminderEnabled,
      sleepReminderTime: sleepReminderTime ?? this.sleepReminderTime,
      goalProgressEnabled: goalProgressEnabled ?? this.goalProgressEnabled,
      goalProgressTime: goalProgressTime ?? this.goalProgressTime,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'daily_checkin_enabled': dailyCheckInEnabled,
      'daily_checkin_time': dailyCheckInTime,
      'water_reminder_enabled': waterReminderEnabled,
      'water_reminder_time': waterReminderTime,
      'sleep_reminder_enabled': sleepReminderEnabled,
      'sleep_reminder_time': sleepReminderTime,
      'goal_progress_enabled': goalProgressEnabled,
      'goal_progress_time': goalProgressTime,
    };
  }

  factory ReminderSettings.fromJson(Map<String, Object?> json) {
    return ReminderSettings(
      dailyCheckInEnabled: (json['daily_checkin_enabled'] as bool?) ?? true,
      dailyCheckInTime: (json['daily_checkin_time'] as String?) ?? '21:00',
      waterReminderEnabled: (json['water_reminder_enabled'] as bool?) ?? false,
      waterReminderTime: (json['water_reminder_time'] as String?) ?? '20:30',
      sleepReminderEnabled: (json['sleep_reminder_enabled'] as bool?) ?? false,
      sleepReminderTime: (json['sleep_reminder_time'] as String?) ?? '22:30',
      goalProgressEnabled: (json['goal_progress_enabled'] as bool?) ?? true,
      goalProgressTime: (json['goal_progress_time'] as String?) ?? '09:00',
    );
  }
}
