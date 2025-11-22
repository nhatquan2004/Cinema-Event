class ShowtimeDetail {
  final String id;
  final Map<String, dynamic> movie;
  final Map<String, dynamic> cinema;
  final Map<String, dynamic> screeningRoom;
  final String showDate;
  final String showTime;
  final int basePrice;
  final String status;
  final List<Seat> seats;

  ShowtimeDetail({
    required this.id,
    required this.movie,
    required this.cinema,
    required this.screeningRoom,
    required this.showDate,
    required this.showTime,
    required this.basePrice,
    required this.status,
    required this.seats,
  });

  factory ShowtimeDetail.fromJson(Map<String, dynamic> json) {
    return ShowtimeDetail(
      id: json['id'],
      movie: json['movie'],
      cinema: json['cinema'],
      screeningRoom: json['screening_room'],
      showDate: json['show_date'],
      showTime: json['show_time'],
      basePrice: json['base_price'],
      status: json['status'] ?? 'available',
      seats: (json['seats'] as List<dynamic>)
          .map((seat) => Seat.fromJson(seat))
          .toList(),
    );
  }
}

class Seat {
  final String id;
  final String row;
  final int number;
  final String seatType;
  final bool isBooked;

  Seat({
    required this.id,
    required this.row,
    required this.number,
    required this.seatType,
    required this.isBooked,
  });

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      id: json['id'],
      row: json['row'],
      number: json['number'],
      seatType: json['seat_type'] ?? 'standard',
      isBooked: json['is_booked'] ?? false,
    );
  }

  String get seatLabel => '$row$number';
}
