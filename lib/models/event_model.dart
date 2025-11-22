import 'package:json_annotation/json_annotation.dart';

part 'event_model.g.dart';

@JsonSerializable()
class EventModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'title')
  final String title;

  @JsonKey(name: 'image')
  final String image;

  @JsonKey(name: 'description')
  final String description;

  @JsonKey(name: 'category')
  final String category;

  @JsonKey(name: 'venue')
  final String venue;

  @JsonKey(name: 'address')
  final String address;

  @JsonKey(name: 'event_date')
  final String eventDate;

  @JsonKey(name: 'end_date')
  final String endDate;

  @JsonKey(name: 'event_time')
  final String eventTime;

  @JsonKey(name: 'artist')
  final String artist;

  @JsonKey(name: 'duration')
  final String duration;

  @JsonKey(name: 'price_from')
  final int priceFrom;

  @JsonKey(name: 'rating')
  final double rating;

  @JsonKey(name: 'is_featured')
  final bool isFeatured;

  @JsonKey(name: 'status')
  final String status;

  @JsonKey(name: 'ticket_types')
  final List<TicketType>? ticketTypes;

  @JsonKey(name: 'notes')
  final List<EventNote>? notes;

  EventModel({
    required this.id,
    required this.title,
    required this.image,
    required this.description,
    required this.category,
    required this.venue,
    required this.address,
    required this.eventDate,
    required this.endDate,
    required this.eventTime,
    required this.artist,
    required this.duration,
    required this.priceFrom,
    required this.rating,
    required this.isFeatured,
    required this.status,
    this.ticketTypes,
    this.notes,
  });

  /// Factory constructor từ JSON
  factory EventModel.fromJson(Map<String, dynamic> json) =>
      _$EventModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$EventModelToJson(this);

  /// Copy with method
  EventModel copyWith({
    String? id,
    String? title,
    String? image,
    String? description,
    String? category,
    String? venue,
    String? address,
    String? eventDate,
    String? endDate,
    String? eventTime,
    String? artist,
    String? duration,
    int? priceFrom,
    double? rating,
    bool? isFeatured,
    String? status,
    List<TicketType>? ticketTypes,
    List<EventNote>? notes,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      image: image ?? this.image,
      description: description ?? this.description,
      category: category ?? this.category,
      venue: venue ?? this.venue,
      address: address ?? this.address,
      eventDate: eventDate ?? this.eventDate,
      endDate: endDate ?? this.endDate,
      eventTime: eventTime ?? this.eventTime,
      artist: artist ?? this.artist,
      duration: duration ?? this.duration,
      priceFrom: priceFrom ?? this.priceFrom,
      rating: rating ?? this.rating,
      isFeatured: isFeatured ?? this.isFeatured,
      status: status ?? this.status,
      ticketTypes: ticketTypes ?? this.ticketTypes,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'EventModel(id: $id, title: $title, category: $category, status: $status)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          status == other.status;

  @override
  int get hashCode => id.hashCode ^ title.hashCode ^ status.hashCode;
}

/// Ticket Type Model
@JsonSerializable()
class TicketType {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'ticket_name')
  final String ticketName;

  @JsonKey(name: 'price')
  final int price;

  @JsonKey(name: 'total_quantity')
  final int totalQuantity;

  @JsonKey(name: 'available_quantity')
  final int availableQuantity;

  TicketType({
    required this.id,
    required this.ticketName,
    required this.price,
    required this.totalQuantity,
    required this.availableQuantity,
  });

  factory TicketType.fromJson(Map<String, dynamic> json) =>
      _$TicketTypeFromJson(json);

  Map<String, dynamic> toJson() => _$TicketTypeToJson(this);

  TicketType copyWith({
    String? id,
    String? ticketName,
    int? price,
    int? totalQuantity,
    int? availableQuantity,
  }) {
    return TicketType(
      id: id ?? this.id,
      ticketName: ticketName ?? this.ticketName,
      price: price ?? this.price,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
    );
  }

  @override
  String toString() =>
      'TicketType(id: $id, ticketName: $ticketName, price: $price, available: $availableQuantity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TicketType &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ticketName == other.ticketName;

  @override
  int get hashCode => id.hashCode ^ ticketName.hashCode;
}

/// Event Note Model
@JsonSerializable()
class EventNote {
  @JsonKey(name: 'note_text')
  final String noteText;

  @JsonKey(name: 'display_order')
  final int displayOrder;

  EventNote({
    required this.noteText,
    required this.displayOrder,
  });

  factory EventNote.fromJson(Map<String, dynamic> json) =>
      _$EventNoteFromJson(json);

  Map<String, dynamic> toJson() => _$EventNoteToJson(this);

  @override
  String toString() => 'EventNote(order: $displayOrder, text: $noteText)';
}
