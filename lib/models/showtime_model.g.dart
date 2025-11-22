// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'showtime_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShowtimeModel _$ShowtimeModelFromJson(Map<String, dynamic> json) =>
    ShowtimeModel(
      id: json['id'] as String,
      movieId: json['movie_id'] as String,
      cinemaId: json['cinema_id'] as String,
      screeningRoom: json['screening_room'] as String,
      showDate: json['show_date'] as String,
      showTime: json['show_time'] as String,
      endTime: json['end_time'] as String?,
      availableSeats: (json['available_seats'] as num).toInt(),
      totalSeats: (json['total_seats'] as num).toInt(),
      seats: (json['seats'] as List<dynamic>?)
          ?.map((e) => Seat.fromJson(e as Map<String, dynamic>))
          .toList(),
      movie: json['movie'] as Map<String, dynamic>?,
      cinema: json['cinema'] as Map<String, dynamic>?,
      price: (json['price'] as num?)?.toInt(),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$ShowtimeModelToJson(ShowtimeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'movie_id': instance.movieId,
      'cinema_id': instance.cinemaId,
      'screening_room': instance.screeningRoom,
      'show_date': instance.showDate,
      'show_time': instance.showTime,
      'end_time': instance.endTime,
      'available_seats': instance.availableSeats,
      'total_seats': instance.totalSeats,
      'seats': instance.seats,
      'movie': instance.movie,
      'cinema': instance.cinema,
      'price': instance.price,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

Seat _$SeatFromJson(Map<String, dynamic> json) => Seat(
      id: json['id'] as String,
      row: json['row'] as String,
      number: (json['number'] as num).toInt(),
      seatType: json['seat_type'] as String,
      isAvailable: json['is_available'] as bool,
      price: (json['price'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SeatToJson(Seat instance) => <String, dynamic>{
      'id': instance.id,
      'row': instance.row,
      'number': instance.number,
      'seat_type': instance.seatType,
      'is_available': instance.isAvailable,
      'price': instance.price,
    };
