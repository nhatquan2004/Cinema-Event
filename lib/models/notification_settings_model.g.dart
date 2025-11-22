// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSettings _$NotificationSettingsFromJson(
        Map<String, dynamic> json) =>
    NotificationSettings(
      movieReminderMinutes: (json['movie_reminder_minutes'] as num).toInt(),
      enableNewReleases: json['enable_new_releases'] as bool,
      enablePromotions: json['enable_promotions'] as bool,
      enableEventReminders: json['enable_event_reminders'] as bool,
    );

Map<String, dynamic> _$NotificationSettingsToJson(
        NotificationSettings instance) =>
    <String, dynamic>{
      'movie_reminder_minutes': instance.movieReminderMinutes,
      'enable_new_releases': instance.enableNewReleases,
      'enable_promotions': instance.enablePromotions,
      'enable_event_reminders': instance.enableEventReminders,
    };
