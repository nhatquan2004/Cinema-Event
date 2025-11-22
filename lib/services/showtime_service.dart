import 'package:dio/dio.dart';
import 'api_client.dart';

/// Service để quản lý showtimes qua REST API
class ShowtimeService {
  final ApiClient _apiClient;

  ShowtimeService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// GET /api/showtimes?movie_id={id}
  /// Lấy danh sách lịch chiếu theo phim
  Future<List<Map<String, dynamic>>> getShowtimesByMovie(String movieId) async {
    try {
      final response = await _apiClient.get(
        '/api/showtimes',
        queryParameters: {'movie_id': movieId},
      );
      
      if (response.data != null && response.data['showtimes'] != null) {
        return List<Map<String, dynamic>>.from(response.data['showtimes']);
      }
      return [];
    } on DioException catch (e) {
      print('❌ Error loading showtimes: ${e.message}');
      return [];
    } catch (e) {
      print('❌ Unexpected error loading showtimes: $e');
      return [];
    }
  }

  /// GET /api/showtimes/{showtime_id}
  /// Lấy chi tiết showtime bao gồm danh sách ghế và ghế đã đặt
  Future<Map<String, dynamic>?> getShowtimeDetail(String showtimeId) async {
    try {
      final response = await _apiClient.get('/api/showtimes/$showtimeId');
      return response.data;
    } on DioException catch (e) {
      print('❌ Error loading showtime detail: ${e.message}');
      return null;
    } catch (e) {
      print('❌ Unexpected error loading showtime detail: $e');
      return null;
    }
  }

  /// Group showtimes theo date và cinema
  Map<String, Map<String, List<Map<String, dynamic>>>> groupShowtimesByDateAndCinema(
    List<Map<String, dynamic>> showtimes
  ) {
    final grouped = <String, Map<String, List<Map<String, dynamic>>>>{};
    
    for (var showtime in showtimes) {
      final date = showtime['show_date'] as String;
      final cinema = showtime['cinema'] as Map<String, dynamic>;
      final cinemaId = cinema['id'] as String;
      
      if (!grouped.containsKey(date)) {
        grouped[date] = {};
      }
      
      if (!grouped[date]!.containsKey(cinemaId)) {
        grouped[date]![cinemaId] = [];
      }
      
      grouped[date]![cinemaId]!.add(showtime);
    }
    
    return grouped;
  }

  /// Extract unique dates từ showtimes và sort
  List<String> extractSortedDates(List<Map<String, dynamic>> showtimes) {
    final dates = showtimes
        .map((s) => s['show_date'] as String)
        .toSet()
        .toList();
    dates.sort();
    return dates;
  }
}
