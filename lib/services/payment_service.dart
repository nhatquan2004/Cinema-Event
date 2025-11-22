// lib/services/payment_service.dart
// ✅ OPTIMIZED - Removed unnecessary methods, kept only what's needed

import 'package:flutter/material.dart';

import 'api_client.dart';

class PaymentService {
  final ApiClient apiClient;

  PaymentService({required this.apiClient});

  /// ✅ PROCESS PAYMENT
  /// POST /api/payments
  /// Expects: {"booking_id": "uuid", "booking_type": "movie|event"}
  Future<Map<String, dynamic>> processPayment({
    String? bookingId,
    String? eventBookingId,
    required String paymentMethod,
  }) async {
    try {
      debugPrint('\n╔═══════════════════════════════════════════════╗');
      debugPrint('║ 💳 THANH TOÁN - BACKEND API ║');
      debugPrint('╚═══════════════════════════════════════════════╝');

      // ✅ Determine booking type and ID
      final bool isEvent = eventBookingId != null;
      final finalBookingId = bookingId ?? eventBookingId;
      final bookingType = isEvent ? 'event' : 'movie';

      if (finalBookingId == null || finalBookingId.isEmpty) {
        debugPrint('❌ No booking ID provided');
        return {
          'success': false,
          'error': 'Booking ID không được để trống',
        };
      }

      debugPrint('\n[1️⃣] VALIDATE:');
      debugPrint('   Booking ID: $finalBookingId');
      debugPrint('   Booking Type: $bookingType');
      debugPrint('   Payment Method: $paymentMethod');

      // ✅ Build payload - EXACTLY what backend expects
      final Map<String, dynamic> payload = {
        'booking_id': finalBookingId,
        'booking_type': bookingType,
      };

      debugPrint('\n[2️⃣] SEND REQUEST:');
      debugPrint('   POST /api/payments');
      debugPrint('   Payload: $payload');

      final response = await apiClient.post('/api/payments', data: payload);

      debugPrint('\n   Response: ${response.statusCode}');

      // ✅ Handle success (201 Created)
      if (response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>?;
        final paymentId = data?['id']?.toString() ?? 'unknown';
        final status = data?['status']?.toString() ?? 'pending';

        debugPrint('   ✅ SUCCESS!');
        debugPrint('   Payment ID: $paymentId');
        debugPrint('   Status: $status');

        return {
          'success': true,
          'data': {
            'paymentId': paymentId,
            'status': status,
            'amount': data?['amount'],
            'currency': data?['currency'],
            'transactionCode': data?['transaction_code'],
            'createdAt': data?['created_at'],
          },
        };
      }

      // Handle 400 - Bad Request
      if (response.statusCode == 400) {
        final detail = response.data?['detail'] ?? 'Bad request';
        debugPrint('   ❌ 400 BAD REQUEST: $detail');
        return {
          'success': false,
          'error': 'Yêu cầu không hợp lệ: $detail',
        };
      }

      // Handle 422 - Validation Error
      if (response.statusCode == 422) {
        final detail = response.data?['detail'] ?? 'Validation error';
        debugPrint('   ❌ 422 VALIDATION ERROR: $detail');
        return {
          'success': false,
          'error': 'Dữ liệu không hợp lệ: $detail',
        };
      }

      // Handle 404 - Not Found
      if (response.statusCode == 404) {
        debugPrint('   ❌ 404 BOOKING NOT FOUND');
        return {
          'success': false,
          'error': 'Booking không tồn tại',
        };
      }

      // Handle other errors
      debugPrint('   ❌ ERROR ${response.statusCode}');
      return {
        'success': false,
        'error': 'Lỗi server: ${response.statusCode}',
      };
    } catch (e, stackTrace) {
      debugPrint('\n❌ EXCEPTION: ${e.runtimeType}');
      debugPrint('   Message: $e');
      debugPrint('   Stack: $stackTrace');
      return {
        'success': false,
        'error': 'Lỗi thanh toán: $e',
      };
    }
  }

  /// Get payment status
  Future<Map<String, dynamic>> getPaymentStatus(String paymentId) async {
    try {
      final response = await apiClient.get('/api/payments/$paymentId');
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data,
        };
      }
      return {
        'success': false,
        'error': 'Payment not found',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Exception: $e',
      };
    }
  }

  /// Get user balance
  Future<Map<String, dynamic>> getUserBalance() async {
    try {
      final response = await apiClient.get('/api/users/me/balance');
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>?;
        return {
          'success': true,
          'data': {
            'balance': data?['balance'] ?? 0,
            'currency': data?['currency'],
          },
        };
      }
      return {
        'success': false,
        'error': 'Failed to fetch balance',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Exception: $e',
      };
    }
  }
}
