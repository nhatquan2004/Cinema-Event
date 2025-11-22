// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TicketModel _$TicketModelFromJson(Map<String, dynamic> json) => TicketModel(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      ticketName: json['ticket_name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toInt(),
      totalQuantity: (json['total_quantity'] as num).toInt(),
      availableQuantity: (json['available_quantity'] as num).toInt(),
      soldQuantity: (json['sold_quantity'] as num).toInt(),
      benefits: (json['benefits'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$TicketModelToJson(TicketModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'event_id': instance.eventId,
      'ticket_name': instance.ticketName,
      'description': instance.description,
      'price': instance.price,
      'total_quantity': instance.totalQuantity,
      'available_quantity': instance.availableQuantity,
      'sold_quantity': instance.soldQuantity,
      'benefits': instance.benefits,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
