class Movie {
  final String name;
  final String imageUrl;
  final double rating;
  final String duration;
  final String type;
  final String label;
  final String genre;
  final String releaseDate;
  final String description;
  final String director;
  final List<String> actors;
  final String trailerUrl;

  const Movie({
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.duration,
    required this.type,
    required this.label,
    required this.genre,
    required this.releaseDate,
    required this.description,
    required this.director,
    required this.actors,
    required this.trailerUrl,
  });

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      name: map['name'] ?? '',
      imageUrl: map['img'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      duration: map['duration'] ?? '',
      type: map['type'] ?? '',
      label: map['label'] ?? '',
      genre: map['genre'] ?? '',
      releaseDate: map['releaseDate'] ?? '',
      description: map['description'] ?? '',
      director: map['director'] ?? '',
      actors: List<String>.from(map['actors'] ?? []),
      trailerUrl: map['trailerUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'img': imageUrl,
      'rating': rating,
      'duration': duration,
      'type': type,
      'label': label,
      'genre': genre,
      'releaseDate': releaseDate,
      'description': description,
      'director': director,
      'actors': actors,
      'trailerUrl': trailerUrl,
    };
  }
}
