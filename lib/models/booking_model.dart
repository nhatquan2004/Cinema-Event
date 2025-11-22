import 'package:json_annotation/json_annotation.dart';

part 'booking_model.g.dart';

@JsonSerializable()
class BookingModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'booking_code')
  final String bookingCode;

  @JsonKey(name: 'user_id')
  final String userId;

  @JsonKey(name: 'type')
  final String type; // movie, event

  @JsonKey(name: 'movie_id')
  final String? movieId;

  @JsonKey(name: 'event_id')
  final String? eventId;

  @JsonKey(name: 'seats')
  final List<String>? seats;

  @JsonKey(name: 'tickets')
  final List<BookingTicket>? tickets;

  @JsonKey(name: 'subtotal')
  final int subtotal;

  @JsonKey(name: 'service_fee')
  final int serviceFee;

  @JsonKey(name: 'discount_amount')
  final int? discountAmount;

  @JsonKey(name: 'total_amount')
  final int totalAmount;

  @JsonKey(name: 'payment_method')
  final String paymentMethod; // momo, zalopay, vnpay, banking

  @JsonKey(name: 'payment_status')
  final String paymentStatus; // pending, completed, failed

  @JsonKey(name: 'booking_status')
  final String bookingStatus; // pending, confirmed, used, cancelled

  @JsonKey(name: 'booking_date')
  final String bookingDate;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  BookingModel({
    required this.id,
    required this.bookingCode,
    required this.userId,
    required this.type,
    this.movieId,
    this.eventId,
    this.seats,
    this.tickets,
    required this.subtotal,
    required this.serviceFee,
    this.discountAmount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.bookingStatus,
    required this.bookingDate,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookingModelToJson(this);

  BookingModel copyWith({
    String? id,
    String? bookingCode,
    String? userId,
    String? type,
    String? movieId,
    String? eventId,
    List<String>? seats,
    List<BookingTicket>? tickets,
    int? subtotal,
    int? serviceFee,
    int? discountAmount,
    int? totalAmount,
    String? paymentMethod,
    String? paymentStatus,
    String? bookingStatus,
    String? bookingDate,
    String? createdAt,
    String? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      movieId: movieId ?? this.movieId,
      eventId: eventId ?? this.eventId,
      seats: seats ?? this.seats,
      tickets: tickets ?? this.tickets,
      subtotal: subtotal ?? this.subtotal,
      serviceFee: serviceFee ?? this.serviceFee,
      discountAmount: discountAmount ?? this.discountAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      bookingDate: bookingDate ?? this.bookingDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'BookingModel(id: $id, code: $bookingCode, type: $type, status: $bookingStatus)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

@JsonSerializable()
class BookingTicket {
  @JsonKey(name: 'ticket_type_id')
  final String ticketTypeId;

  @JsonKey(name: 'ticket_name')
  final String ticketName;

  @JsonKey(name: 'quantity')
  final int quantity;

  @JsonKey(name: 'price_per_ticket')
  final int pricePerTicket;

  @JsonKey(name: 'subtotal')
  final int subtotal;

  BookingTicket({
    required this.ticketTypeId,
    required this.ticketName,
    required this.quantity,
    required this.pricePerTicket,
    required this.subtotal,
  });

  factory BookingTicket.fromJson(Map<String, dynamic> json) =>
      _$BookingTicketFromJson(json);

  Map<String, dynamic> toJson() => _$BookingTicketToJson(this);

  @override
  String toString() => 'BookingTicket($ticketName x$quantity - $subtotal VND)';
}
