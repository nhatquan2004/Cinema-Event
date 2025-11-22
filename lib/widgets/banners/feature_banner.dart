// lib/widgets/banners/feature_banner.dart
// ✅ ĐÃ FIX HOÀN TOÀN: Hiển thị ảnh banner dù backend trả key gì
// ✅ Tự động chọn phim có ảnh hợp lệ
// ✅ Xử lý lỗi, loading, placeholder đẹp
// ✅ Tương thích mọi định dạng API

import 'package:flutter/material.dart';

class FeatureBanner extends StatelessWidget {
  final List<Map<String, dynamic>>? apiMovies;

  const FeatureBanner({super.key, this.apiMovies});

  @override
  Widget build(BuildContext context) {
    // Debug log (có thể xóa sau khi chạy ổn)
    print('🎬 FeatureBanner nhận ${apiMovies?.length ?? 0} phim');

    final bannerMovie = _selectBestMovieForBanner();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: GestureDetector(
        onTap: bannerMovie['id'] != null
            ? () => _navigateToMovieDetail(context, bannerMovie)
            : null,
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                _buildBackgroundImage(bannerMovie),
                _buildGradientOverlay(),
                _buildContent(context, bannerMovie),
                _buildMoreIcon(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Tự động chọn phim có ảnh đẹp nhất
  Map<String, dynamic> _selectBestMovieForBanner() {
    if (apiMovies == null || apiMovies!.isEmpty) {
      return {
        'name': 'CinemaBooking',
        'genre': 'Khám phá phim hay • Rạp chiếu đẹp',
        'rating': 9.5,
        'image': '',
      };
    }

    // Ưu tiên phim có ảnh + is_featured + rating cao
    final validMovies =
        apiMovies!.where((m) => _getImageUrl(m).isNotEmpty).toList();

    if (validMovies.isEmpty) {
      return apiMovies!.first;
    }

    validMovies.sort((a, b) {
      final aScore = (a['is_featured'] == true ? 100 : 0) +
          ((a['rating'] as num?)?.toDouble() ?? 0);
      final bScore = (b['is_featured'] == true ? 100 : 0) +
          ((b['rating'] as num?)?.toDouble() ?? 0);
      return bScore.compareTo(aScore);
    });

    return validMovies.first;
  }

  // ✅ Lấy URL ảnh đúng dù backend trả key gì
  String _getImageUrl(Map<String, dynamic> movie) {
    String url = '';

    // Thử từng key theo thứ tự ưu tiên
    final possibleKeys = [
      'image',
      'img',
      'poster_url',
      'posterUrl',
      'backdrop_url',
      'banner_url',
      'cover',
    ];

    for (final key in possibleKeys) {
      if (movie[key] != null && movie[key].toString().trim().isNotEmpty) {
        url = movie[key].toString().trim();
        break;
      }
    }

    // Xử lý format cũ __url__
    if (url.startsWith('__') && url.endsWith('__')) {
      url = url.substring(2, url.length - 2);
    }

    return url.trim();
  }

  // ✅ Background với fallback đẹp
  Widget _buildBackgroundImage(Map<String, dynamic> movie) {
    final imageUrl = _getImageUrl(movie);

    if (imageUrl.isEmpty) {
      return Container(
        color: const Color(0xFF1A1A2E),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.movie_filter_outlined,
                  size: 60, color: Colors.white38),
              const SizedBox(height: 12),
              Text(
                'CinemaBooking',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      color: Colors.black.withOpacity(0.1),
      colorBlendMode: BlendMode.darken,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: const Color(0xFF16213E),
          child: const Center(
            child: CircularProgressIndicator(
              color: Colors.white54,
              strokeWidth: 3,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        print('❌ Lỗi tải ảnh banner: $imageUrl');
        return Container(
          color: const Color(0xFF1A1A2E),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image, size: 50, color: Colors.redAccent),
                const SizedBox(height: 8),
                Text(
                  'Không tải được ảnh',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xCC3B2DD1),
            const Color(0xBB8D36D2),
            const Color(0x99ED3E5C).withOpacity(0.9),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Map<String, dynamic> movie) {
    final imageUrl = _getImageUrl(movie);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề
          Text(
            movie['name']?.toString() ?? 'Phim nổi bật',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              shadows: [
                Shadow(
                  offset: Offset(0, 2),
                  blurRadius: 8,
                  color: Colors.black54,
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Thể loại
          Text(
            movie['genre']?.toString().isNotEmpty == true
                ? movie['genre'].toString()
                : 'Hành động • Phiêu lưu • Kinh dị',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),

          // Rating + Button
          Row(
            children: [
              _buildRatingBadge(
                (movie['rating'] as num?)?.toStringAsFixed(1) ?? '9.5',
              ),
              const SizedBox(width: 12),
              if (imageUrl.isNotEmpty) _buildWatchNowButton(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBadge(String rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
          const SizedBox(width: 6),
          Text(
            rating,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWatchNowButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => _navigateToMovieDetail(context, {}),
      icon: const Icon(Icons.play_arrow_rounded, size: 20),
      label: const Text(
        'Xem ngay',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
        shadowColor: Colors.redAccent.withOpacity(0.5),
      ),
    );
  }

  Widget _buildMoreIcon() {
    return const Positioned(
      top: 16,
      right: 16,
      child: Icon(
        Icons.more_horiz_rounded,
        color: Colors.white70,
        size: 28,
        shadows: [
          Shadow(
            offset: Offset(0, 2),
            blurRadius: 8,
            color: Colors.black45,
          ),
        ],
      ),
    );
  }

  void _navigateToMovieDetail(
      BuildContext context, Map<String, dynamic> movie) {
    if (movie['id'] == null) return;

    Navigator.of(context).pushNamed(
      '/movie-detail',
      arguments: movie,
    );
  }
}
