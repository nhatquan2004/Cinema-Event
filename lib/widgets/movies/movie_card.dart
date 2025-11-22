// lib/widgets/movies/movie_card.dart - FIXED
// ✅ FIX: Image display issue - Add loadingBuilder, better error handling, validate URL

import 'package:flutter/material.dart';

import '../../screens/movies/movie_detail_screen.dart';
import '../../screens/movies/movie_info_screen.dart';
import '../../utils/colors.dart';

class MovieCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String type;
  final String label;
  final bool isPrimary;
  final bool isComingSoon;
  final Map<String, dynamic> movieData;

  const MovieCard({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.type,
    required this.label,
    required this.movieData,
    this.isPrimary = false,
    this.isComingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 167,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isPrimary ? const Color(0xFF312081) : const Color(0xFF242853),
        boxShadow: [
          BoxShadow(
            color: isPrimary
                ? Colors.yellow.withOpacity(0.064)
                : Colors.purple.withOpacity(0.07),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
        border: Border.all(color: Colors.red.withOpacity(.7), width: 2),
      ),
      child: Stack(
        children: [
          _buildMovieImage(),
          _buildMovieLabel(),
          _buildActionButton(context),
        ],
      ),
    );
  }

  /// ✅ FIXED: Image display with proper URL validation and loading state
  /// ✅ FIXED: Image display with proper URL validation and loading state
  Widget _buildMovieImage() {
    // ✅ DEBUG: Log URL for debugging
    if (imageUrl.isNotEmpty) {
      debugPrint('🖼️ Loading image: $imageUrl');
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 240,
        width: 167,
        color: Colors.black12,
        // ✅ FIX: Check if URL is valid before loading
        child: imageUrl.isEmpty || !_isValidUrl(imageUrl)
            ? _buildPlaceholder()
            : Image.network(
                imageUrl,
                height: 240,
                width: 167,
                fit: BoxFit.cover,
                // ✅ FIX: Add loading builder to show loading state
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Center(
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isPrimary
                              ? AppColors.primaryYellow
                              : AppColors.primary,
                        ),
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                // ✅ FIX: Better error builder
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('❌ Image load error: $error for URL: $imageUrl');
                  return _buildPlaceholder();
                },
                // ✅ FIX: Add cacheWidth/cacheHeight for optimization
                cacheWidth: 200,
                cacheHeight: 280,
              ),
      ),
    );
  }

  /// ✅ Placeholder widget when image fails or URL is empty
  Widget _buildPlaceholder() {
    return Container(
      width: 167,
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (isPrimary ? AppColors.primaryYellow : Colors.purple)
                .withOpacity(0.2),
            (isPrimary ? AppColors.primaryYellow : Colors.purple)
                .withOpacity(0.1),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.movie_outlined,
            color: (isPrimary ? AppColors.primaryYellow : Colors.purple)
                .withOpacity(0.7),
            size: 48,
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Helper: Validate URL format
  bool _isValidUrl(String url) {
    try {
      if (url.isEmpty) return false;
      // Check if URL has proper format
      Uri.parse(url);
      return url.startsWith('http://') || url.startsWith('https://');
    } catch (e) {
      debugPrint('⚠️ Invalid URL: $url');
      return false;
    }
  }

  /// Movie Label (Type + Label)
  Widget _buildMovieLabel() {
    return Positioned(
      top: 10,
      left: 11,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primaryYellow : Colors.red[800],
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          "$type | $label",
          style: TextStyle(
            color: isPrimary ? Colors.black : Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  /// Action Button (Book/Info)
  Widget _buildActionButton(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        child: ElevatedButton(
          onPressed: () => _handleAction(context),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isPrimary ? AppColors.primaryYellow : Colors.purple,
            foregroundColor: isPrimary ? Colors.black : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
            elevation: 0,
            minimumSize: const Size.fromHeight(34),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isComingSoon ? Icons.info_outline : Icons.local_activity,
                size: 16,
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  isComingSoon ? "TÌM HIỂU THÊM" : "ĐẶT VÉ",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ Handle button action
  void _handleAction(BuildContext context) {
    if (isComingSoon) {
      // Coming soon -> View info
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MovieInfoScreen(data: movieData),
        ),
      );
    } else {
      // Now showing -> Book ticket with auto scroll
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MovieDetailScreen(
            data: {
              ...movieData,
              'autoScrollToBooking': true, // ✨ Auto scroll to booking
            },
          ),
        ),
      );
    }
  }
}
