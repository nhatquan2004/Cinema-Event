// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingModel _$BookingModelFromJson(Map<String, dynamic> json) => BookingModel(
      id: json['id'] as String,
      bookingCode: json['booking_code'] as String,
      userId: json['user_id'] as String,
      type: json['type'] as String,
      movieId: json['movie_id'] as String?,
      eventId: json['event_id'] as String?,
      seats:
          (json['seats'] as List<dynamic>?)?.map((e) => e as String).toList(),
      tickets: (json['tickets'] as List<dynamic>?)
          ?.map((e) => BookingTicket.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toInt(),
      serviceFee: (json['service_fee'] as num).toInt(),
      discountAmount: (json['discount_amount'] as num?)?.toInt(),
      totalAmount: (json['total_amount'] as num).toInt(),
      paymentMethod: json['payment_method'] as String,
      paymentStatus: json['payment_status'] as String,
      bookingStatus: json['booking_status'] as String,
      bookingDate: json['booking_date'] as String,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$BookingModelToJson(BookingModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'booking_code': instance.bookingCode,
      'user_id': instance.userId,
      'type': instance.type,
      'movie_id': instance.movieId,
      'event_id': instance.eventId,
      'seats': instance.seats,
      'tickets': instance.tickets,
      'subtotal': instance.subtotal,
      'service_fee': instance.serviceFee,
      'discount_amount': instance.discountAmount,
      'total_amount': instance.totalAmount,
      'payment_method': instance.paymentMethod,
      'payment_status': instance.paymentStatus,
      'booking_status': instance.bookingStatus,
      'booking_date': instance.bookingDate,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

BookingTicket _$BookingTicketFromJson(Map<String, dynamic> json) =>
    BookingTicket(
      ticketTypeId: json['ticket_type_id'] as String,
      ticketName: json['ticket_name'] as String,
      quantity: (json['quantity'] as num).toInt(),
      pricePerTicket: (json['price_per_ticket'] as num).toInt(),
      subtotal: (json['subtotal'] as num).toInt(),
    );

Map<String, dynamic> _$BookingTicketToJson(BookingTicket instance) =>
    <String, dynamic>{
      'ticket_type_id': instance.ticketTypeId,
      'ticket_name': instance.ticketName,
      'quantity': instance.quantity,
      'price_per_ticket': instance.pricePerTicket,
      'subtotal': instance.subtotal,
    };
