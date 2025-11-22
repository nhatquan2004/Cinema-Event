// lib/screens/events/event_checkout_screen.dart
// ✅ FIXED - Improved error handling and response processing

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_client.dart';
import '../../services/event_booking_service.dart';
import '../../services/payment_service.dart';
import '../../utils/colors.dart';

class EventCheckoutScreen extends StatefulWidget {
  final Map<String, dynamic> eventData;
  final List<Map<String, dynamic>> ticketDetails;
  final int totalPrice;
  final int totalTickets;

  const EventCheckoutScreen({
    super.key,
    required this.eventData,
    required this.ticketDetails,
    required this.totalPrice,
    required this.totalTickets,
  });

  @override
  State<EventCheckoutScreen> createState() => _EventCheckoutScreenState();
}

class _EventCheckoutScreenState extends State<EventCheckoutScreen> {
  late EventBookingService _eventBookingService;
  late PaymentService _paymentService;
  String _selectedPaymentMethod = 'balance';
  bool _isProcessing = false;

  Map<String, dynamic>? _currentUser;

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'balance',
      'name': 'Tài khoản',
      'icon': Icons.account_balance_wallet,
      'color': Colors.blue,
    },
    {
      'id': 'momo',
      'name': 'MoMo',
      'icon': Icons.account_balance_wallet,
      'color': Colors.pink,
    },
    {
      'id': 'zalopay',
      'name': 'ZaloPay',
      'icon': Icons.payment,
      'color': Colors.blue,
    },
    {
      'id': 'vnpay',
      'name': 'VNPay',
      'icon': Icons.credit_card,
      'color': Colors.orange,
    },
  ];

  @override
  void initState() {
    super.initState();
    _eventBookingService = EventBookingService(apiClient: ApiClient());
    _paymentService = PaymentService(apiClient: ApiClient());
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userName = prefs.getString('userName') ?? 'Người dùng';
      final userEmail = prefs.getString('userEmail') ?? 'user@email.com';
      final userPhone = prefs.getString('userPhone') ?? '0123456789';

      if (mounted) {
        setState(() {
          _currentUser = {
            'name': userName,
            'email': userEmail,
            'phone': userPhone,
          };
        });
      }
    } catch (e) {
      debugPrint('❌ Error loading user data: $e');
    }
  }

  /// ✅ Handle payment: Create booking → Process payment
  Future<void> _handlePayment() async {
    // Step 0: Check authentication
    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'auth_token');
    if (token == null || token.isEmpty) {
      debugPrint('❌ No auth token - Session expired');
      _showSessionExpiredDialog();
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Step 1: Get event ID
      final eventId = widget.eventData['id'] as String? ?? '';
      if (eventId.isEmpty) {
        _showSnackBar('Event ID không hợp lệ', isError: true);
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      // Step 2: ✅ Prepare tickets with REAL UUIDs from BE
      final List<Map<String, dynamic>> tickets = [];

      for (var ticket in widget.ticketDetails) {
        final ticketTypeId = ticket['ticket_type_id'] as String?;
        final quantity = ticket['quantity'] as int? ?? ticket['count'] as int?;

        if (ticketTypeId != null &&
            ticketTypeId.isNotEmpty &&
            quantity != null &&
            quantity > 0) {
          tickets.add({
            'ticket_type_id': ticketTypeId,
            'quantity': quantity,
          });

          debugPrint('✅ Ticket: $ticketTypeId x$quantity');
        }
      }

      if (tickets.isEmpty) {
        _showSnackBar('Không có vé được chọn', isError: true);
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      debugPrint('\n📤 Creating event booking...');
      debugPrint('   Event ID: $eventId');
      debugPrint('   Tickets: $tickets');

      // Step 3: Create event booking
      final bookingResult = await _eventBookingService.createEventBooking(
        eventId: eventId,
        tickets: tickets,
        paymentMethod: _selectedPaymentMethod,
        customerInfo: _currentUser,
      );

      if (!mounted) return;

      if (!bookingResult['success']) {
        final errorMessage = bookingResult['error'] ?? 'Tạo booking thất bại';
        debugPrint('❌ Booking failed: $errorMessage');
        _showSnackBar(errorMessage, isError: true);
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      final eventBookingId = bookingResult['data']?['bookingId'] as String?;
      if (eventBookingId == null || eventBookingId.isEmpty) {
        _showSnackBar('Không thể lấy booking ID', isError: true);
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      debugPrint('✅ Event booking created: $eventBookingId');

      // Step 4: Process payment with correct format
      debugPrint('💳 Processing payment...');
      debugPrint('   Event Booking ID: $eventBookingId');
      debugPrint('   Payment Method: balance');

      final paymentResult = await _paymentService.processPayment(
        eventBookingId: eventBookingId, // ✅ Use named parameter
        paymentMethod: 'balance',
      );

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      if (paymentResult['success']) {
        final paymentId = paymentResult['data']?['paymentId'] as String?;
        final message = paymentResult['data']?['message'] as String?;
        debugPrint('✅ Payment successful: $paymentId');
        debugPrint('   Message: $message');
        _showSuccessDialog(eventBookingId);
      } else {
        final errorMessage = paymentResult['error'] ?? 'Thanh toán thất bại';
        debugPrint('❌ Payment failed: $errorMessage');
        _showSnackBar(errorMessage, isError: true);
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Payment error: $e');
      debugPrint('   Stack: $stackTrace');
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        _showSnackBar('Lỗi: ${e.toString()}', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor:
        isError ? const Color(0xFFFF6B6B) : const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: Duration(seconds: isError ? 5 : 3),
      ),
    );
  }

  void _showSessionExpiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child:
              const Icon(Icons.access_time, color: Colors.orange, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              'Phiên đăng nhập hết hạn',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'Vui lòng đăng nhập lại để tiếp tục',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final storage = const FlutterSecureStorage();
                await storage.deleteAll();
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/auth',
                        (route) => false,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Đăng nhập lại'),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String bookingId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 50,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Đặt vé thành công!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Mã đặt vé: $bookingId',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Vé của bạn đã được đặt thành công. Vui lòng kiểm tra email để nhận vé điện tử.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Về trang chủ',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Thanh toán vé sự kiện',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildEventInfo(),
                  _buildTicketInfo(),
                  _buildPaymentMethod(),
                  _buildPriceBreakdown(),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildEventInfo() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 80,
              height: 80,
              color: Colors.grey[800],
              child: widget.eventData['image'] != null &&
                  widget.eventData['image'].toString().isNotEmpty
                  ? Image.network(
                widget.eventData['image'] ?? '',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.event,
                  color: Colors.grey,
                  size: 40,
                ),
              )
                  : const Icon(
                Icons.event,
                color: Colors.grey,
                size: 40,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.eventData['title'] ?? 'Tên sự kiện',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.eventData['eventDate'] ?? 'N/A',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 12,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.eventData['eventTime'] ?? 'N/A',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'THÔNG TIN VÉ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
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
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildInfoRow(
                  'Địa điểm',
                  widget.eventData['venue'] ?? 'N/A',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  'Địa chỉ',
                  widget.eventData['address'] ?? 'N/A',
                ),
                const Divider(height: 24),
                ...widget.ticketDetails.where((t) {
                  final count = t['count'] as int? ?? t['quantity'] as int?;
                  return count != null && count > 0;
                }).map((ticket) {
                  final count = ticket['count'] as int? ??
                      ticket['quantity'] as int? ??
                      0;
                  final total = ticket['total'] as int? ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${count}x ${ticket['name'] ?? 'Vé'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          _formatPrice(total),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethod() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PHƯƠNG THỨC THANH TOÁN',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: _paymentMethods.asMap().entries.map((entry) {
                final index = entry.key;
                final method = entry.value;
                final isSelected = _selectedPaymentMethod == method['id'];
                final isLast = index == _paymentMethods.length - 1;

                return Column(
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _selectedPaymentMethod = method['id'] as String;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: !isLast
                              ? const Border(
                            bottom: BorderSide(
                              color: Colors.grey,
                              width: 0.5,
                            ),
                          )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                (method['color'] as Color).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                method['icon'] as IconData,
                                color: method['color'] as Color,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                method['name'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: Colors.blue,
                                size: 24,
                              )
                            else
                              Icon(
                                Icons.radio_button_unchecked,
                                color: Colors.grey[600],
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown() {
    final serviceFee = (widget.totalPrice * 0.02).round();
    final finalTotal = widget.totalPrice + serviceFee;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildPriceRow(
            'Tổng tiền vé (${widget.totalTickets} vé)',
            _formatPrice(widget.totalPrice),
          ),
          const SizedBox(height: 12),
          _buildPriceRow(
            'Phí dịch vụ',
            _formatPrice(serviceFee),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng thanh toán',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                _formatPrice(finalTotal),
                style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final serviceFee = (widget.totalPrice * 0.02).round();
    final finalTotal = widget.totalPrice + serviceFee;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        border: const Border(
          top: BorderSide(color: Colors.grey),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng thanh toán',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatPrice(finalTotal),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: _isProcessing ? null : _handlePayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[700],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Thanh toán',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(int amount) {
    return amount
        .toString()
        .replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )
        .replaceAll(',', '.') +
        ' VND';
  }
}