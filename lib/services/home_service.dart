// lib/services/home_service.dart
// ✅ COMPLETE & FIXED - ALL BRACES CLOSED

import 'package:dio/dio.dart';

import 'api_client.dart';

class HomeService {
  final ApiClient _apiClient;

  HomeService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Lấy danh sách phim đang chiếu
  /// GET /api/movies?status=showing
  Future<Map<String, dynamic>> getMovies({
    String status = 'showing',
    int skip = 0,
    int limit = 10,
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

      print('✅ Movies API Response: ${response.statusCode}');
      
      // ✅ FIX: Backend returns {movies: [...], skip: X, limit: Y}
      // Extract the movies array from the response
      final responseData = response.data;
      List<dynamic> moviesList = [];
      
      if (responseData is Map) {
        // Backend format: {movies: [...]}
        moviesList = responseData['movies'] ?? [];
        print('   Movies count: ${moviesList.length}');
      } else if (responseData is List) {
        // Direct list format (fallback)
        moviesList = responseData;
        print('   Movies count: ${moviesList.length}');
      }

      return {
        'success': true,
        'data': moviesList, // ✅ Return List directly, not Map
      };
    } on DioException catch (e) {
      print('❌ Movies API Error: ${e.message}');
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      print('❌ Movies Exception: $e');
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy danh sách sự kiện
  /// GET /api/events?is_featured=true
  Future<Map<String, dynamic>> getEvents({
    String status = 'upcoming',
    bool isFeatured = true,
    int skip = 0,
    int limit = 5,
    String? category,
  }) async {
    try {
      final queryParams = {
        'status': status,
        'skip': skip,
        'limit': limit,
        'is_featured': isFeatured,
      };

      if (category != null) {
        queryParams['category'] = category;
      }

      final response = await _apiClient.get(
        '/api/events',
        queryParameters: queryParams,
      );

      print('✅ Events API Response: ${response.statusCode}');
      
      // ✅ FIX: Backend returns {events: [...], total: X, skip: Y, limit: Z}
      // Extract the events array from the response
      final responseData = response.data;
      List<dynamic> eventsList = [];
      
      if (responseData is Map) {
        // Backend format: {events: [...]}
        eventsList = responseData['events'] ?? [];
        print('   Events count: ${eventsList.length}');
      } else if (responseData is List) {
        // Direct list format (fallback)
        eventsList = responseData;
        print('   Events count: ${eventsList.length}');
      }

      return {
        'success': true,
        'data': eventsList, // ✅ Return List directly, not Map
      };
    } on DioException catch (e) {
      print('❌ Events API Error: ${e.message}');
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      print('❌ Events Exception: $e');
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy cả dữ liệu movies và events cùng lúc (tối ưu)
  Future<Map<String, dynamic>> getHomeData() async {
    try {
      // ✅ FIX: Lấy cả phim đang chiếu VÀ sắp chiếu
      final showingMoviesFuture = getMovies(status: 'now_showing', limit: 20);
      final comingSoonMoviesFuture = getMovies(status: 'coming_soon', limit: 20);
      final eventsFuture = getEvents();

      final results = await Future.wait([
        showingMoviesFuture,
        comingSoonMoviesFuture,
        eventsFuture,
      ]);

      final showingResult = results[0];
      final comingSoonResult = results[1];
      final eventsResult = results[2];

      print('📊 Home Data Results:');
      print('   Showing Movies Success: ${showingResult['success']}');
      print('   Coming Soon Movies Success: ${comingSoonResult['success']}');
      print('   Events Success: ${eventsResult['success']}');

      if (showingResult['success'] && comingSoonResult['success'] && eventsResult['success']) {
        // ✅ FIX: Data is already List from getMovies()
        final showingData = showingResult['data'];
        final comingSoonData = comingSoonResult['data'];
        
        List<dynamic> showingMovies = showingData is List ? showingData : [];
        List<dynamic> comingSoonMovies = comingSoonData is List ? comingSoonData : [];
        
        // Merge all movies
        List<dynamic> allMovies = [...showingMovies, ...comingSoonMovies];
        
        print('✅ Total movies: ${allMovies.length} (${showingMovies.length} showing + ${comingSoonMovies.length} coming soon)');
        
        return {
          'success': true,
          'data': {
            'movies': allMovies,
            'events': eventsResult['data'],
          },
        };
      } else {
        return {
          'success': false,
          'error': 'Lỗi khi tải dữ liệu',
          'showingError': showingResult['error'],
          'comingSoonError': comingSoonResult['error'],
          'eventsError': eventsResult['error'],
        };
      }
    } catch (e) {
      print('❌ getHomeData Exception: $e');
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Lấy thông tin banner/promotions
  Future<Map<String, dynamic>> getPromotions({
    int skip = 0,
    int limit = 5,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/promotions',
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
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi: $e',
      };
    }
  }
}
