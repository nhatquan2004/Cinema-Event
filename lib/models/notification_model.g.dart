// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Notification _$NotificationFromJson(Map<String, dynamic> json) => Notification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      receivedAt: DateTime.parse(json['received_at'] as String),
      isRead: json['is_read'] as bool,
      type: json['type'] as String,
      linkData: json['link_data'] == null
          ? null
          : LinkData.fromJson(json['link_data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NotificationToJson(Notification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'body': instance.body,
      'received_at': instance.receivedAt.toIso8601String(),
      'is_read': instance.isRead,
      'type': instance.type,
      'link_data': instance.linkData,
    };

LinkData _$LinkDataFromJson(Map<String, dynamic> json) => LinkData(
      type: json['type'] as String?,
      id: json['id'] as String?,
      bookingId: json['booking_id'] as String?,
      bookingCode: json['booking_code'] as String?,
      movieId: json['movie_id'] as String?,
      showtimeId: json['showtime_id'] as String?,
      showTime: json['show_time'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
    );

Map<String, dynamic> _$LinkDataToJson(LinkData instance) => <String, dynamic>{
      'type': instance.type,
      'id': instance.id,
      'booking_id': instance.bookingId,
      'booking_code': instance.bookingCode,
      'movie_id': instance.movieId,
      'showtime_id': instance.showtimeId,
      'show_time': instance.showTime,
      'thumbnail_url': instance.thumbnailUrl,
    };
