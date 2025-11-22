// lib/screens/home/home_screen.dart
// ✅ COMPLETE & FIXED - URL CLEANING, API PARSING, IMAGE DISPLAY

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_client.dart';
import '../../services/home_service.dart';
import '../../utils/colors.dart';
import '../../utils/strings.dart';
import '../../widgets/banners/feature_banner.dart';
import '../../widgets/booking/quick_booking_widget.dart';
import '../../widgets/common/app_footer.dart';
import '../../widgets/movies/movie_sections.dart';
import '../../widgets/promotions/promo_section.dart';
import '../events/events_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoggingOut = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String? _userEmail;
  late HomeService _homeService;
  bool _isLoadingData = false;

  // ✅ FIX: Tách riêng movies và events
  List<Map<String, dynamic>> _movies = [];
  List<Map<String, dynamic>> _events = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();
    _homeService = HomeService(apiClient: ApiClient());
    _loadUserEmail();
    _loadHomeData();
  }

  /// ✅ FIX: Load và parse data từ API
  Future<void> _loadHomeData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingData = true;
      _errorMessage = null;
    });

    try {
      final result = await _homeService.getHomeData();

      if (!mounted) return;

      print('📊 HomeData Result: $result');

      if (result['success']) {
        final data = result['data'] as Map<String, dynamic>?;

        if (data == null) {
          setState(() {
            _isLoadingData = false;
            _errorMessage = 'Dữ liệu trả về null';
          });
          return;
        }

        // ✅ FIX: Parse movies - Handle multiple formats
        final moviesData = data['movies'];
        List<dynamic> moviesList = [];

        if (moviesData is List) {
          // Format: API trả trực tiếp [...]
          moviesList = moviesData;
        } else if (moviesData is Map && moviesData['movies'] != null) {
          // Format: {movies: [...], count: X}
          final nested = moviesData['movies'];
          if (nested is List) {
            moviesList = nested;
          }
        }

        print('✅ Parsed ${moviesList.length} movies');
        _movies = moviesList.map((m) => _parseMovie(m)).toList();

        // ✅ FIX: Parse events - Handle multiple formats
        final eventsData = data['events'];
        List<dynamic> eventsList = [];

        if (eventsData is List) {
          eventsList = eventsData;
        } else if (eventsData is Map && eventsData['events'] != null) {
          final nested = eventsData['events'];
          if (nested is List) {
            eventsList = nested;
          }
        }

        print('✅ Parsed ${eventsList.length} events');
        _events = eventsList.map((e) => _parseEvent(e)).toList();

        setState(() {
          _isLoadingData = false;
          _errorMessage = null;
        });

        print('✅ Loaded ${_movies.length} movies, ${_events.length} events');
      } else {
        setState(() {
          _isLoadingData = false;
          _errorMessage = result['error'] ?? 'Lỗi không xác định';
        });
        print('❌ API Error: ${result['error']}');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingData = false;
        _errorMessage = 'Exception: $e';
      });

      print('❌ Exception loading home data: $e');
    }
  }

  /// ✅ NEW: Clean image URL - remove "__" wrapper from BE
  String _cleanImageUrl(String url) {
    if (url.isEmpty) return '';

    String cleaned = url.trim();

    // Remove "__" prefix
    if (cleaned.startsWith('__')) {
      cleaned = cleaned.substring(2);
    }

    // Remove "__" suffix
    if (cleaned.endsWith('__')) {
      cleaned = cleaned.substring(0, cleaned.length - 2);
    }

    return cleaned.trim();
  }

  /// ✅ FIX: Parse movie từ API response
  Map<String, dynamic> _parseMovie(dynamic movieData) {
    // ✅ Handle cast as List or String
    dynamic castData = movieData['cast'];
    List<String> actors = [];

    if (castData is List) {
      actors = castData
          .map((a) => (a is Map ? a['name'] ?? a.toString() : a.toString()))
          .cast<String>()
          .toList();
    } else if (castData is String && castData.isNotEmpty) {
      actors = castData.split(',').map((a) => a.trim()).toList();
    }

    // ✅ FIX: Clean image URL - BE sends "__URL__" format
    String imageUrl =
        movieData['poster_url'] ?? movieData['img'] ?? movieData['image'] ?? '';
    imageUrl = _cleanImageUrl(imageUrl);

    // ✅ FIX: Clean trailer URL
    String trailerUrl =
        movieData['trailer_url'] ?? movieData['trailerUrl'] ?? '';
    trailerUrl = _cleanImageUrl(trailerUrl);

    // ✅ FIX: Parse status from is_showing boolean
    String status = 'showing';
    if (movieData['is_showing'] != null) {
      status = movieData['is_showing'] == true ? 'showing' : 'coming_soon';
    } else if (movieData['status'] != null) {
      status = movieData['status'].toString();
    }

    return {
      'id': movieData['id'] ?? '',
      'name': movieData['name'] ?? 'Không có tên',
      'image': imageUrl, // ✅ Primary key for UI
      'img': imageUrl, // ✅ Backward compatibility
      'description': movieData['description'] ?? '',
      'genre': movieData['genre'] ?? '',
      'duration': movieData['duration'] ?? '120',
      'label': movieData['age_rating'] ?? movieData['label'] ?? 'Mới',
      'director': movieData['director'] ?? 'N/A',
      'cast': castData is List ? castData.join(', ') : castData ?? '',
      'rating': _toDouble(movieData['rating']) ?? 0.0,
      'status': status,
      'trailerUrl': trailerUrl,
      'releaseDate': movieData['release_date'] ??
          movieData['start_date'] ??
          movieData['releaseDate'] ??
          '',
      'type': movieData['type'] ?? '2D',
      'actors': actors,
    };
  }

  /// ✅ FIX: Parse event từ API response
  Map<String, dynamic> _parseEvent(dynamic eventData) {
    // ✅ FIX: Clean image URL
    String imageUrl =
        eventData['poster_url'] ?? eventData['image'] ?? eventData['img'] ?? '';
    imageUrl = _cleanImageUrl(imageUrl);

    return {
      'id': eventData['id'] ?? '',
      'title': eventData['title'] ?? eventData['name'] ?? 'Sự kiện',
      'image': imageUrl,
      'description': eventData['description'] ?? '',
      'category': eventData['category'] ?? eventData['genre'] ?? '',
      'venue': eventData['venue'] ?? '',
      'address': eventData['address'] ?? '',
      'eventDate': eventData['event_date'] ?? eventData['release_date'] ?? '',
      'eventTime': eventData['event_time'] ?? '',
      'artist': eventData['artist'] ?? eventData['director'] ?? '',
      'priceFrom': (eventData['price_from'] as num?)?.toInt() ?? 0,
      'rating': _toDouble(eventData['rating']) ?? 0.0,
      'isFeatured': eventData['is_featured'] ?? false,
      'status': eventData['status'] ?? 'upcoming',
    };
  }

  /// ✅ Helper: Safely convert to double
  double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Load user email từ SharedPreferences
  Future<void> _loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();

    if (mounted) {
      setState(() {
        _userEmail = prefs.getString('userEmail');
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hiển thị error nếu có
    if (_errorMessage != null && _movies.isEmpty && _events.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: AppColors.backgroundGradient,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: const Color(0xFFFF6B6B).withOpacity(0.7),
                ),
                const SizedBox(height: 16),
                Text(
                  'Lỗi tải dữ liệu',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    _errorMessage ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _loadHomeData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Hiển thị loading
    if (_isLoadingData) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: AppColors.backgroundGradient,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Đang tải dữ liệu...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Main UI
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.backgroundGradient,
          ),
        ),
        child: CustomScrollView(
          slivers: [
            _buildModernAppBar(),
            SliverList(
              delegate: SliverChildListDelegate(
                [
                  FeatureBanner(apiMovies: _movies),
                  const QuickBookingWidget(),
                  if (_movies.isNotEmpty)
                    MovieSections.nowShowingWithData(context, _movies)
                  else
                    _buildLoadingSection('Phim đang chiếu'),
                  const SizedBox(height: 20),
                  if (_movies.isNotEmpty)
                    MovieSections.comingSoonWithData(context, _movies)
                  else
                    _buildLoadingSection('Phim sắp chiếu'),
                  if (_events.isNotEmpty)
                    _buildEventsSection()
                  else
                    _buildLoadingSection('Sự kiện'),
                  const PromoSection(),
                  _buildUserInfoSection(),
                  const AppFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Widget: Loading section placeholder
  Widget _buildLoadingSection(String title) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          const SizedBox(
            height: 100,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Widget: Events section
  Widget _buildEventsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.2),
                            AppColors.primary.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.event,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'SỰ KIỆN',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, EventsScreen.routeName);
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Xem tất cả',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.primary,
                        size: 12,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_events.isNotEmpty)
            SizedBox(
              height: 160,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _events.take(5).length,
                itemBuilder: (context, index) {
                  final event = _events[index];
                  return _buildEventCard(event);
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildFallbackEventBanner(),
            ),
        ],
      ),
    );
  }

  /// ✅ Widget: Event card
  Widget _buildEventCard(Map<String, dynamic> event) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          EventsScreen.routeName,
          arguments: event,
        );
      },
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: NetworkImage(event['image'] ?? ''),
            fit: BoxFit.cover,
            onError: (_, __) {},
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.8),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  event['category'] ?? 'Event',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                event['title'] ?? 'Sự kiện',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ Widget: Fallback event banner
  Widget _buildFallbackEventBanner() {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, EventsScreen.routeName);
      },
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primary.withOpacity(0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Icon(
                Icons.event,
                size: 180,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '🎵 MỚI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Khám phá các sự kiện\nhấp dẫn',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Text(
                        'Xem ngay',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Widget: Modern AppBar
  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 100.0,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.background.withOpacity(0.95),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.background.withOpacity(0.98),
                AppColors.background.withOpacity(0.92),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Row(
                  children: [
                    _buildModernAppIcon(),
                    const SizedBox(width: 14),
                    Expanded(child: _buildAppTitleSection()),
                    const SizedBox(width: 12),
                    _buildNotificationButton(),
                    const SizedBox(width: 8),
                    _buildModernLogoutButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ✅ Widget: App Icon
  Widget _buildModernAppIcon() {
    return Hero(
      tag: 'app_icon',
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B6B).withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.movie_filter_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  /// ✅ Widget: App Title Section
  Widget _buildAppTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                AppStrings.appName,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          _getWelcomeMessage(),
          style: TextStyle(
            color: AppColors.textSecondary.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  /// ✅ Widget: Notification Button
  Widget _buildNotificationButton() {
    return Stack(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withOpacity(0.6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.pushNamed(context, '/notifications');
              },
              borderRadius: BorderRadius.circular(12),
              child: Icon(
                Icons.notifications_outlined,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
        ),
        Positioned(
          right: 6,
          top: 6,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B6B),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.background,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ✅ Widget: Logout Button
  Widget _buildModernLogoutButton() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        gradient: _isLoggingOut
            ? LinearGradient(
                colors: [
                  AppColors.cardBackground.withOpacity(0.6),
                  AppColors.cardBackground.withOpacity(0.6),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFFF6B6B).withOpacity(0.15),
                  const Color(0xFFFF8E53).withOpacity(0.15),
                ],
              ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isLoggingOut
              ? AppColors.border.withOpacity(0.3)
              : const Color(0xFFFF6B6B).withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoggingOut ? null : () => _handleLogout(),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _isLoggingOut
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFFFF6B6B)),
                        ),
                      )
                    : const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFFF6B6B),
                        size: 18,
                      ),
                const SizedBox(width: 6),
                Text(
                  _isLoggingOut ? 'Đang xuất...' : 'Đăng xuất',
                  style: const TextStyle(
                    color: Color(0xFFFF6B6B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ✅ Widget: User Info Section
  Widget _buildUserInfoSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.cardBackground.withOpacity(0.8),
            AppColors.cardBackground.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowPrimary.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B6B).withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.textPrimary,
                  size: 36,
                ),
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.cardBackground,
                      width: 2.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Xin chào! 👋',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.email_outlined,
                color: AppColors.textSecondary,
                size: 14,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _userEmail ?? 'user@email.com',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF4CAF50).withOpacity(0.15),
                  const Color(0xFF66BB6A).withOpacity(0.15),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF4CAF50).withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Đã đăng nhập',
                  style: TextStyle(
                    color: Color(0xFF4CAF50),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Helper: Get welcome message
  String _getWelcomeMessage() {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Chào buổi sáng! ☀️';
    if (hour < 17) return 'Chào buổi chiều! 🌤️';

    return 'Chào buổi tối! 🌙';
  }

  /// ✅ Handle logout
  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;

    final shouldLogout = await _showModernLogoutDialog();

    if (shouldLogout != true) return;

    setState(() => _isLoggingOut = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/auth', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoggingOut = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Lỗi khi đăng xuất: ${e.toString()}'),
                ),
              ],
            ),
            backgroundColor: const Color(0xFFFF6B6B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  /// ✅ Show logout dialog
  Future<bool?> _showModernLogoutDialog() async {
    return await showDialog(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.cardBackground.withOpacity(0.95),
                    AppColors.cardBackground.withOpacity(0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.border.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFF6B6B).withOpacity(0.2),
                          const Color(0xFFFF8E53).withOpacity(0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Color(0xFFFF6B6B),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Đăng xuất',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản này không?',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.border.withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(false),
                              borderRadius: BorderRadius.circular(12),
                              child: Center(
                                child: Text(
                                  'Hủy',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFF6B6B),
                                Color(0xFFFF8E53),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6B6B).withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(true),
                              borderRadius: BorderRadius.circular(12),
                              child: const Center(
                                child: Text(
                                  'Đăng xuất',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ) ??
        false;
  }
}
