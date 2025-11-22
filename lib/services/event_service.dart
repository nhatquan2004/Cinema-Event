import 'package:dio/dio.dart';

import 'api_client.dart';

class EventService {
  final ApiClient _apiClient;

  EventService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Lấy danh sách tất cả sự kiện
  /// Query params: status, category, is_featured, skip, limit
  Future<Map<String, dynamic>> getEvents({
    String status = 'upcoming',
    bool? isFeatured,
    String? category,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'status': status,
        'skip': skip,
        'limit': limit,
      };
      if (isFeatured != null) {
        queryParams['is_featured'] = isFeatured;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      final response = await _apiClient.get(
        '/api/events',
        queryParameters: queryParams,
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

  /// Lấy danh sách sự kiện nổi bật
  /// Query params: skip, limit
  Future<Map<String, dynamic>> getFeaturedEvents({
    int skip = 0,
    int limit = 5,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/events',
        queryParameters: {
          'is_featured': true,
          'status': 'upcoming',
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

  /// ✅ Lấy chi tiết 1 sự kiện - FIXED VERSION
  /// Path param: event_id
  Future<Map<String, dynamic>> getEventDetail(String eventId) async {
    try {
      if (eventId.isEmpty) {
        return {
          'success': false,
          'error': 'Event ID không được để trống',
        };
      }

      print('🔵 EventService: Calling API /api/events/$eventId');
      final response = await _apiClient.get('/api/events/$eventId');

      print('🔵 EventService: Raw response: ${response.data}');

      final eventData = response.data as Map<String, dynamic>;

      // ✅ Parse ticketTypes đúng cách - Handle BOTH snake_case và camelCase
      List<Map<String, dynamic>> ticketTypes = [];
      final rawTickets = eventData['ticket_types'] ?? eventData['ticketTypes'];

      print('🎫 EventService: Raw tickets: $rawTickets');

      if (rawTickets != null && rawTickets is List) {
        for (var t in rawTickets) {
          final ticket = t as Map<String, dynamic>;
          print('🎫 Processing ticket: $ticket');

          final parsedTicket = {
            'id': (ticket['id'] ?? '').toString(),
            'name': (ticket['name'] ?? ticket['ticket_name'] ?? 'Vé thường')
                .toString(),
            'price': _parseInt(ticket['price']),
            'quantity': _parseInt(ticket['available_quantity'] ??
                ticket['quantity'] ??
                ticket['available'] ??
                ticket['availableQuantity'] ??
                0),
          };

          print('✅ Parsed ticket: $parsedTicket');

          if (parsedTicket['id'].toString().isNotEmpty) {
            ticketTypes.add(parsedTicket);
          }
        }
      }

      print('✅ Total parsed tickets: ${ticketTypes.length}');

      // ✅ Parse notes nếu có
      List<String> notes = [];
      final rawNotes = eventData['notes'];
      if (rawNotes != null && rawNotes is List) {
        for (var n in rawNotes) {
          if (n is Map<String, dynamic>) {
            // Backend trả về object với note_text
            notes.add((n['note_text'] ?? n['noteText'] ?? '').toString());
          } else {
            // Hoặc trả về string trực tiếp
            notes.add(n.toString());
          }
        }
      }

      return {
        'success': true,
        'data': {
          'id': (eventData['id'] ?? '').toString(),
          'title': (eventData['title'] ?? 'Không có tiêu đề').toString(),
          'image': (eventData['image'] ?? '').toString(),
          'description': (eventData['description'] ?? '').toString(),
          'category': (eventData['category'] ?? '').toString(),
          'venue': (eventData['venue'] ?? '').toString(),
          'address': (eventData['address'] ?? '').toString(),
          'eventDate': (eventData['event_date'] ?? eventData['eventDate'] ?? '')
              .toString(),
          'endDate':
              (eventData['end_date'] ?? eventData['endDate'] ?? '').toString(),
          'eventTime': (eventData['event_time'] ?? eventData['eventTime'] ?? '')
              .toString(),
          'artist': (eventData['artist'] ?? '').toString(),
          'duration': (eventData['duration'] ?? '').toString(),
          'priceFrom':
              _parseInt(eventData['price_from'] ?? eventData['priceFrom']),
          'rating': _parseDouble(eventData['rating']),
          'isFeatured':
              eventData['is_featured'] ?? eventData['isFeatured'] ?? false,
          'status': (eventData['status'] ?? '').toString(),
          'ticketTypes': ticketTypes, // ✅ Key quan trọng
          'notes': notes,
        },
      };
    } on DioException catch (e) {
      String errorMsg = _apiClient.handleError(e);

      if (e.response?.statusCode == 404) {
        errorMsg = 'Sự kiện không tồn tại hoặc đã bị xóa';
      } else if (e.response?.statusCode == 410) {
        errorMsg = 'Sự kiện đã kết thúc';
      }

      print('❌ EventService Error: $errorMsg');
      print('❌ Response data: ${e.response?.data}');

      return {
        'success': false,
        'error': errorMsg,
      };
    } catch (e, stackTrace) {
      print('❌ EventService Exception: $e');
      print('❌ Stack trace: $stackTrace');
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// ✅ Helper: Parse int safely
  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// ✅ Helper: Parse double safely
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// ✅ Alias: getEventByIdDetail() = getEventDetail()
  /// Dùng cho compatibility
  Future<Map<String, dynamic>> getEventByIdDetail(String eventId) async {
    return getEventDetail(eventId);
  }

  /// Tìm kiếm sự kiện theo từ khóa
  /// Query params: q, status, skip, limit
  Future<Map<String, dynamic>> searchEvents({
    required String query,
    String status = 'upcoming',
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
        '/api/events/search',
        queryParameters: {
          'q': query,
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

  /// Lấy danh sách sự kiện theo danh mục
  /// Query params: category, status, skip, limit
  Future<Map<String, dynamic>> getEventsByCategory({
    required String category,
    String status = 'upcoming',
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      if (category.isEmpty) {
        return {
          'success': false,
          'error': 'Danh mục không được để trống',
        };
      }
      final response = await _apiClient.get(
        '/api/events',
        queryParameters: {
          'category': category,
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

  /// Lấy danh sách các danh mục sự kiện
  Future<Map<String, dynamic>> getCategories() async {
    try {
      final response = await _apiClient.get('/api/events/categories');
      final categories = response.data['categories'] as List?;
      return {
        'success': true,
        'data': categories ?? [],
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

  /// Lấy danh sách các loại vé của sự kiện
  /// Path param: event_id
  Future<Map<String, dynamic>> getTicketTypes(String eventId) async {
    try {
      if (eventId.isEmpty) {
        return {
          'success': false,
          'error': 'Event ID không được để trống',
        };
      }
      final response =
          await _apiClient.get('/api/events/$eventId/ticket-types');
      final ticketTypes = response.data['ticket_types'] as List?;
      return {
        'success': true,
        'data': ticketTypes ?? [],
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

  /// Kiểm tra tính khả dụng của vé
  /// Path params: event_id, ticket_type_id
  /// Query params: quantity
  Future<Map<String, dynamic>> checkTicketAvailability({
    required String eventId,
    required String ticketTypeId,
    required int quantity,
  }) async {
    try {
      if (eventId.isEmpty || ticketTypeId.isEmpty) {
        return {
          'success': false,
          'error': 'Event ID và Ticket Type ID không được để trống',
        };
      }
      if (quantity <= 0) {
        return {
          'success': false,
          'error': 'Số lượng vé phải lớn hơn 0',
        };
      }
      final response = await _apiClient.get(
        '/api/events/$eventId/tickets/$ticketTypeId/check-availability',
        queryParameters: {
          'quantity': quantity,
        },
      );
      return {
        'success': true,
        'data': {
          'available': response.data['available'] ?? false,
          'remainingTickets': response.data['remaining_tickets'] ?? 0,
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

  /// Lấy các ghi chú của sự kiện
  /// Path param: event_id
  Future<Map<String, dynamic>> getEventNotes(String eventId) async {
    try {
      if (eventId.isEmpty) {
        return {
          'success': false,
          'error': 'Event ID không được để trống',
        };
      }
      final response = await _apiClient.get('/api/events/$eventId/notes');
      final notes = response.data['notes'] as List?;
      return {
        'success': true,
        'data': notes ?? [],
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

  /// Lấy sự kiện sắp tới (upcoming)
  /// Query params: skip, limit
  Future<Map<String, dynamic>> getUpcomingEvents({
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/events',
        queryParameters: {
          'status': 'upcoming',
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

  /// Lấy sự kiện đang diễn ra (ongoing)
  /// Query params: skip, limit
  Future<Map<String, dynamic>> getOngoingEvents({
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/events',
        queryParameters: {
          'status': 'ongoing',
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
