// lib/widgets/booking/quick_booking_widget.dart - FINAL FIX

import 'package:flutter/material.dart';

import '../../screens/movies/movie_detail_screen.dart';
import '../../services/api_client.dart';
import '../../services/movie_service.dart';

class QuickBookingWidget extends StatefulWidget {
  const QuickBookingWidget({Key? key}) : super(key: key);

  @override
  State<QuickBookingWidget> createState() => _QuickBookingWidgetState();
}

class _QuickBookingWidgetState extends State<QuickBookingWidget> {
  late MovieService _movieService;
  String? selectedMovie;
  String? selectedMovieId; // ✅ Store movie ID separately
  String? selectedDate;
  String? selectedShowtime;

  // API Data
  List<Map<String, dynamic>> availableMovies = []; // ✅ Store full movie objects
  List<String> availableDates = [];
  List<String> availableShowtimes = [];

  bool _isLoadingMovies = false;
  bool _isLoadingDates = false;
  bool _isLoadingShowtimes = false;

  @override
  void initState() {
    super.initState();
    _movieService = MovieService(apiClient: ApiClient());
    _loadMovies();
  }

  // Tải danh sách phim
  Future<void> _loadMovies() async {
    setState(() {
      _isLoadingMovies = true;
    });

    try {
      final result = await _movieService.getNowShowingMovies();
      if (!mounted) return;

      if (result['success']) {
        // ✅ FIX: Backend returns {movies: [...], skip: X, limit: Y}
        final data = result['data'];
        List<dynamic> moviesList = [];
        
        if (data is Map && data['movies'] != null) {
          moviesList = data['movies'];
        } else if (data is List) {
          moviesList = data;
        }
        
        setState(() {
          // ✅ Store complete movie objects with id and name
          availableMovies = moviesList.map((m) {
                return {
                  'id': m['id'] ?? m['_id'] ?? '',
                  'name': m['name'] ?? m['title'] ?? 'N/A',
                };
              }).toList();
          _isLoadingMovies = false;
        });
        debugPrint('✅ Movies loaded: ${availableMovies.length}');
      } else {
        setState(() {
          _isLoadingMovies = false;
        });
        _showError(result['error'] ?? 'Lỗi tải danh sách phim');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingMovies = false;
        });
        _showError('Exception: $e');
      }
    }
  }

  // Tải danh sách suất chiếu của phim
  Future<void> _loadShowtimesByMovie(String movieId) async {
    setState(() {
      _isLoadingDates = true;
      selectedDate = null;
      selectedShowtime = null;
      availableDates = [];
      availableShowtimes = [];
    });

    try {
      final result = await _movieService.getShowtimes(movieId: movieId);
      if (!mounted) return;

      if (result['success']) {
        final showtimeData = result['data'] as Map?;
        final showtimes = showtimeData?['showtimes'] as List?;

        // Lấy danh sách unique dates
        final Set<String> dates = {};
        if (showtimes != null) {
          for (var showtime in showtimes) {
            final date = showtime['show_date']?.toString() ?? '';
            if (date.isNotEmpty) {
              dates.add(date);
            }
          }
        }

        setState(() {
          availableDates = dates.toList()..sort();
          _isLoadingDates = false;
        });
        debugPrint('✅ Dates loaded: ${availableDates.length}');
      } else {
        setState(() {
          _isLoadingDates = false;
        });
        _showError(result['error'] ?? 'Lỗi tải danh sách ngày chiếu');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingDates = false;
        });
        _showError('Exception: $e');
      }
    }
  }

  // Tải danh sách suất chiếu theo ngày
  Future<void> _loadShowtimesByDate(String movieId, String date) async {
    setState(() {
      _isLoadingShowtimes = true;
      selectedShowtime = null;
      availableShowtimes = [];
    });

    try {
      final result = await _movieService.getShowtimesByDate(
        movieId: movieId,
        showDate: date,
      );
      if (!mounted) return;

      if (result['success']) {
        final showtimes = result['data'] as List?;
        final List<String> filteredShowtimes = [];

        if (showtimes != null) {
          for (var showtime in showtimes) {
            final time = showtime['show_time']?.toString() ?? '';
            final cinemaName = showtime['cinema']?['name'] ?? 'Cinema';
            final roomNumber = showtime['screening_room'] ?? 'Phòng';

            if (time.isNotEmpty) {
              filteredShowtimes.add('$time - $cinemaName ($roomNumber)');
            }
          }
        }

        setState(() {
          availableShowtimes = filteredShowtimes;
          _isLoadingShowtimes = false;
        });
        debugPrint('✅ Showtimes loaded: ${availableShowtimes.length}');
      } else {
        setState(() {
          _isLoadingShowtimes = false;
        });
        _showError(result['error'] ?? 'Lỗi tải danh sách suất chiếu');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingShowtimes = false;
        });
        _showError('Exception: $e');
      }
    }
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
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white12, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 9),
      margin: const EdgeInsets.symmetric(vertical: 13, horizontal: 11),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Movie Dropdown
            _buildDropdown(
              value: selectedMovie,
              items: availableMovies.map((m) => m['name'] as String).toList(),
              hint: '1. Chọn Phim',
              onChanged: (String? movie) {
                if (movie != null) {
                  // ✅ FIXED: Find movie ID from selected name
                  final movieData = availableMovies.firstWhere(
                    (m) => m['name'] == movie,
                    orElse: () => {'id': '', 'name': ''},
                  );

                  final movieId = movieData['id'] as String;

                  setState(() {
                    selectedMovie = movie;
                    selectedMovieId = movieId; // Store movie ID
                    selectedDate = null;
                    selectedShowtime = null;
                  });

                  if (movieId.isNotEmpty) {
                    _loadShowtimesByMovie(movieId);
                  }
                }
              },
              enabled: true,
              isLoading: _isLoadingMovies,
            ),
            const SizedBox(width: 9),

            // Date Dropdown
            _buildDropdown(
              value: selectedDate,
              items: availableDates,
              hint: '2. Chọn Ngày',
              onChanged: (String? date) {
                if (date != null && selectedMovieId != null) {
                  setState(() {
                    selectedDate = date;
                    selectedShowtime = null;
                  });

                  _loadShowtimesByDate(selectedMovieId!, date);
                }
              },
              enabled: selectedMovie != null,
              isLoading: _isLoadingDates,
            ),
            const SizedBox(width: 9),

            // Showtime Dropdown
            _buildDropdown(
              value: selectedShowtime,
              items: availableShowtimes,
              hint: '3. Chọn Suất',
              onChanged: (String? showtime) {
                setState(() {
                  selectedShowtime = showtime;
                });
              },
              enabled: selectedDate != null,
              isLoading: _isLoadingShowtimes,
            ),
            const SizedBox(width: 11),

            // Book Button
            _buildBookButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    String? value,
    required List<String> items,
    required String hint,
    required void Function(String?)? onChanged,
    required bool enabled,
    bool isLoading = false,
  }) {
    final backgroundColor = !enabled
        ? const Color(0xFFE0E0E0)
        : value == null
            ? const Color(0xFFF5F5FB)
            : Colors.yellow[300];

    final borderColor = !enabled
        ? Colors.grey[400]!
        : value == null
            ? Colors.grey
            : const Color(0xFF6B46C1);

    return Container(
      constraints: const BoxConstraints(minWidth: 135, maxWidth: 185),
      height: 46,
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: value == null ? 1.2 : 2),
      ),
      child: isLoading
          ? const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isDense: true,
                isExpanded: true,
                value: value,
                dropdownColor: Colors.white,
                menuMaxHeight: 290,
                borderRadius: BorderRadius.circular(14),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: enabled ? const Color(0xFFC0AE10) : Colors.grey[500],
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  fontSize: 15,
                ),
                hint: Text(
                  hint,
                  style: TextStyle(
                    color: !enabled
                        ? Colors.grey[500]
                        : value == null
                            ? Colors.grey[700]
                            : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
                onChanged: enabled && items.isNotEmpty ? onChanged : null,
                items: items.isEmpty
                    ? [
                        const DropdownMenuItem(
                          enabled: false,
                          value: '',
                          child: Text(
                            'Chọn bước trước',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ]
                    : items.map((item) {
                        final isSelected = item == value;
                        return DropdownMenuItem(
                          value: item,
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  isSelected ? const Color(0xFFFFF7CB) : null,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 2,
                            ),
                            child: Text(
                              item,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: Colors.black,
                                fontSize: 15,
                                overflow: TextOverflow.ellipsis,
                              ),
                              maxLines: 1,
                            ),
                          ),
                        );
                      }).toList(),
              ),
            ),
    );
  }

  Widget _buildBookButton() {
    final isEnabled = selectedMovie != null &&
        selectedDate != null &&
        selectedShowtime != null;

    return ElevatedButton(
      onPressed: isEnabled ? _handleBooking : null,
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return const Color(0xFF5C41A0);
          }
          return const Color(0xFFFFD600);
        }),
        foregroundColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return Colors.white70;
          }
          return Colors.black;
        }),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
        ),
        textStyle: MaterialStateProperty.all(
          const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1,
          ),
        ),
        elevation: MaterialStateProperty.all(0),
      ),
      child: const Text('ĐẶT VÉ'),
    );
  }

  void _handleBooking() {
    if (selectedMovieId == null ||
        selectedDate == null ||
        selectedShowtime == null) {
      _showError('Vui lòng chọn đầy đủ thông tin');
      return;
    }

    // ✅ FIXED: Navigate with movieId (not movie name)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailScreen(
          data: {
            'id': selectedMovieId,
            'name': selectedMovie,
            'preSelectedDate': selectedDate,
            'preSelectedShowtime': selectedShowtime,
          },
        ),
      ),
    );
  }
}
