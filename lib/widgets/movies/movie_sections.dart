// lib/widgets/movies/movie_sections.dart - FIXED
// ✅ FIX: Change 'img' to 'image' to match API response

import 'package:flutter/material.dart';

import '../../models/movie_data.dart';
import '../../utils/colors.dart';
import 'movie_card.dart';

class MovieSections {
  /// ✅ DEPRECATED: Keep for backward compatibility
  static Widget nowShowing(BuildContext context) {
    return _movieSection(
      context,
      title: "PHIM ĐANG CHIẾU",
      movies: MovieData.nowShowingMovies,
      primary: true,
      isComingSoon: false,
    );
  }

  /// ✅ DEPRECATED: Keep for backward compatibility
  static Widget comingSoon(BuildContext context) {
    return _movieSection(
      context,
      title: "PHIM SẮP CHIẾU",
      movies: MovieData.comingSoonMovies,
      primary: false,
      isComingSoon: true,
    );
  }

  /// ✅ NEW: Now Showing with API data
  static Widget nowShowingWithData(
    BuildContext context,
    List<Map<String, dynamic>> apiMovies,
  ) {
    // Filter movies with status = 'now_showing' (match database)
    final showingMovies = apiMovies
        .where((m) {
          final status = (m['status'] ?? '').toString().toLowerCase();
          return status == 'now_showing' || status == 'showing';
        })
        .toList();

    print('🎬 Now Showing: ${showingMovies.length} movies from API');

    // Use API data only, no fallback to fake data
    return _movieSection(
      context,
      title: "PHIM ĐANG CHIẾU",
      movies: showingMovies,
      primary: true,
      isComingSoon: false,
    );
  }

  /// ✅ NEW: Coming Soon with API data
  static Widget comingSoonWithData(
    BuildContext context,
    List<Map<String, dynamic>> apiMovies,
  ) {
    // Filter movies with status = 'coming_soon'
    final comingMovies = apiMovies
        .where((m) =>
            (m['status'] ?? '').toString().toLowerCase() == 'coming_soon')
        .toList();

    print('🎬 Coming Soon: ${comingMovies.length} movies from API');

    // Use API data only, no fallback to fake data
    return _movieSection(
      context,
      title: "PHIM SẮP CHIẾU",
      movies: comingMovies,
      primary: false,
      isComingSoon: true,
    );
  }

  /// ✅ Core method
  static Widget _movieSection(
    BuildContext context, {
    required String title,
    required List<Map<String, dynamic>> movies,
    required bool primary,
    required bool isComingSoon,
  }) {
    // ✅ FIX: Hide section if no movies
    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 23),
      color: AppColors.cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 18,
              right: 8,
              bottom: 8,
              top: 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: primary ? AppColors.primaryYellow : Colors.white,
                    fontSize: 22,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 270,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              scrollDirection: Axis.horizontal,
              separatorBuilder: (_, __) => const SizedBox(width: 18),
              itemCount: movies.length,
              itemBuilder: (_, i) {
                final movie = movies[i];

                // ✅ FIX: Use 'image' field from API (BE uses 'poster_url')
                // Order: image > img > poster_url for compatibility
                final imageUrl =
                    movie['image'] ?? movie['img'] ?? movie['poster_url'] ?? '';

                return MovieCard(
                  imageUrl: imageUrl,
                  name: movie['name'] ?? 'Unknown',
                  type: movie['type'] ?? '2D',
                  label: movie['label'] ?? 'New',
                  movieData: movie,
                  isPrimary: primary,
                  isComingSoon: isComingSoon,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
