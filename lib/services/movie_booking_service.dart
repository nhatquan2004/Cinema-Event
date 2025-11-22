// lib/services/movie_booking_service.dart
// ✅ FINAL FIX - 100% MATCH BACKEND API v17:25

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'api_client.dart';

class MovieBookingService {
  final ApiClient apiClient;

  MovieBookingService({required this.apiClient});

  /// ✅ UUID validation helper
  static bool isValidUUID(String value) {
    if (value.isEmpty) return false;
    final uuidPattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      caseSensitive: false,
    );
    return uuidPattern.hasMatch(value.toString());
  }

  /// ✅ CREATE BOOKING - 100% BACKEND COMPATIBLE
  /// POST /api/bookings
  /// EXPECTS EXACTLY:
  /// {
  ///   "showtime_id": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
  ///   "seat_ids": ["5fa85f64-5717-4562-b3fc-2c963f66afa6"],
  ///   "customer_info": {
  ///     "name": "string",
  ///     "email": "string",
  ///     "phone": "string"
  ///   }
  /// }
  Future<Map<String, dynamic>> createMovieBooking({
    required String showtimeId,
    required List<String> seatIds,
    required Map<String, dynamic> customerInfo,
    Map<String, int>? ticketCounts,  // ticket_type_id -> count
    String? promoCode,
  }) async {
    try {
      debugPrint('\n╔═══════════════════════════════════════════════╗');
      debugPrint('║ 📤 TẠO BOOKING - API BACKEND 100% MATCH     ║');
      debugPrint('╚═══════════════════════════════════════════════╝');

      // ✅ STEP 1: Validate showtime_id
      debugPrint('\n[1️⃣] VALIDATE SHOWTIME_ID:');
      final cleanShowtimeId = showtimeId.toString().trim();
      debugPrint('   Raw: $showtimeId');
      debugPrint('   Length: ${cleanShowtimeId.length}');

      if (!isValidUUID(cleanShowtimeId)) {
        debugPrint('   ❌ INVALID UUID FORMAT');
        return {
          'success': false,
          'error': 'Showtime ID không hợp lệ (không phải UUID)',
          'code': 'INVALID_SHOWTIME_ID',
        };
      }
      debugPrint('   ✅ VALID UUID: $cleanShowtimeId');

      // ✅ STEP 2: Validate & clean seat_ids
      debugPrint('\n[2️⃣] VALIDATE SEAT_IDS:');
      debugPrint('   Input: ${seatIds.length} seats');
      final List<String> validSeatIds = [];

      for (int i = 0; i < seatIds.length; i++) {
        final seatId = seatIds[i];
        final cleanSeatId = seatId.toString().trim();

        if (cleanSeatId.isEmpty) {
          debugPrint('   [$i] ❌ EMPTY - SKIP');
          continue;
        }

        if (!isValidUUID(cleanSeatId)) {
          debugPrint('   [$i] ❌ NOT UUID: $cleanSeatId - SKIP');
          continue;
        }

        validSeatIds.add(cleanSeatId);
        debugPrint('   [$i] ✅ $cleanSeatId');
      }

      debugPrint('\n   ✅ TOTAL VALID: ${validSeatIds.length} seats');

      if (validSeatIds.isEmpty) {
        debugPrint('   ❌ NO VALID SEATS!');
        return {
          'success': false,
          'error': 'Phải chọn ít nhất 1 ghế',
          'code': 'NO_VALID_SEATS',
        };
      }

      // ✅ STEP 3: Validate customer_info
      debugPrint('\n[3️⃣] VALIDATE CUSTOMER_INFO:');
      final name = _getStringField(
            customerInfo,
            ['name', 'userName', 'customer_name', 'fullName'],
          )?.trim() ??
          '';
      final email = _getStringField(
            customerInfo,
            ['email', 'userEmail', 'customer_email', 'emailAddress'],
          )?.trim() ??
          '';
      final phone = _getStringField(
            customerInfo,
            [
              'phone',
              'phoneNumber',
              'userPhone',
              'customer_phone',
              'phonenumber'
            ],
          )?.trim() ??
          '';

      debugPrint('   Name: "$name" ${name.isNotEmpty ? "✅" : "❌"}');
      debugPrint('   Email: "$email" ${email.isNotEmpty ? "✅" : "❌"}');
      debugPrint('   Phone: "$phone" ${phone.isNotEmpty ? "✅" : "❌"}');

      if (name.isEmpty || email.isEmpty || phone.isEmpty) {
        debugPrint('   ❌ MISSING CUSTOMER INFO');
        return {
          'success': false,
          'error': 'Vui lòng cung cấp đầy đủ: tên, email, điện thoại',
          'code': 'INCOMPLETE_CUSTOMER_INFO',
        };
      }
      debugPrint('   ✅ ALL CUSTOMER INFO COMPLETE');

      // ✅ STEP 4: Build payload - EXACT BACKEND FORMAT
      debugPrint('\n[4️⃣] BUILD REQUEST PAYLOAD:');
      
      // Build seats array with ticket types if provided
      List<Map<String, String>>? seatsWithTypes;
      if (ticketCounts != null && ticketCounts.isNotEmpty) {
        seatsWithTypes = [];
        int seatIndex = 0;
        
        for (var entry in ticketCounts.entries) {
          final ticketTypeId = entry.key;
          final count = entry.value;
          
          for (int i = 0; i < count && seatIndex < validSeatIds.length; i++) {
            seatsWithTypes.add({
              'seat_id': validSeatIds[seatIndex],
              'ticket_type_id': ticketTypeId,
            });
            seatIndex++;
          }
        }
        debugPrint('   Seats with types: ${seatsWithTypes.length}');
      }
      
      final Map<String, dynamic> payload = {
        'showtime_id': cleanShowtimeId,
        'seat_ids': validSeatIds,  // Keep for backward compatibility
        if (seatsWithTypes != null) 'seats': seatsWithTypes,  // New format
        'customer_info': {
          'name': name,
          'email': email,
          'phone': phone,
        },
      };

      if (promoCode != null && promoCode.toString().trim().isNotEmpty) {
        payload['promo_code'] = promoCode.toString().trim();
        debugPrint('   Promo: ${payload['promo_code']}');
      }

      final jsonBody = jsonEncode(payload);
      debugPrint('   📋 JSON (${jsonBody.length} bytes)');
      debugPrint('   $jsonBody');

      // ✅ STEP 5: Send POST request
      debugPrint('\n[5️⃣] SEND REQUEST:');
      debugPrint('   POST /api/bookings');
      debugPrint('   Content-Type: application/json');

      final response = await apiClient.post(
        '/api/bookings',
        data: payload,
      );

      debugPrint('\n   📥 Response: ${response.statusCode}');

      // ✅ STEP 6: Handle responses
      if (response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        debugPrint('   ✅ SUCCESS!');
        debugPrint('   Booking ID: ${data['id']}');
        debugPrint('   Booking Code: ${data['booking_code']}');

        return {
          'success': true,
          'data': {
            'id': data['id']?.toString(),
            'booking_code': data['booking_code']?.toString(),
            'showtime': data['showtime'],
            'seats': data['seats'],
            'total_tickets': data['total_tickets'],
            'subtotal': data['subtotal'] ?? 0,
            'service_fee': data['service_fee'] ?? 0,
            'total_amount': data['total_amount'] ?? 0,
            'payment_status': data['payment_status'] ?? 'pending',
            'booking_status': data['booking_status'] ?? 'pending_payment',
            'booked_at': data['booked_at'],
          },
        };
      }

      // Handle 422 - Validation Error
      if (response.statusCode == 422) {
        final detail = response.data?['detail'] ?? 'Validation error';
        debugPrint('   ❌ 422 UNPROCESSABLE ENTITY');
        debugPrint('   Detail: $detail');
        return {
          'success': false,
          'error': 'Dữ liệu không hợp lệ: $detail',
          'code': 'VALIDATION_ERROR',
          'details': response.data,
        };
      }

      // Handle 400 - Bad Request
      if (response.statusCode == 400) {
        final detail = response.data?['detail'] ?? 'Bad request';
        debugPrint('   ❌ 400 BAD REQUEST: $detail');
        return {
          'success': false,
          'error': 'Yêu cầu không hợp lệ: $detail',
          'code': 'BAD_REQUEST',
        };
      }

      // Handle 404 - Not Found
      if (response.statusCode == 404) {
        debugPrint('   ❌ 404 NOT FOUND');
        return {
          'success': false,
          'error': 'Suất chiếu không tồn tại',
          'code': 'SHOWTIME_NOT_FOUND',
        };
      }

      // Handle other errors
      debugPrint('   ❌ ERROR ${response.statusCode}');
      debugPrint('   Response: ${response.data}');
      return {
        'success': false,
        'error': 'Lỗi server: ${response.statusCode}',
        'code': 'SERVER_ERROR',
      };
    } on DioException catch (e) {
      debugPrint('\n❌ DIO EXCEPTION: ${e.type}');
      debugPrint('   Message: ${e.message}');
      debugPrint('   Status: ${e.response?.statusCode}');

      if (e.type == DioExceptionType.connectionTimeout) {
        return {
          'success': false,
          'error': 'Hết thời gian kết nối',
          'code': 'TIMEOUT'
        };
      } else if (e.type == DioExceptionType.receiveTimeout) {
        return {
          'success': false,
          'error': 'Server phản hồi chậm',
          'code': 'TIMEOUT'
        };
      } else if (e.type == DioExceptionType.unknown) {
        return {
          'success': false,
          'error': 'Không có kết nối mạng',
          'code': 'NO_NETWORK'
        };
      }

      return {
        'success': false,
        'error': 'Lỗi kết nối: ${e.message}',
        'code': 'CONNECTION_ERROR'
      };
    } catch (e, stack) {
      debugPrint('\n❌ EXCEPTION: ${e.runtimeType}');
      debugPrint('   Message: $e');
      debugPrint('   Stack: $stack');
      return {
        'success': false,
        'error': 'Lỗi: $e',
        'code': 'UNKNOWN_ERROR',
      };
    }
  }

  /// Helper: Get string field from map with multiple key options
  String? _getStringField(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (map.containsKey(key)) {
        final value = map[key];
        if (value != null) {
          final str = value.toString().trim();
          if (str.isNotEmpty) return str;
        }
      }
    }
    return null;
  }

  /// Get booking detail
  Future<Map<String, dynamic>> getBookingDetail(String bookingId) async {
    try {
      final response = await apiClient.get('/api/bookings/$bookingId');
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data};
      }
      return {'success': false, 'error': 'Failed'};
    } catch (e) {
      return {'success': false, 'error': 'Exception: $e'};
    }
  }

  /// Get user bookings
  Future<Map<String, dynamic>> getUserBookings({
    String? status,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      String url = '/api/users/me/bookings?skip=$skip&limit=$limit';
      if (status != null && status.isNotEmpty) {
        url += '&status=$status';
      }
      final response = await apiClient.get(url);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['bookings'] ?? [],
          'total': response.data['total'] ?? 0
        };
      }
      return {'success': false, 'error': 'Failed'};
    } catch (e) {
      return {'success': false, 'error': 'Exception: $e'};
    }
  }

  /// Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final response = await apiClient.put(
        '/api/bookings/$bookingId/cancel',
        data: {},
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data};
      }
      return {'success': false, 'error': 'Failed'};
    } catch (e) {
      return {'success': false, 'error': 'Exception: $e'};
    }
  }
}
