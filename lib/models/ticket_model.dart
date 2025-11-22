import 'package:json_annotation/json_annotation.dart';

part 'ticket_model.g.dart';

@JsonSerializable()
class TicketModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'event_id')
  final String eventId;

  @JsonKey(name: 'ticket_name')
  final String ticketName;

  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'price')
  final int price; // VND

  @JsonKey(name: 'total_quantity')
  final int totalQuantity;

  @JsonKey(name: 'available_quantity')
  final int availableQuantity;

  @JsonKey(name: 'sold_quantity')
  final int soldQuantity;

  @JsonKey(name: 'benefits')
  final List<String>? benefits;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  TicketModel({
    required this.id,
    required this.eventId,
    required this.ticketName,
    this.description,
    required this.price,
    required this.totalQuantity,
    required this.availableQuantity,
    required this.soldQuantity,
    this.benefits,
    this.createdAt,
    this.updatedAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) =>
      _$TicketModelFromJson(json);

  Map<String, dynamic> toJson() => _$TicketModelToJson(this);

  TicketModel copyWith({
    String? id,
    String? eventId,
    String? ticketName,
    String? description,
    int? price,
    int? totalQuantity,
    int? availableQuantity,
    int? soldQuantity,
    List<String>? benefits,
    String? createdAt,
    String? updatedAt,
  }) {
    return TicketModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      ticketName: ticketName ?? this.ticketName,
      description: description ?? this.description,
      price: price ?? this.price,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      soldQuantity: soldQuantity ?? this.soldQuantity,
      benefits: benefits ?? this.benefits,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Kiểm tra có vé còn không
  bool get hasAvailableTickets => availableQuantity > 0;

  /// Tính phần trăm vé đã bán
  double get sellPercentage =>
      totalQuantity > 0 ? (soldQuantity / totalQuantity) * 100 : 0;

  @override
  String toString() =>
      'TicketModel($ticketName - $price VND, available: $availableQuantity/$totalQuantity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TicketModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
