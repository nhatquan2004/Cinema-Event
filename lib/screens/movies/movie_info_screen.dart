// lib/screens/movies/movie_info_screen.dart
// ✅ COMPLETE FIX - Fetch showtimes + pass correct UUID to checkout

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../utils/colors.dart';

class MovieInfoScreen extends StatefulWidget {
  static const routeName = '/movie-info';
  final Map<String, dynamic>? data;

  const MovieInfoScreen({Key? key, this.data}) : super(key: key);

  factory MovieInfoScreen.fromMap(Map<String, dynamic> m) =>
      MovieInfoScreen(data: m);

  @override
  State<MovieInfoScreen> createState() => _MovieInfoScreenState();
}

class _MovieInfoScreenState extends State<MovieInfoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ApiClient _apiClient;
  late ScrollController _scrollController;

  // ✅ Showtimes state
  List<Map<String, dynamic>> _showtimes = [];
  bool _isLoadingShowtimes = false;
  String? _showtimesError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();
    _apiClient = ApiClient();
    _fetchShowtimes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ✅ GETTERS from widget.data
  String get _movieId =>
      (widget.data?['id'] ?? widget.data?['movieId'] ?? '').toString();
  String get _title => (widget.data?['name'] ?? 'Phim').toString();
  String get _posterUrl => (widget.data?['img'] ?? '').toString();
  String get _type => (widget.data?['type'] ?? '').toString();
  String get _label => (widget.data?['label'] ?? 'T13').toString();
  String get _duration => (widget.data?['duration'] ?? '120').toString();
  String get _description =>
      (widget.data?['description'] ?? 'Chưa có mô tả').toString();

  /// ✅ FETCH SHOWTIMES from GET /api/showtimes?movie_id={movieId}
  Future<void> _fetchShowtimes() async {
    if (_movieId.isEmpty) {
      if (mounted) {
        setState(() => _showtimesError = 'Movie ID không tồn tại');
      }
      return;
    }

    setState(() {
      _isLoadingShowtimes = true;
      _showtimesError = null;
    });

    try {
      debugPrint('\n🎬 Fetching showtimes for movie: $_movieId');

      final response = await _apiClient.get(
        '/api/showtimes',
        queryParameters: {'movie_id': _movieId},
      );

      List<Map<String, dynamic>> showtimes = [];

      if (response.statusCode == 200) {
        final data = response.data;

        // ✅ Handle different response formats
        if (data is List) {
          showtimes = List<Map<String, dynamic>>.from(data);
        } else if (data is Map) {
          if (data.containsKey('showtimes')) {
            final st = data['showtimes'] ?? [];
            if (st is List) {
              showtimes = List<Map<String, dynamic>>.from(st);
            }
          } else if (data.containsKey('data')) {
            final dt = data['data'] ?? [];
            if (dt is List) {
              showtimes = List<Map<String, dynamic>>.from(dt);
            }
          }
        }

        debugPrint('✅ Loaded ${showtimes.length} showtimes');
        debugPrint(
            'Sample showtime: ${showtimes.isNotEmpty ? showtimes.first : 'N/A'}');

        if (mounted) {
          setState(() {
            _showtimes = showtimes;
            _isLoadingShowtimes = false;
          });
        }
      }
    } on DioException catch (e) {
      String errorMsg = 'Lỗi kết nối';
      if (e.response?.statusCode == 404) {
        errorMsg = 'Không tìm thấy lịch chiếu';
      } else if (e.response?.statusCode == 401 ||
          e.response?.statusCode == 403) {
        errorMsg = 'Cần đăng nhập';
      } else {
        errorMsg = e.message ?? 'Lỗi API';
      }

      if (mounted) {
        setState(() {
          _showtimesError = errorMsg;
          _isLoadingShowtimes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _showtimesError = 'Lỗi: ${e.toString()}';
          _isLoadingShowtimes = false;
        });
      }
    }
  }

  /// ✅ Handle showtime selection - CRITICAL FOR FIXING SHOWTIME ID ERROR
  void _handleShowtimeSelect(Map<String, dynamic> showtime) {
    // ✅ FIX 1: Extract showtime ID with multiple key attempts
    String showtimeId = '';
    final possibleKeys = ['id', 'showtimeId', 'showtime_id', 'showtime_Id'];
    for (final key in possibleKeys) {
      if (showtime.containsKey(key) && showtime[key] != null) {
        showtimeId = showtime[key].toString().trim();
        if (showtimeId.isNotEmpty) break;
      }
    }

    debugPrint('\n📋 Selected Showtime:');
    debugPrint('  Raw ID keys: ${showtime.keys.toList()}');
    debugPrint('  Extracted ID: $showtimeId');
    debugPrint('  ID type: ${showtimeId.runtimeType}');

    if (showtimeId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Lỗi: Không tìm thấy mã suất chiếu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ FIX 2: Build correct bookingData for checkout
    final bookingData = <String, dynamic>{
      // Movie info
      'id': _movieId,
      'name': _title,
      'img': _posterUrl,
      'label': _label,
      'type': _type,
      'duration': _duration,

      // ✅ CRITICAL: Showtime info (must match backend)
      'showtimeId': showtimeId, // UUID string
      'preSelectedCinema':
          showtime['cinema_name'] ?? showtime['cinema'] ?? 'N/A',
      'preSelectedDate': showtime['show_date'] ?? 'N/A',
      'preSelectedShowtime': showtime['show_time'] ?? 'N/A',
      'screeningRoom': showtime['screening_room'] ?? 'N/A',
      'availableSeats': showtime['available_seats'] ?? 0,

      // Booking data (empty initially)
      'selectedSeats': <String>[], // Will be set by seat selection
      'ticketCounts': <String, int>{},
      'totalPrice': 0,
    };

    debugPrint('\n📦 Passing to checkout:');
    debugPrint('  showtimeId: ${bookingData['showtimeId']}');
    debugPrint('  cinema: ${bookingData['preSelectedCinema']}');
    debugPrint('  date: ${bookingData['preSelectedDate']}');
    debugPrint('  time: ${bookingData['preSelectedShowtime']}');

    // ✅ FIX 3: Navigate to checkout with complete data
    Navigator.of(context).pushNamed(
      '/checkout',
      arguments: bookingData,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverList(
            delegate: SliverChildListDelegate([
              _buildMovieHeader(),
              const SizedBox(height: 20),
              _buildShowtimesSection(),
              const SizedBox(height: 20),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.background,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            _posterUrl.isNotEmpty
                ? Image.network(
                    _posterUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[800],
                      child: const Icon(Icons.image_not_supported,
                          size: 80, color: Colors.grey),
                    ),
                  )
                : Container(
                    color: Colors.grey[800],
                    child:
                        const Icon(Icons.movie, size: 80, color: Colors.grey),
                  ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.background],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryYellow),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "$_type | $_label",
                  style: TextStyle(
                    color: AppColors.primaryYellow,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Thời lượng: $_duration phút',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _description,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// ✅ BUILD SHOWTIMES SECTION
  Widget _buildShowtimesSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Lịch chiếu",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (_isLoadingShowtimes)
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: AppColors.primaryYellow,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Đang tải lịch chiếu...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (_showtimesError != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _showtimesError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _fetchShowtimes,
                          child: Text(
                            'Thử lại',
                            style: TextStyle(
                              color: AppColors.primaryYellow,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else if (_showtimes.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryYellow.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      color: AppColors.primaryYellow, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "HIỆN CHƯA CÓ LỊCH CHIẾU",
                      style: TextStyle(
                        color: AppColors.primaryYellow,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _showtimes.length,
              itemBuilder: (context, index) =>
                  _buildShowtimeCard(_showtimes[index]),
            ),
        ],
      ),
    );
  }

  /// ✅ BUILD SHOWTIME CARD
  Widget _buildShowtimeCard(Map<String, dynamic> showtime) {
    // Safe extract cinema name
    final cinemaData = showtime['cinema'];
    final String cinema;
    if (cinemaData is Map) {
      cinema = cinemaData['name']?.toString() ?? 'Cinema';
    } else if (cinemaData is String) {
      cinema = cinemaData;
    } else {
      cinema = showtime['cinema_name']?.toString() ?? 'Cinema';
    }
    
    // Safe extract screening room name
    final roomData = showtime['screening_room'];
    final String room;
    if (roomData is Map) {
      room = roomData['name']?.toString() ?? 'Phòng';
    } else if (roomData is String) {
      room = roomData;
    } else {
      room = showtime['screening_room_name']?.toString() ?? 'Phòng';
    }
    
    final date = showtime['show_date']?.toString() ?? 'N/A';
    final time = showtime['show_time']?.toString() ?? 'N/A';
    final availableSeats = showtime['available_seats'] ?? 45;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cinema,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today,
                  color: AppColors.primaryYellow, size: 16),
              const SizedBox(width: 8),
              Text(
                date,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 16),
              Icon(Icons.access_time, color: AppColors.primaryYellow, size: 16),
              const SizedBox(width: 8),
              Text(
                time,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.door_front_door,
                  color: AppColors.primaryYellow, size: 16),
              const SizedBox(width: 8),
              Text(
                'Phòng $room',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Còn $availableSeats ghế',
                  style: TextStyle(
                    color: AppColors.primaryYellow,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _handleShowtimeSelect(showtime),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryYellow,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "CHỌN SUẤT CHIẾU",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
