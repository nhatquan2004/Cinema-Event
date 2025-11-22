import 'package:json_annotation/json_annotation.dart';

part 'notification_model.g.dart';

@JsonSerializable()
class Notification {
  final String id;
  final String title;
  final String body;

  @JsonKey(name: 'received_at')
  final DateTime receivedAt;

  @JsonKey(name: 'is_read')
  final bool isRead;

  final String type;

  @JsonKey(name: 'link_data')
  final LinkData? linkData;

  Notification({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    required this.isRead,
    required this.type,
    this.linkData,
  });

  factory Notification.fromJson(Map<String, dynamic> json) =>
      _$NotificationFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$NotificationToJson(this);
    // ✅ Ensure link_data is properly serialized as Map
    if (linkData != null) {
      json['link_data'] = linkData!.toJson();
    }
    return json;
  }

  Notification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? receivedAt,
    bool? isRead,
    String? type,
    LinkData? linkData,
  }) {
    return Notification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      receivedAt: receivedAt ?? this.receivedAt,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      linkData: linkData ?? this.linkData,
    );
  }
}

@JsonSerializable()
class LinkData {
  final String? type;
  final String? id;
  
  // Additional fields for movie reminders
  @JsonKey(name: 'booking_id')
  final String? bookingId;
  
  @JsonKey(name: 'booking_code')
  final String? bookingCode;
  
  @JsonKey(name: 'movie_id')
  final String? movieId;
  
  @JsonKey(name: 'showtime_id')
  final String? showtimeId;
  
  @JsonKey(name: 'show_time')
  final String? showTime;
  
  // ✅ ADD: Movie poster URL for display
  @JsonKey(name: 'thumbnail_url')
  final String? thumbnailUrl;

  LinkData({
    this.type,
    this.id,
    this.bookingId,
    this.bookingCode,
    this.movieId,
    this.showtimeId,
    this.showTime,
    this.thumbnailUrl,  // ✅ ADD
  });

  factory LinkData.fromJson(Map<String, dynamic> json) =>
      _$LinkDataFromJson(json);

  Map<String, dynamic> toJson() => _$LinkDataToJson(this);

  LinkData copyWith({
    String? type,
    String? id,
    String? bookingId,
    String? bookingCode,
    String? movieId,
    String? showtimeId,
    String? showTime,
    String? thumbnailUrl,  // ✅ ADD
  }) {
    return LinkData(
      type: type ?? this.type,
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      bookingCode: bookingCode ?? this.bookingCode,
      movieId: movieId ?? this.movieId,
      showtimeId: showtimeId ?? this.showtimeId,
      showTime: showTime ?? this.showTime,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,  // ✅ ADD
    );
  }
}
