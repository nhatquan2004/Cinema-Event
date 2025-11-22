// lib/screens/movies/movie_detail_screen.dart - API INTEGRATED
// lib/screens/movies/movie_detail_screen.dart - API INTEGRATED

import 'package:flutter/material.dart';

import '../../models/showtime.dart';
import '../../screens/booking/checkout_screen.dart';
import '../../services/api_client.dart';
import '../../services/showtime_service.dart';
import '../../utils/colors.dart';
import '../../widgets/movies/universal_video_player.dart';

class MovieDetailScreen extends StatefulWidget {
  static const routeName = '/movie-detail';
  final Map<String, dynamic>? data;

  const MovieDetailScreen({
    Key? key,
    this.data,
  }) : super(key: key);

  factory MovieDetailScreen.fromMap(Map<String, dynamic> m) {
    return MovieDetailScreen(data: m);
  }

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  late ShowtimeService _showtimeService;

  // Movie ID
  String? _movieId;

  // API Data
  List<Map<String, dynamic>> _showtimes = [];
  List<String> _availableDates = [];
  Map<String, Map<String, List<Map<String, dynamic>>>> _groupedShowtimes = {};
  ShowtimeDetail? _selectedShowtimeDetail;

  // UI State
  int _selectedDateIndex = 0;
  String? _selectedCinemaId;
  String? _selectedShowtimeId;
  final Set<String> _selectedSeats = {};
  bool _isLoadingShowtimes = false;
  bool _isLoadingSeats = false;

  final Map<String, int> _ticketCounts = {
    'adult': 0,
    'student': 0,
    'senior': 0,
    'child': 0,
  };
  List<Map<String, dynamic>> _ticketTypes = [];
  bool _isLoadingTicketTypes = false;

  final GlobalKey _ticketSectionKey = GlobalKey();

  // ✅ FIX: Getters từ widget.data (không cần API load)
  String get _title => (widget.data?['name'] ?? 'Không rõ tên').toString();

  String get _posterUrl => (widget.data?['img'] ?? '').toString();

  String get _type => (widget.data?['type'] ?? '').toString();

  String get _label => (widget.data?['label'] ?? '').toString();

  String get _duration => (widget.data?['duration'] ?? '—').toString();

  String get _description =>
      (widget.data?['description'] ?? 'Chưa có mô tả').toString();

  String get _trailerUrl => (widget.data?['trailerUrl'] ?? '').toString();

  String get _director => (widget.data?['director'] ?? 'Chưa rõ').toString();

  String get _genre => (widget.data?['genre'] ?? '').toString();

  String get _releaseDate => (widget.data?['releaseDate'] ?? '').toString();

  double get _rating {
    final r = widget.data?['rating'];
    if (r is num) return r.toDouble();
    return 0.0;
  }

  List<String> get _actors {
    final actorsList = widget.data?['actors'];
    if (actorsList is List) {
      return actorsList.map((e) => e.toString()).toList();
    }
    return [];
  }

  int get _totalTickets {
    return _ticketCounts.values.fold(0, (sum, count) => sum + count);
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();
    _showtimeService = ShowtimeService(apiClient: ApiClient());

    _movieId = widget.data?['id']?.toString();

    _loadTicketTypes(); // Load ticket types from API

    if (_movieId != null && _movieId!.isNotEmpty) {
      _loadShowtimes();
    }
  }

  Future<void> _loadTicketTypes() async {
    setState(() => _isLoadingTicketTypes = true);

    try {
      final response = await ApiClient().get('/api/ticket-types');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final ticketTypesList = data['ticket_types'] as List;

        setState(() {
          _ticketTypes = ticketTypesList
              .map((tt) => {
                    'id': tt['id'].toString(),
                    'name': tt['type_name'].toString(),
                    'price': tt['price'] as int,
                    'description': tt['description']?.toString() ?? '',
                  })
              .toList();

          // Initialize ticket counts with API ticket type ids
          _ticketCounts.clear();
          for (var tt in _ticketTypes) {
            _ticketCounts[tt['id']] = 0;
          }

          _isLoadingTicketTypes = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading ticket types: $e');
      setState(() => _isLoadingTicketTypes = false);
    }
  }

  Future<void> _loadShowtimes() async {
    if (_movieId == null) return;

    setState(() => _isLoadingShowtimes = true);

    try {
      final showtimes = await _showtimeService.getShowtimesByMovie(_movieId!);

      if (mounted) {
        setState(() {
          _showtimes = showtimes;
          _groupedShowtimes =
              _showtimeService.groupShowtimesByDateAndCinema(showtimes);
          _availableDates = _showtimeService.extractSortedDates(showtimes);
          _isLoadingShowtimes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingShowtimes = false);
      }
    }
  }

  Future<void> _loadShowtimeDetail(String showtimeId) async {
    setState(() => _isLoadingSeats = true);

    try {
      final detail = await _showtimeService.getShowtimeDetail(showtimeId);

      if (mounted && detail != null) {
        setState(() {
          _selectedShowtimeDetail = ShowtimeDetail.fromJson(detail);
          _selectedSeats.clear();
          _isLoadingSeats = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingSeats = false);
      }
    }
  }

  String _getDayOfWeek(DateTime date) {
    const days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return days[date.weekday % 7];
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFFF6B6B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildSliverAppBar(),
          SliverList(
            delegate: SliverChildListDelegate([
              _buildMovieHeader(),
              _buildTrailerSection(),
              _buildTabSection(),
              _buildScheduleSection(),
              _buildCinemaSection(),
              _buildTicketTypeSection(),
              _buildSeatSection(),
              _buildBookingButton(),
              const SizedBox(height: 20),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300.0,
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
            Image.network(
              _posterUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[800],
                child: const Icon(Icons.image_not_supported,
                    size: 80, color: Colors.grey),
              ),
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
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (_rating > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        _rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              if (_rating > 0) const SizedBox(width: 12),
              Text(
                _duration,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "$_type | $_label",
                  style: TextStyle(color: AppColors.primary, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrailerSection() {
    // Không hiển thị section nếu không có trailer URL
    if (_trailerUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Trailer",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          // ✅ Universal Video Player - Supports YouTube, Google Drive, and direct URLs
          UniversalVideoPlayer(
            videoUrl: _trailerUrl,
            posterUrl: _posterUrl,
            height: 200,
            autoPlay: false,
          ),
        ],
      ),
    );
  }

  Widget _buildTabSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: const [
              Tab(text: "Mô tả"),
              Tab(text: "Diễn viên"),
              Tab(text: "Chi tiết"),
            ],
          ),
          SizedBox(
            height: 150,
            child: TabBarView(
              controller: _tabController,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Text(
                      _description,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
                _buildActorsTab(),
                _buildDetailsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActorsTab() {
    if (_actors.isEmpty) {
      return Center(
        child: Text(
          "Chưa có thông tin diễn viên",
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _actors.map((actor) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      actor,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDetailsTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow("Thể loại", _genre),
            const SizedBox(height: 12),
            _buildDetailRow("Đạo diễn", _director),
            const SizedBox(height: 12),
            _buildDetailRow("Ngày phát hành", _releaseDate),
            const SizedBox(height: 12),
            _buildDetailRow("Thời lượng", _duration),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.isNotEmpty ? value : "—",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleSection() {
    if (_isLoadingShowtimes) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_availableDates.isEmpty) {
      return Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Chưa có lịch chiếu',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "LỊCH CHIẾU",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _availableDates.length,
              itemBuilder: (context, index) {
                final dateStr = _availableDates[index];
                final date = DateTime.parse(dateStr);
                final isSelected = _selectedDateIndex == index;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedDateIndex = index;
                    _selectedCinemaId = null;
                    _selectedShowtimeId = null;
                    _selectedShowtimeDetail = null;
                  }),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${date.day}/${date.month}',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getDayOfWeek(date),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white70
                                : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCinemaSection() {
    if (_availableDates.isEmpty ||
        _selectedDateIndex >= _availableDates.length) {
      return const SizedBox.shrink();
    }

    final selectedDate = _availableDates[_selectedDateIndex];
    final cinemasForDate = _groupedShowtimes[selectedDate] ?? {};

    if (cinemasForDate.isEmpty) {
      return Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Không có rạp chiếu trong ngày này',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "DANH SÁCH RẠP",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cinemasForDate.length,
            itemBuilder: (context, index) {
              final cinemaId = cinemasForDate.keys.elementAt(index);
              final showtimesForCinema = cinemasForDate[cinemaId]!;
              
              // Safe cast cinema data
              final cinemaData = showtimesForCinema.first['cinema'];
              final cinema = cinemaData is Map<String, dynamic> 
                  ? cinemaData 
                  : <String, dynamic>{'name': 'Unknown Cinema', 'address': 'N/A'};
              
              final isExpanded = _selectedCinemaId == cinemaId;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isExpanded ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    ListTile(
                      onTap: () {
                        setState(() {
                          _selectedCinemaId = isExpanded ? null : cinemaId;
                          _selectedShowtimeId = null;
                          _selectedShowtimeDetail = null;
                        });
                      },
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.movie,
                            color: AppColors.primary, size: 24),
                      ),
                      title: Text(
                        cinema['name'],
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        cinema['address'],
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (isExpanded) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (showtimesForCinema
                                ..sort((a, b) {
                                  final timeA = a['show_time']?.toString() ?? '';
                                  final timeB = b['show_time']?.toString() ?? '';
                                  return timeA.compareTo(timeB);
                                }))
                              .map((showtime) {
                            final time = showtime['show_time']?.toString() ?? 'N/A';
                            final showtimeId = showtime['id']?.toString() ?? '';
                            final isSelected =
                                _selectedShowtimeId == showtimeId;

                            return GestureDetector(
                              onTap: () {
                                setState(
                                    () => _selectedShowtimeId = showtimeId);
                                _loadShowtimeDetail(showtimeId);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  time,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTicketTypeSection() {
    if (_selectedShowtimeId == null) return const SizedBox.shrink();

    return Container(
      key: _ticketSectionKey,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "CHỌN LOẠI VÉ",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: _ticketTypes.map((ticketType) {
                final ticketId = ticketType['id'] as String;
                final count = _ticketCounts[ticketId] ?? 0;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: count > 0 ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ticketType['name'],
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${ticketType['price'].toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} VNĐ",
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: count > 0
                                  ? () {
                                      setState(() {
                                        _ticketCounts[ticketId] = count - 1;
                                        if (_selectedSeats.length >
                                            _totalTickets) {
                                          _selectedSeats.clear();
                                        }
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.remove, size: 20),
                              color: count > 0
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                            Container(
                              constraints: const BoxConstraints(minWidth: 30),
                              child: Text(
                                count.toString(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _ticketCounts[ticketId] = count + 1;
                                });
                              },
                              icon: const Icon(Icons.add, size: 20),
                              color: AppColors.textPrimary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatSection() {
    if (_selectedShowtimeDetail == null) return const SizedBox.shrink();

    if (_isLoadingSeats) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_totalTickets == 0) return const SizedBox.shrink();

    // Group seats by row
    final seatsByRow = <String, List<Seat>>{};
    for (var seat in _selectedShowtimeDetail!.seats) {
      if (!seatsByRow.containsKey(seat.row)) {
        seatsByRow[seat.row] = [];
      }
      seatsByRow[seat.row]!.add(seat);
    }

    final sortedRows = seatsByRow.keys.toList()..sort();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "CHỌN GHẾ",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Container(
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Center(
                    child: Container(
                      height: 4,
                      width: 200,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                ...sortedRows.map((row) {
                  final rowSeats = seatsByRow[row]!;
                  rowSeats.sort((a, b) => a.number.compareTo(b.number));

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            child: Text(
                              row,
                              style: TextStyle(
                                  color: AppColors.textSecondary, fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ...rowSeats.map((seat) {
                            final isBooked = seat.isBooked;
                            final isSelected = _selectedSeats.contains(seat.id);

                            return GestureDetector(
                              onTap: isBooked
                                  ? null
                                  : () {
                                      if (isSelected) {
                                        setState(() {
                                          _selectedSeats.remove(seat.id);
                                        });
                                      } else {
                                        if (_selectedSeats.length >=
                                            _totalTickets) {
                                          _showWarningDialog();
                                        } else {
                                          setState(() {
                                            _selectedSeats.add(seat.id);
                                          });
                                        }
                                      }
                                    },
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: isBooked
                                      ? Colors.grey[700]
                                      : isSelected
                                          ? AppColors.primary
                                          : AppColors.background,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isBooked
                                        ? Colors.grey[600]!
                                        : isSelected
                                            ? AppColors.primary
                                            : AppColors.border,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    seat.number.toString(),
                                    style: TextStyle(
                                      color: isBooked
                                          ? Colors.grey[500]
                                          : isSelected
                                              ? Colors.white
                                              : AppColors.textSecondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildLegendItem("Trống", AppColors.background),
                    _buildLegendItem("Đã chọn", AppColors.primary),
                    _buildLegendItem("Đã đặt", Colors.grey[700]!),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showWarningDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "LƯU Ý!",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        content: Text(
          "Bạn đã chọn đủ số ghế rồi!",
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text(
                "OK",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.border),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildBookingButton() {
    final hasSelection = _selectedCinemaId != null &&
        _selectedShowtimeId != null &&
        _totalTickets > 0 &&
        _selectedSeats.length == _totalTickets;

    int totalPrice = 0;
    if (_totalTickets > 0) {
      for (var entry in _ticketCounts.entries) {
        final ticketType = _ticketTypes.firstWhere((t) => t['id'] == entry.key);
        totalPrice += (ticketType['price'] as int) * entry.value;
      }
    }

    return Container(
      margin: const EdgeInsets.all(20),
      child: ElevatedButton(
        onPressed: hasSelection ? _handleBooking : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[700],
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.confirmation_number, size: 24),
            const SizedBox(width: 8),
            Text(
              hasSelection
                  ? "Đặt vé ngay ($_totalTickets ghế - ${totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} VNĐ)"
                  : "Đặt vé ngay",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  void _handleBooking() {
    if (_selectedShowtimeDetail == null) return;
    final cinema = _selectedShowtimeDetail!.cinema;
    final date = _selectedShowtimeDetail!.showDate;
    int totalPrice = 0;
    List ticketDetails = [];

    for (var entry in _ticketCounts.entries) {
      if (entry.value > 0) {
        final ticketType = _ticketTypes.firstWhere((t) => t['id'] == entry.key);
        totalPrice += (ticketType['price'] as int) * entry.value;
        ticketDetails.add('${entry.value}x ${ticketType['name']}');
      }
    }

    // ✅ TÍNH TOÁN seatNames TRƯỚC KHI TẠO DIALOG
    final seatNames = _selectedSeats.map((seatId) {
      final seat = _selectedShowtimeDetail!.seats.firstWhere(
        (s) => s.id == seatId,
      );
      return '${seat.row}${seat.number}'; // VD: "A1", "A2"
    }).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Xác nhận đặt vé",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Phim: $_title",
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text("Rạp: ${cinema['name']}",
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text("Ngày: $date",
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text("Giờ: ${_selectedShowtimeDetail?.showTime ?? ''}",
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            // ✅ DÙNG seatNames ĐÃ TÍNH TOÁN
            Text("Ghế: ${seatNames.join(', ')}",
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("Loại vé: ${ticketDetails.join(', ')}",
                style: TextStyle(color: AppColors.textSecondary)),
            const Divider(height: 20),
            Text(
              "Tổng tiền: ${totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} VNĐ",
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text("Hủy", style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CheckoutScreen(
                    bookingInfo: {
                      ...?widget.data,
                      'showtimeId': _selectedShowtimeId,
                      'preSelectedCinema': cinema['name'],
                      'preSelectedDate': date,
                      'preSelectedShowtime':
                          _selectedShowtimeDetail?.showTime ?? '',
                      'selectedSeats': _selectedSeats.toList(),
                      'seatNames': seatNames,
                      // ✅ Gửi danh sách tên ghế đã tính
                      'ticketCounts': _ticketCounts,
                      'ticketDetails': ticketDetails,
                      'totalPrice': totalPrice,
                    },
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text("Xác nhận"),
          ),
        ],
      ),
    );
  }
}
