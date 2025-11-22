import 'package:json_annotation/json_annotation.dart';

part 'notification_settings_model.g.dart';

@JsonSerializable()
class NotificationSettings {
  @JsonKey(name: 'movie_reminder_minutes')
  final int movieReminderMinutes;

  @JsonKey(name: 'enable_new_releases')
  final bool enableNewReleases;

  @JsonKey(name: 'enable_promotions')
  final bool enablePromotions;

  @JsonKey(name: 'enable_event_reminders')
  final bool enableEventReminders;

  NotificationSettings({
    required this.movieReminderMinutes,
    required this.enableNewReleases,
    required this.enablePromotions,
    required this.enableEventReminders,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsToJson(this);

  NotificationSettings copyWith({
    int? movieReminderMinutes,
    bool? enableNewReleases,
    bool? enablePromotions,
    bool? enableEventReminders,
  }) {
    return NotificationSettings(
      movieReminderMinutes: movieReminderMinutes ?? this.movieReminderMinutes,
      enableNewReleases: enableNewReleases ?? this.enableNewReleases,
      enablePromotions: enablePromotions ?? this.enablePromotions,
      enableEventReminders: enableEventReminders ?? this.enableEventReminders,
    );
  }
}
