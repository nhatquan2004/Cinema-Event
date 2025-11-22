// lib/services/event_booking_service.dart
// ✅ FIXED - Remove hardcoded UUID mapping, use real IDs from BE

import 'package:flutter/material.dart';

import 'api_client.dart';

class EventBookingService {
  final ApiClient apiClient;

  EventBookingService({required this.apiClient});

  /// ✅ CREATE EVENT BOOKING
  /// API expects: event_id, tickets: [{ticket_type_id: UUID, quantity: int}]
  Future<Map<String, dynamic>> createEventBooking({
    required String eventId,
    required List<Map<String, dynamic>> tickets,
    required String paymentMethod,
    Map<String, dynamic>? customerInfo,
    String? promoCode,
  }) async {
    try {
      debugPrint('\n╔════════════════════════════════════════════════╗');
      debugPrint('║ 🎫 TẠO EVENT BOOKING ║');
      debugPrint('╚════════════════════════════════════════════════╝');

      // ✅ Validate tickets
      if (tickets.isEmpty) {
        debugPrint('❌ No tickets provided');
        return {
          'success': false,
          'error': 'Không có vé được chọn',
        };
      }

      // ✅ Validate each ticket has required fields
      for (var ticket in tickets) {
        if (!ticket.containsKey('ticket_type_id') ||
            !ticket.containsKey('quantity')) {
          debugPrint('❌ Invalid ticket format: $ticket');
          return {
            'success': false,
            'error': 'Dữ liệu vé không hợp lệ',
          };
        }

        final ticketTypeId = ticket['ticket_type_id'];
        final quantity = ticket['quantity'];

        if (ticketTypeId == null ||
            ticketTypeId.toString().isEmpty ||
            quantity == null ||
            quantity <= 0) {
          debugPrint('❌ Invalid ticket data: $ticket');
          return {
            'success': false,
            'error': 'Thông tin vé không hợp lệ',
          };
        }
      }

      // ✅ Build payload EXACTLY as backend expects
      final payload = {
        'event_id': eventId,
        'tickets': tickets
            .map((t) => {
                  'ticket_type_id': t['ticket_type_id'],
                  'quantity': t['quantity'],
                })
            .toList(),
        'customer_info': customerInfo ?? {},
      };

      // Add optional promo code
      if (promoCode != null && promoCode.isNotEmpty) {
        payload['promo_code'] = promoCode;
      }

      debugPrint('\n[1️⃣] PAYLOAD:');
      debugPrint('  Event ID: $eventId');
      debugPrint('  Tickets: ${payload['tickets']}');
      debugPrint('  Customer: ${customerInfo?.keys.toList()}');

      debugPrint('\n[2️⃣] SENDING REQUEST:');
      debugPrint('  POST /api/event-bookings');

      final response = await apiClient.post(
        '/api/event-bookings',
        data: payload,
      );

      debugPrint('\n[3️⃣] RESPONSE: ${response.statusCode}');

      // ✅ Handle success (201 Created)
      if (response.statusCode == 201) {
        final data = response.data as Map?;
        final bookingId = data?['id'] as String?;
        final bookingCode = data?['booking_code'] as String?;

        debugPrint('  ✅ SUCCESS!');
        debugPrint('  Booking ID: $bookingId');
        debugPrint('  Booking Code: $bookingCode');

        return {
          'success': true,
          'data': {
            'bookingId': bookingId,
            'bookingCode': bookingCode,
            'totalAmount': data?['total_amount'],
            'bookingStatus': data?['booking_status'],
          },
        };
      }

      // ✅ Handle 400 - Bad Request
      if (response.statusCode == 400) {
        final detail = response.data?['detail'] ?? 'Bad request';
        debugPrint('  ❌ 400 BAD REQUEST: $detail');
        return {
          'success': false,
          'error': 'Yêu cầu không hợp lệ: $detail',
        };
      }

      // ✅ Handle 422 - Validation Error
      if (response.statusCode == 422) {
        final detail = response.data?['detail'] ?? 'Validation error';
        debugPrint('  ❌ 422 VALIDATION ERROR: $detail');
        return {
          'success': false,
          'error': 'Dữ liệu không hợp lệ: $detail',
        };
      }

      // ✅ Handle 404 - Not Found
      if (response.statusCode == 404) {
        debugPrint('  ❌ 404 NOT FOUND');
        return {
          'success': false,
          'error': 'Sự kiện không tồn tại',
        };
      }

      // ✅ Handle other errors
      debugPrint('  ❌ ERROR ${response.statusCode}');
      return {
        'success': false,
        'error': 'Lỗi server: ${response.statusCode}',
      };
    } catch (e, stackTrace) {
      debugPrint('\n❌ EXCEPTION: ${e.runtimeType}');
      debugPrint('  Message: $e');
      debugPrint('  Stack: $stackTrace');
      return {
        'success': false,
        'error': 'Lỗi kết nối: $e',
      };
    }
  }

  /// ✅ GET EVENT BOOKING DETAIL
  Future<Map<String, dynamic>> getEventBookingDetail(String bookingId) async {
    try {
      final response = await apiClient.get('/api/event-bookings/$bookingId');
      if (response.statusCode == 200) {
        final data = response.data as Map;
        debugPrint('✅ Fetched event booking detail: $bookingId');
        return {
          'success': true,
          'data': data,
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'error': 'Booking không tồn tại',
        };
      } else {
        return {
          'success': false,
          'error': 'Không thể tải booking',
        };
      }
    } catch (e) {
      debugPrint('❌ Error fetching event booking detail: $e');
      return {
        'success': false,
        'error': 'Lỗi: $e',
      };
    }
  }

  /// ✅ GET USER EVENT BOOKINGS
  Future<Map<String, dynamic>> getUserEventBookings({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await apiClient.get(
        '/api/users/me/event-bookings?limit=$limit&offset=$offset',
      );
      if (response.statusCode == 200) {
        final data = response.data as Map;
        final bookings = data['bookings'] as List? ?? [];
        debugPrint('✅ Fetched ${bookings.length} user event bookings');
        return {
          'success': true,
          'data': bookings,
          'total': data['total'],
        };
      } else {
        return {
          'success': false,
          'error': 'Không thể tải danh sách booking',
        };
      }
    } catch (e) {
      debugPrint('❌ Error fetching user event bookings: $e');
      return {
        'success': false,
        'error': 'Lỗi: $e',
      };
    }
  }

  /// ✅ CANCEL EVENT BOOKING
  Future<Map<String, dynamic>> cancelEventBooking(String bookingId) async {
    try {
      final response = await apiClient.put(
        '/api/event-bookings/$bookingId/cancel',
        data: {},
      );
      if (response.statusCode == 200) {
        debugPrint('✅ Event booking cancelled: $bookingId');
        return {
          'success': true,
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'error': 'Không thể hủy booking',
        };
      }
    } catch (e) {
      debugPrint('❌ Error cancelling event booking: $e');
      return {
        'success': false,
        'error': 'Lỗi: $e',
      };
    }
  }
}
