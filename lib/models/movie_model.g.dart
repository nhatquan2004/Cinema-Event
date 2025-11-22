// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovieModel _$MovieModelFromJson(Map<String, dynamic> json) => MovieModel(
      id: json['id'] as String,
      name: json['name'] as String,
      img: json['img'] as String,
      description: json['description'] as String,
      genre: json['genre'] as String,
      duration: json['duration'] as String,
      label: json['label'] as String,
      director: json['director'] as String,
      cast: json['cast'] as String,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      rating: (json['rating'] as num).toDouble(),
      isFeatured: json['is_featured'] as bool,
      status: json['status'] as String,
      trailerUrl: json['trailer_url'] as String,
    );

Map<String, dynamic> _$MovieModelToJson(MovieModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'img': instance.img,
      'description': instance.description,
      'genre': instance.genre,
      'duration': instance.duration,
      'label': instance.label,
      'director': instance.director,
      'cast': instance.cast,
      'start_date': instance.startDate,
      'end_date': instance.endDate,
      'rating': instance.rating,
      'is_featured': instance.isFeatured,
      'status': instance.status,
      'trailer_url': instance.trailerUrl,
    };
