import 'package:dio/dio.dart';
import '../models/ticket.dart';
import '../models/ticket_statistics.dart';
import 'api_client.dart';

/// Service để quản lý tickets qua REST API
/// Backend: FastAPI
class TicketService {
  final ApiClient _apiClient;

  TicketService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// GET /api/tickets/current
  /// Lấy danh sách vé hiện tại (chưa sử dụng, chưa hết hạn)
  /// 
  /// Returns: List<Ticket>
  Future<List<Ticket>> getCurrentTickets() async {
    try {
      final response = await _apiClient.get('/api/tickets/current');
      
      if (response.data == null) {
        return [];
      }

      // Handle both formats: {tickets: [...]} or [...]
      List<dynamic> ticketsData;
      if (response.data is List) {
        ticketsData = response.data as List<dynamic>;
      } else if (response.data is Map) {
        ticketsData = (response.data as Map<String, dynamic>)['tickets'] ?? [];
      } else {
        print('⚠️ Unexpected response format: ${response.data.runtimeType}');
        return [];
      }
      
      return ticketsData.map((json) => Ticket.fromJson(json)).toList();
    } on DioException catch (e) {
      print('❌ Error loading current tickets: ${e.message}');
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized - Please login again');
      }
      return [];
    } catch (e) {
      print('❌ Unexpected error loading current tickets: $e');
      return [];
    }
  }

  /// GET /api/tickets/past
  /// Lấy lịch sử vé đã sử dụng hoặc hết hạn
  /// 
  /// Query params:
  /// - period: "week" | "month" | "year"
  /// - month: 1-12
  /// - year: 2024
  /// 
  /// Returns: List<Ticket>
  Future<List<Ticket>> getPastTickets({
    String? period,
    int? month,
    int? year,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (period != null) queryParams['period'] = period;
      if (month != null) queryParams['month'] = month;
      if (year != null) queryParams['year'] = year;

      final response = await _apiClient.get(
        '/api/tickets/past',
        queryParameters: queryParams,
      );
      
      if (response.data == null) {
        return [];
      }

      // Handle both formats: {tickets: [...]} or [...]
      List<dynamic> ticketsData;
      if (response.data is List) {
        ticketsData = response.data as List<dynamic>;
      } else if (response.data is Map) {
        ticketsData = (response.data as Map<String, dynamic>)['tickets'] ?? [];
      } else {
        print('⚠️ Unexpected response format: ${response.data.runtimeType}');
        return [];
      }
      
      return ticketsData.map((json) => Ticket.fromJson(json)).toList();
    } on DioException catch (e) {
      print('❌ Error loading past tickets: ${e.message}');
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized - Please login again');
      }
      return [];
    } catch (e) {
      print('❌ Unexpected error loading past tickets: $e');
      return [];
    }
  }

  /// GET /api/tickets/statistics
  /// Lấy thống kê vé theo period/month/year
  /// 
  /// Query params:
  /// - period: "week" | "month" | "year"
  /// - month: 1-12
  /// - year: 2024
  /// 
  /// Returns: TicketStatistics
  Future<TicketStatistics> getTicketStatistics({
    String? period,
    int? month,
    int? year,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (period != null) queryParams['period'] = period;
      if (month != null) queryParams['month'] = month;
      if (year != null) queryParams['year'] = year;

      final response = await _apiClient.get(
        '/api/tickets/statistics',
        queryParameters: queryParams,
      );
      
      if (response.data == null) {
        throw Exception('No data received from server');
      }

      return TicketStatistics.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ Error loading statistics: ${e.message}');
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized - Please login again');
      }
      // Return empty statistics on error
      return TicketStatistics(
        totalSpent: 0,
        totalBookings: 0,
        totalTickets: 0,
        period: period ?? 'week',
        month: month,
        year: year,
        periodDisplay: _getPeriodDisplay(period, month, year),
      );
    } catch (e) {
      print('❌ Unexpected error loading statistics: $e');
      rethrow;
    }
  }

  /// PUT /api/tickets/{id}/cancel
  /// Hủy vé
  /// 
  /// Params:
  /// - ticketId: ID của vé cần hủy
  /// - ticketType: "movie" hoặc "event"
  /// 
  /// Throws: Exception nếu hủy thất bại
  Future<void> cancelTicket(String ticketId, String ticketType) async {
    try {
      await _apiClient.put(
        '/api/tickets/$ticketId/cancel?ticket_type=$ticketType',
      );
      print('✅ Ticket cancelled successfully: $ticketId');
    } on DioException catch (e) {
      print('❌ Error cancelling ticket: ${e.message}');
      
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized - Please login again');
      } else if (e.response?.statusCode == 404) {
        throw Exception('Ticket not found');
      } else if (e.response?.statusCode == 400) {
        final message = e.response?.data['message'] ?? 'Cannot cancel this ticket';
        throw Exception(message);
      }
      
      throw Exception('Failed to cancel ticket: ${e.message}');
    } catch (e) {
      print('❌ Unexpected error cancelling ticket: $e');
      rethrow;
    }
  }

  /// GET /api/tickets/{id}
  /// Lấy chi tiết vé
  /// 
  /// Params:
  /// - ticketId: ID của vé
  /// 
  /// Returns: Ticket
  Future<Ticket> getTicketDetail(String ticketId) async {
    try {
      final response = await _apiClient.get('/api/tickets/$ticketId');
      
      if (response.data == null) {
        throw Exception('No data received from server');
      }

      return Ticket.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ Error loading ticket detail: ${e.message}');
      
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized - Please login again');
      } else if (e.response?.statusCode == 404) {
        throw Exception('Ticket not found');
      }
      
      throw Exception('Failed to load ticket detail: ${e.message}');
    } catch (e) {
      print('❌ Unexpected error loading ticket detail: $e');
      rethrow;
    }
  }

  /// Helper: Generate period display text
  String _getPeriodDisplay(String? period, int? month, int? year) {
    if (month != null && year != null) {
      return 'Tháng $month/$year';
    } else if (month != null) {
      return 'Tháng $month';
    } else if (year != null) {
      return 'Năm $year';
    } else if (period == 'week') {
      return 'Tuần này';
    } else if (period == 'month') {
      return 'Tháng này';
    } else if (period == 'year') {
      return 'Năm nay';
    }
    return 'Tất cả';
  }
}
