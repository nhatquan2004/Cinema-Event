import 'package:json_annotation/json_annotation.dart';

part 'movie_model.g.dart';

@JsonSerializable()
class MovieModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'img')
  final String img;

  @JsonKey(name: 'description')
  final String description;

  @JsonKey(name: 'genre')
  final String genre;

  @JsonKey(name: 'duration')
  final String duration;

  @JsonKey(name: 'label')
  final String label;

  @JsonKey(name: 'director')
  final String director;

  @JsonKey(name: 'cast')
  final String cast;

  @JsonKey(name: 'start_date')
  final String startDate;

  @JsonKey(name: 'end_date')
  final String endDate;

  @JsonKey(name: 'rating')
  final double rating;

  @JsonKey(name: 'is_featured')
  final bool isFeatured;

  @JsonKey(name: 'status')
  final String status;

  @JsonKey(name: 'trailer_url')
  final String trailerUrl;

  MovieModel({
    required this.id,
    required this.name,
    required this.img,
    required this.description,
    required this.genre,
    required this.duration,
    required this.label,
    required this.director,
    required this.cast,
    required this.startDate,
    required this.endDate,
    required this.rating,
    required this.isFeatured,
    required this.status,
    required this.trailerUrl,
  });

  /// Factory constructor từ JSON
  factory MovieModel.fromJson(Map<String, dynamic> json) =>
      _$MovieModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$MovieModelToJson(this);

  /// Copy with method để tạo copy với các field được override
  MovieModel copyWith({
    String? id,
    String? name,
    String? img,
    String? description,
    String? genre,
    String? duration,
    String? label,
    String? director,
    String? cast,
    String? startDate,
    String? endDate,
    double? rating,
    bool? isFeatured,
    String? status,
    String? trailerUrl,
  }) {
    return MovieModel(
      id: id ?? this.id,
      name: name ?? this.name,
      img: img ?? this.img,
      description: description ?? this.description,
      genre: genre ?? this.genre,
      duration: duration ?? this.duration,
      label: label ?? this.label,
      director: director ?? this.director,
      cast: cast ?? this.cast,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rating: rating ?? this.rating,
      isFeatured: isFeatured ?? this.isFeatured,
      status: status ?? this.status,
      trailerUrl: trailerUrl ?? this.trailerUrl,
    );
  }

  @override
  String toString() {
    return 'MovieModel(id: $id, name: $name, rating: $rating, status: $status)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovieModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          status == other.status;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ status.hashCode;
}
