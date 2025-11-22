// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventModel _$EventModelFromJson(Map<String, dynamic> json) => EventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      image: json['image'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      venue: json['venue'] as String,
      address: json['address'] as String,
      eventDate: json['event_date'] as String,
      endDate: json['end_date'] as String,
      eventTime: json['event_time'] as String,
      artist: json['artist'] as String,
      duration: json['duration'] as String,
      priceFrom: (json['price_from'] as num).toInt(),
      rating: (json['rating'] as num).toDouble(),
      isFeatured: json['is_featured'] as bool,
      status: json['status'] as String,
      ticketTypes: (json['ticket_types'] as List<dynamic>?)
          ?.map((e) => TicketType.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: (json['notes'] as List<dynamic>?)
          ?.map((e) => EventNote.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$EventModelToJson(EventModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'image': instance.image,
      'description': instance.description,
      'category': instance.category,
      'venue': instance.venue,
      'address': instance.address,
      'event_date': instance.eventDate,
      'end_date': instance.endDate,
      'event_time': instance.eventTime,
      'artist': instance.artist,
      'duration': instance.duration,
      'price_from': instance.priceFrom,
      'rating': instance.rating,
      'is_featured': instance.isFeatured,
      'status': instance.status,
      'ticket_types': instance.ticketTypes,
      'notes': instance.notes,
    };

TicketType _$TicketTypeFromJson(Map<String, dynamic> json) => TicketType(
      id: json['id'] as String,
      ticketName: json['ticket_name'] as String,
      price: (json['price'] as num).toInt(),
      totalQuantity: (json['total_quantity'] as num).toInt(),
      availableQuantity: (json['available_quantity'] as num).toInt(),
    );

Map<String, dynamic> _$TicketTypeToJson(TicketType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ticket_name': instance.ticketName,
      'price': instance.price,
      'total_quantity': instance.totalQuantity,
      'available_quantity': instance.availableQuantity,
    };

EventNote _$EventNoteFromJson(Map<String, dynamic> json) => EventNote(
      noteText: json['note_text'] as String,
      displayOrder: (json['display_order'] as num).toInt(),
    );

Map<String, dynamic> _$EventNoteToJson(EventNote instance) => <String, dynamic>{
      'note_text': instance.noteText,
      'display_order': instance.displayOrder,
    };
