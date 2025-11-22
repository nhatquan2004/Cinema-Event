import 'package:dio/dio.dart';

import 'api_client.dart';

class MovieService {
  final ApiClient _apiClient;

  MovieService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Lấy danh sách phim (có filter theo status, skip, limit)
  /// GET /api/movies
  Future<Map<String, dynamic>> getMovies({
    String status = 'showing', // showing, coming_soon, ended
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/movies',
        queryParameters: {
          'status': status,
          'skip': skip,
          'limit': limit,
        },
      );

      return {
        'success': true,
        'data': response.data,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy chi tiết 1 phim
  /// GET /api/movies/{movie_id}
  /// Dùng cho: MovieDetailScreen
  Future<Map<String, dynamic>> getMovieDetail(String movieId) async {
    try {
      if (movieId.isEmpty) {
        return {
          'success': false,
          'error': 'Movie ID không được để trống',
        };
      }

      final response = await _apiClient.get('/api/movies/$movieId');

      final movieData = response.data;

      return {
        'success': true,
        'data': {
          'id': movieData['id'] ?? '',
          'name': movieData['name'] ?? '',
          'img': movieData['img'] ?? '',
          'description': movieData['description'] ?? '',
          'genre': movieData['genre'] ?? '',
          'duration': movieData['duration'] ?? '',
          'label': movieData['label'] ?? '',
          'director': movieData['director'] ?? '',
          'cast': movieData['cast'] ?? '',
          'startDate': movieData['start_date'] ?? '',
          'endDate': movieData['end_date'] ?? '',
          'rating': (movieData['rating'] ?? 0).toDouble(),
          'isFeatured': movieData['is_featured'] ?? false,
          'status': movieData['status'] ?? '',
          'trailerUrl': movieData['trailer_url'] ?? '',
        },
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return {
          'success': false,
          'error': 'Phim không tìm thấy',
        };
      } else if (e.response?.statusCode == 410) {
        return {
          'success': false,
          'error': 'Phim đã kết thúc chiếu',
        };
      }
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách suất chiếu của phim
  /// GET /api/showtimes
  /// Dùng cho: MovieInfoScreen
  Future<Map<String, dynamic>> getShowtimes({
    required String movieId,
    String? cinemaId,
    String? showDate,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      if (movieId.isEmpty) {
        return {
          'success': false,
          'error': 'Movie ID không được để trống',
        };
      }

      final queryParams = <String, dynamic>{
        'movie_id': movieId,
        'skip': skip,
        'limit': limit,
      };

      if (cinemaId != null && cinemaId.isNotEmpty) {
        queryParams['cinema_id'] = cinemaId;
      }

      if (showDate != null && showDate.isNotEmpty) {
        queryParams['show_date'] = showDate;
      }

      final response = await _apiClient.get(
        '/api/showtimes',
        queryParameters: queryParams,
      );

      final showtimes = response.data['showtimes'] as List<dynamic>?;

      return {
        'success': true,
        'data': {
          'showtimes': showtimes ?? [],
          'total': response.data['total'] ?? 0,
          'skip': response.data['skip'] ?? 0,
          'limit': response.data['limit'] ?? 20,
        },
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy chi tiết suất chiếu + sơ đồ ghế
  /// GET /api/showtimes/{showtime_id}
  /// Dùng cho: MovieDetailScreen (phần chọn ghế)
  Future<Map<String, dynamic>> getShowtimeDetail(String showtimeId) async {
    try {
      if (showtimeId.isEmpty) {
        return {
          'success': false,
          'error': 'Showtime ID không được để trống',
        };
      }

      final response = await _apiClient.get('/api/showtimes/$showtimeId');

      final showtimeData = response.data;
      final seats = showtimeData['seats'] as List<dynamic>? ?? [];

      return {
        'success': true,
        'data': {
          'id': showtimeData['id'] ?? '',
          'movie': showtimeData['movie'] ?? {},
          'cinema': showtimeData['cinema'] ?? {},
          'screeningRoom': showtimeData['screening_room'] ?? '',
          'showDate': showtimeData['show_date'] ?? '',
          'showTime': showtimeData['show_time'] ?? '',
          'availableSeats': showtimeData['available_seats'] ?? 0,
          'totalSeats': showtimeData['total_seats'] ?? 0,
          'seats': seats.map((seat) {
            return {
              'id': seat['id'] ?? '',
              'row': seat['row'] ?? '',
              'number': seat['number'] ?? 0,
              'seatType': seat['seat_type'] ?? 'standard',
              'isAvailable': seat['is_available'] ?? false,
            };
          }).toList(),
        },
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return {
          'success': false,
          'error': 'Suất chiếu không tìm thấy',
        };
      }
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách phim đang chiếu
  /// GET /api/movies?status=showing
  Future<Map<String, dynamic>> getNowShowingMovies({
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/movies',
        queryParameters: {
          'status': 'showing',
          'skip': skip,
          'limit': limit,
        },
      );

      return {
        'success': true,
        'data': response.data,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách phim sắp chiếu
  /// GET /api/movies?status=coming_soon
  Future<Map<String, dynamic>> getComingSoonMovies({
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/movies',
        queryParameters: {
          'status': 'coming_soon',
          'skip': skip,
          'limit': limit,
        },
      );

      return {
        'success': true,
        'data': response.data,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Tìm kiếm phim
  /// GET /api/movies/search
  Future<Map<String, dynamic>> searchMovies({
    required String query,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      if (query.isEmpty) {
        return {
          'success': false,
          'error': 'Từ khóa tìm kiếm không được để trống',
        };
      }

      final response = await _apiClient.get(
        '/api/movies/search',
        queryParameters: {
          'q': query,
          'skip': skip,
          'limit': limit,
        },
      );

      return {
        'success': true,
        'data': response.data,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách phim nổi bật
  /// GET /api/movies?is_featured=true
  Future<Map<String, dynamic>> getFeaturedMovies({
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/movies',
        queryParameters: {
          'is_featured': true,
          'status': 'showing',
          'skip': skip,
          'limit': limit,
        },
      );

      return {
        'success': true,
        'data': response.data,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách suất chiếu theo ngày cụ thể
  /// GET /api/showtimes?movie_id={id}&show_date={date}
  Future<Map<String, dynamic>> getShowtimesByDate({
    required String movieId,
    required String showDate, // Format: YYYY-MM-DD
  }) async {
    try {
      if (movieId.isEmpty || showDate.isEmpty) {
        return {
          'success': false,
          'error': 'Movie ID và Show Date không được để trống',
        };
      }

      final response = await _apiClient.get(
        '/api/showtimes',
        queryParameters: {
          'movie_id': movieId,
          'show_date': showDate,
        },
      );

      final showtimes = response.data['showtimes'] as List<dynamic>?;

      return {
        'success': true,
        'data': showtimes ?? [],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách suất chiếu theo rạp cụ thể
  /// GET /api/showtimes?movie_id={id}&cinema_id={id}
  Future<Map<String, dynamic>> getShowtimesByCinema({
    required String movieId,
    required String cinemaId,
    String? showDate,
  }) async {
    try {
      if (movieId.isEmpty || cinemaId.isEmpty) {
        return {
          'success': false,
          'error': 'Movie ID và Cinema ID không được để trống',
        };
      }

      final queryParams = <String, dynamic>{
        'movie_id': movieId,
        'cinema_id': cinemaId,
      };

      if (showDate != null && showDate.isNotEmpty) {
        queryParams['show_date'] = showDate;
      }

      final response = await _apiClient.get(
        '/api/showtimes',
        queryParameters: queryParams,
      );

      final showtimes = response.data['showtimes'] as List<dynamic>?;

      return {
        'success': true,
        'data': showtimes ?? [],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Kiểm tra tính khả dụng của ghế
  /// GET /api/showtimes/{showtime_id}/check-seats
  Future<Map<String, dynamic>> checkSeatsAvailability({
    required String showtimeId,
    required List<String> seatIds,
  }) async {
    try {
      if (showtimeId.isEmpty || seatIds.isEmpty) {
        return {
          'success': false,
          'error': 'Showtime ID và Seat IDs không được để trống',
        };
      }

      final response = await _apiClient.get(
        '/api/showtimes/$showtimeId/check-seats',
        queryParameters: {
          'seat_ids': seatIds.join(','),
        },
      );

      return {
        'success': true,
        'data': {
          'allAvailable': response.data['all_available'] ?? false,
          'availableSeats': response.data['available_seats'] ?? [],
          'unavailableSeats': response.data['unavailable_seats'] ?? [],
        },
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy đánh giá và review của phim
  /// GET /api/movies/{movie_id}/reviews
  Future<Map<String, dynamic>> getMovieReviews({
    required String movieId,
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      if (movieId.isEmpty) {
        return {
          'success': false,
          'error': 'Movie ID không được để trống',
        };
      }

      final response = await _apiClient.get(
        '/api/movies/$movieId/reviews',
        queryParameters: {
          'skip': skip,
          'limit': limit,
        },
      );

      return {
        'success': true,
        'data': response.data,
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return {
          'success': false,
          'error': 'Phim không tìm thấy',
        };
      }
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Thêm review cho phim
  /// POST /api/movies/{movie_id}/reviews
  Future<Map<String, dynamic>> addMovieReview({
    required String movieId,
    required double rating, // 0-5
    String? comment,
  }) async {
    try {
      if (movieId.isEmpty) {
        return {
          'success': false,
          'error': 'Movie ID không được để trống',
        };
      }

      if (rating < 0 || rating > 5) {
        return {
          'success': false,
          'error': 'Rating phải từ 0 đến 5',
        };
      }

      final data = <String, dynamic>{
        'rating': rating,
      };

      if (comment != null && comment.isNotEmpty) {
        data['comment'] = comment;
      }

      final response = await _apiClient.post(
        '/api/movies/$movieId/reviews',
        data: data,
      );

      return {
        'success': true,
        'message': 'Đã thêm đánh giá',
        'data': response.data,
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return {
          'success': false,
          'error': 'Vui lòng đăng nhập lại',
        };
      } else if (e.response?.statusCode == 404) {
        return {
          'success': false,
          'error': 'Phim không tìm thấy',
        };
      }
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách thể loại phim
  /// GET /api/movies/genres
  Future<Map<String, dynamic>> getGenres() async {
    try {
      final response = await _apiClient.get('/api/movies/genres');

      final genres = response.data['genres'] as List<dynamic>?;

      return {
        'success': true,
        'data': genres ?? [],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy phim theo thể loại
  /// GET /api/movies?genre={genre}
  Future<Map<String, dynamic>> getMoviesByGenre({
    required String genre,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      if (genre.isEmpty) {
        return {
          'success': false,
          'error': 'Thể loại không được để trống',
        };
      }

      final response = await _apiClient.get(
        '/api/movies',
        queryParameters: {
          'genre': genre,
          'skip': skip,
          'limit': limit,
        },
      );

      return {
        'success': true,
        'data': response.data,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }
}
