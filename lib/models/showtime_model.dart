import 'package:json_annotation/json_annotation.dart';

part 'showtime_model.g.dart';

@JsonSerializable()
class ShowtimeModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'movie_id')
  final String movieId;

  @JsonKey(name: 'cinema_id')
  final String cinemaId;

  @JsonKey(name: 'screening_room')
  final String screeningRoom;

  @JsonKey(name: 'show_date')
  final String showDate; // YYYY-MM-DD

  @JsonKey(name: 'show_time')
  final String showTime; // HH:mm

  @JsonKey(name: 'end_time')
  final String? endTime; // HH:mm

  @JsonKey(name: 'available_seats')
  final int availableSeats;

  @JsonKey(name: 'total_seats')
  final int totalSeats;

  @JsonKey(name: 'seats')
  final List<Seat>? seats;

  @JsonKey(name: 'movie')
  final Map<String, dynamic>? movie;

  @JsonKey(name: 'cinema')
  final Map<String, dynamic>? cinema;

  @JsonKey(name: 'price')
  final int? price;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  ShowtimeModel({
    required this.id,
    required this.movieId,
    required this.cinemaId,
    required this.screeningRoom,
    required this.showDate,
    required this.showTime,
    this.endTime,
    required this.availableSeats,
    required this.totalSeats,
    this.seats,
    this.movie,
    this.cinema,
    this.price,
    this.createdAt,
    this.updatedAt,
  });

  factory ShowtimeModel.fromJson(Map<String, dynamic> json) =>
      _$ShowtimeModelFromJson(json);

  Map<String, dynamic> toJson() => _$ShowtimeModelToJson(this);

  ShowtimeModel copyWith({
    String? id,
    String? movieId,
    String? cinemaId,
    String? screeningRoom,
    String? showDate,
    String? showTime,
    String? endTime,
    int? availableSeats,
    int? totalSeats,
    List<Seat>? seats,
    Map<String, dynamic>? movie,
    Map<String, dynamic>? cinema,
    int? price,
    String? createdAt,
    String? updatedAt,
  }) {
    return ShowtimeModel(
      id: id ?? this.id,
      movieId: movieId ?? this.movieId,
      cinemaId: cinemaId ?? this.cinemaId,
      screeningRoom: screeningRoom ?? this.screeningRoom,
      showDate: showDate ?? this.showDate,
      showTime: showTime ?? this.showTime,
      endTime: endTime ?? this.endTime,
      availableSeats: availableSeats ?? this.availableSeats,
      totalSeats: totalSeats ?? this.totalSeats,
      seats: seats ?? this.seats,
      movie: movie ?? this.movie,
      cinema: cinema ?? this.cinema,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'ShowtimeModel(id: $id, date: $showDate, time: $showTime, available: $availableSeats/$totalSeats)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShowtimeModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

@JsonSerializable()
class Seat {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'row')
  final String row;

  @JsonKey(name: 'number')
  final int number;

  @JsonKey(name: 'seat_type')
  final String seatType; // standard, vip, handicap

  @JsonKey(name: 'is_available')
  final bool isAvailable;

  @JsonKey(name: 'price')
  final int? price;

  Seat({
    required this.id,
    required this.row,
    required this.number,
    required this.seatType,
    required this.isAvailable,
    this.price,
  });

  factory Seat.fromJson(Map<String, dynamic> json) => _$SeatFromJson(json);

  Map<String, dynamic> toJson() => _$SeatToJson(this);

  String get seatLabel => '$row$number';

  @override
  String toString() =>
      'Seat($seatLabel - $seatType${isAvailable ? " (Available)" : " (Booked)"})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Seat && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
