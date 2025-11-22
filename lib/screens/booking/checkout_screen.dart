// lib/screens/booking/checkout_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_client.dart';
import '../../services/movie_booking_service.dart';
import '../../services/payment_service.dart';
import '../../utils/colors.dart';

class CheckoutScreen extends StatefulWidget {
  final Map<String, dynamic> bookingInfo;

  const CheckoutScreen({
    Key? key,
    required this.bookingInfo,
  }) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late MovieBookingService _bookingService;
  late PaymentService _paymentService;
  Map<String, dynamic>? _currentUser;
  bool _isLoadingUser = true;
  String? selectedPaymentMethod;
  String? promoCode;
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'momo',
      'name': 'MoMo',
      'icon': Icons.account_balance_wallet,
      'color': const Color(0xFFD82D8B)
    },
    {
      'id': 'zalopay',
      'name': 'ZaloPay',
      'icon': Icons.payment,
      'color': const Color(0xFF0068FF)
    },
    {
      'id': 'vnpay',
      'name': 'VNPay',
      'icon': Icons.credit_card,
      'color': const Color(0xFFFF6900)
    },
    {
      'id': 'banking',
      'name': 'Chuyển khoản',
      'icon': Icons.account_balance,
      'color': const Color(0xFF00AB56)
    },
  ];

  @override
  void initState() {
    super.initState();
    _bookingService = MovieBookingService(apiClient: ApiClient());
    _paymentService = PaymentService(apiClient: ApiClient());
    _loadUserData();
    _debugBookingInfo();
  }

  void _debugBookingInfo() {
    debugPrint('\n╔═══════════════════════════════════════╗');
    debugPrint('║ 📋 DEBUG BOOKING INFO ║');
    debugPrint('╚═══════════════════════════════════════\n');
    debugPrint('📦 Full bookingInfo:');
    widget.bookingInfo.forEach((key, value) {
      debugPrint(' $key: $value (${value.runtimeType})');
    });

    debugPrint('\n🎬 Showtime ID Analysis:');
    final showtimeId = widget.bookingInfo['showtimeId'];
    debugPrint(' Raw: $showtimeId');
    debugPrint(' Type: ${showtimeId.runtimeType}');
    debugPrint(' Empty: ${(showtimeId as String?)?.isEmpty ?? true}');
    debugPrint(
        ' Valid UUID: ${MovieBookingService.isValidUUID(showtimeId?.toString() ?? "")}');

    debugPrint('\n💺 Selected Seats:');
    final seats = widget.bookingInfo['selectedSeats'];
    debugPrint(' Type: ${seats.runtimeType}');
    debugPrint(' Value: $seats');
  }

  String get showtimeId {
    try {
      final id = widget.bookingInfo['showtimeId'];
      if (id == null) {
        debugPrint('❌ showtimeId is NULL');
        return '';
      }

      final idStr = id.toString().trim();
      if (idStr.isEmpty) {
        debugPrint('❌ showtimeId is EMPTY STRING');
        return '';
      }

      if (!MovieBookingService.isValidUUID(idStr)) {
        debugPrint('❌ showtimeId is NOT VALID UUID: $idStr');
        return '';
      }

      debugPrint('✅ showtimeId is VALID UUID: $idStr');
      return idStr;
    } catch (e) {
      debugPrint('❌ Error extracting showtimeId: $e');
      return '';
    }
  }

  List<String> get selectedSeats {
    try {
      final seats = widget.bookingInfo['selectedSeats'];
      if (seats == null) {
        debugPrint('⚠️ selectedSeats is NULL');
        return [];
      }

      if (seats is List) {
        final validSeats = seats
            .where((s) => s.isNotEmpty && MovieBookingService.isValidUUID(s))
            .toList();
        debugPrint('✅ Valid seats: ${validSeats.length}');
        return validSeats.cast<String>();
      }

      debugPrint('⚠️ selectedSeats is not List: ${seats.runtimeType}');
      return [];
    } catch (e) {
      debugPrint('❌ Error extracting seats: $e');
      return [];
    }
  }

  // ✅ FIX 1: Getter để lấy TÊN GHẾ thay vì UUID
  String get seatDisplayNames {
    try {
      // Ưu tiên 1: Lấy từ key 'seatNames' nếu có
      final seatNames = widget.bookingInfo['seatNames'];
      if (seatNames != null && seatNames is List && seatNames.isNotEmpty) {
        return seatNames.join(', ');
      }

      // Ưu tiên 2: Lấy từ 'seatObjects' và extract seatLabel
      final seatObjects = widget.bookingInfo['seatObjects'];
      if (seatObjects != null &&
          seatObjects is List &&
          seatObjects.isNotEmpty) {
        final labels = [];
        for (var seat in seatObjects) {
          if (seat is Map) {
            // Thử các key có thể có
            final label = seat['seatLabel'] ??
                seat['label'] ??
                '${seat['row']}${seat['number']}' ??
                'N/A';
            labels.add(label.toString());
          }
        }
        if (labels.isNotEmpty) return labels.join(', ');
      }

      // Fallback: Hiển thị số lượng ghế thay vì UUID
      final count = selectedSeats.length;
      return count > 0 ? '$count ghế đã chọn' : 'Chưa chọn ghế';
    } catch (e) {
      debugPrint('❌ Error getting seat display names: $e');
      return 'N/A';
    }
  }

  int get totalPrice {
    final price = widget.bookingInfo['totalPrice'];
    if (price is int) return price;
    if (price is double) return price.toInt();
    if (price is String) return int.tryParse(price) ?? 0;
    return 0;
  }

  double get subtotal => totalPrice.toDouble();
  double get discount => (promoCode?.isNotEmpty ?? false) ? 20000.0 : 0.0;
  double get total => subtotal - discount;

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }

  /// ✅ FIX 2: Load user từ API + SharedPreferences (KHÔNG MOCK DATA)
  Future<void> _loadUserData() async {
    try {
      debugPrint('🔄 Loading user data...');

      // Ưu tiên 1: Thử gọi API /api/users/me trước
      final apiClient = ApiClient();
      try {
        final response = await apiClient.get('/api/users/me');
        if (response.statusCode == 200) {
          final userData = response.data as Map;
          debugPrint('✅ Loaded user from API: ${userData['name']}');

          if (mounted) {
            setState(() {
              _currentUser = {
                'name': userData['name'] ?? 'Người dùng',
                'email': userData['email'] ?? 'user@email.com',
                'phone': userData['phone'] ?? 'Chưa cập nhật',
              };
              _isLoadingUser = false;
            });
          }
          return; // Success, thoát hàm
        }
      } catch (apiError) {
        debugPrint('⚠️ API call failed: $apiError');
        // Tiếp tục xuống dưới để fallback
      }

      // Fallback: Load từ SharedPreferences (đã lưu từ auth_service khi register/login)
      debugPrint('⚠️ Fallback to SharedPreferences');
      final prefs = await SharedPreferences.getInstance();
      final userName = prefs.getString('userName');
      final userEmail = prefs.getString('userEmail');
      final userPhone = prefs.getString('userPhone');

      debugPrint('📱 Loaded from SharedPreferences:');
      debugPrint('  - userName: $userName');
      debugPrint('  - userEmail: $userEmail');
      debugPrint('  - userPhone: $userPhone');

      if (mounted) {
        setState(() {
          _currentUser = {
            'name': userName ?? 'Người dùng',
            'email': userEmail ?? 'user@email.com',
            'phone': userPhone ?? 'Chưa cập nhật',
          };
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error loading user data: $e');
      if (mounted) setState(() => _isLoadingUser = false);
    }
  }

  Future<void> _handlePayment() async {
    debugPrint('\n╔═══════════════════════════════════════╗');
    debugPrint('║ 💳 PROCESSING PAYMENT ║');
    debugPrint('╚═══════════════════════════════════════\n');

    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'auth_token');

    if (token == null || token.isEmpty) {
      debugPrint('❌ No auth token - Session expired');
      _showSessionExpiredDialog();
      return;
    }

    if (selectedPaymentMethod == null) {
      _showSnackBar('Vui lòng chọn phương thức thanh toán', isError: true);
      return;
    }

    debugPrint('✅ Payment method: $selectedPaymentMethod');

    final currentShowtimeId = showtimeId;
    if (currentShowtimeId.isEmpty) {
      _showSnackBar('❌ Showtime ID không hợp lệ - lỗi hệ thống', isError: true);
      debugPrint('❌ SHOWTIME ID VALIDATION FAILED');
      return;
    }

    debugPrint('✅ Showtime ID: $currentShowtimeId');

    final currentSeats = selectedSeats;
    if (currentSeats.isEmpty) {
      _showSnackBar('Vui lòng chọn ghế', isError: true);
      return;
    }

    debugPrint('✅ Selected seats: ${currentSeats.length}');

    if (_currentUser == null) {
      _showSnackBar('Vui lòng cập nhật thông tin khách hàng', isError: true);
      return;
    }

    debugPrint('✅ Customer info loaded');

    setState(() => _isProcessing = true);

    try {
      debugPrint('\n📤 STEP 1: Creating booking...');
      debugPrint(' showtimeId: $currentShowtimeId');
      debugPrint(' seatIds: $currentSeats');
      debugPrint(' customer: ${_currentUser!['name']}');

      final ticketCounts =
          widget.bookingInfo['ticketCounts'] as Map<String, int>?;
      final ticketCountsMap =
          ticketCounts?.map((k, v) => MapEntry(k as String, v as int));

      final bookingResult = await _bookingService.createMovieBooking(
        showtimeId: currentShowtimeId,
        seatIds: currentSeats,
        customerInfo: _currentUser!,
        ticketCounts: ticketCountsMap,
        promoCode: promoCode,
      );

      if (!mounted) return;

      if (!bookingResult['success']) {
        final errorMessage = bookingResult['error'] ?? 'Tạo booking thất bại';
        debugPrint('❌ BOOKING FAILED: $errorMessage');
        _showSnackBar(errorMessage, isError: true);
        setState(() => _isProcessing = false);
        return;
      }

      final bookingData = bookingResult['data'] as Map?;
      final bookingId = bookingData?['id'] as String? ?? 'Unknown';

      debugPrint('✅ BOOKING SUCCESS: $bookingId');
      debugPrint('\n📤 STEP 2: Processing payment...');
      debugPrint(' bookingId: $bookingId');
      debugPrint(' method: balance (always use balance, ignore UI selection)');

      final paymentResult = await _paymentService.processPayment(
        bookingId: bookingId,
        paymentMethod: 'balance',
      );

      if (!mounted) return;

      setState(() => _isProcessing = false);

      if (paymentResult['success']) {
        debugPrint('✅ PAYMENT SUCCESS');
        _showSuccessDialog(bookingId);
      } else {
        final errorMessage = paymentResult['error'] ?? 'Thanh toán thất bại';
        debugPrint('❌ PAYMENT FAILED: $errorMessage');
        _showSnackBar(errorMessage, isError: true);
      }
    } catch (e, stackTrace) {
      debugPrint('❌ EXCEPTION: $e');
      debugPrint('Stack: $stackTrace');
      if (mounted) {
        setState(() => _isProcessing = false);
        _showSnackBar('Lỗi: ${e.toString()}', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle,
                color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFFF6B6B) : Colors.green,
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
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/auth', (route) => false);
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
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.check_circle, color: Colors.green, size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              'Thanh toán thành công!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Mã đặt vé: $bookingId',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Vé của bạn đã được đặt thành công. Vui lòng kiểm tra email để nhận thông tin vé.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text(
              'OK',
              style: TextStyle(
                color: AppColors.primaryYellow,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.headerBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Thanh toán',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildPaymentSteps(),
            const SizedBox(height: 16),
            _buildCustomerInfo(),
            const SizedBox(height: 16),
            _buildPaymentMethods(),
            const SizedBox(height: 16),
            _buildDiscountSection(),
            const SizedBox(height: 16),
            _buildTicketInfo(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildPaymentSteps() => Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStepItem('1', 'THÔNG TIN\nKHÁCH HÀNG', true),
            _buildStepDivider(),
            _buildStepItem('2', 'THANH TOÁN', true),
            _buildStepDivider(),
            _buildStepItem('3', 'THÔNG TIN\nVÉ PHIM', false),
          ],
        ),
      );

  Widget _buildStepItem(String number, String label, bool isActive) => Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primaryYellow : Colors.grey[700],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: isActive ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey[600],
              fontSize: 11,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      );

  Widget _buildStepDivider() => Container(
        width: 30,
        height: 2,
        color: Colors.grey[700],
        margin: const EdgeInsets.only(bottom: 30),
      );

  /// ✅ Customer Info - Hiển thị phone số khách hàng
  Widget _buildCustomerInfo() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thông tin khách hàng',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (_isLoadingUser)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(
                    color: AppColors.primaryYellow,
                  ),
                ),
              )
            else if (_currentUser != null)
              Column(
                children: [
                  _buildInfoRow(Icons.person, 'Tên khách hàng',
                      _currentUser!['name'] ?? 'N/A'),
                  _buildInfoRow(Icons.phone, 'Số điện thoại',
                      _currentUser!['phone'] ?? 'Chưa cập nhật'),
                  _buildInfoRow(
                      Icons.email, 'Email', _currentUser!['email'] ?? 'N/A'),
                ],
              )
            else
              Center(
                child: Column(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.orange, size: 40),
                    const SizedBox(height: 8),
                    const Text('Không thể tải thông tin người dùng',
                        style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _loadUserData,
                      child: const Text('Thử lại',
                          style: TextStyle(color: AppColors.primaryYellow)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _buildInfoRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryYellow, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  Text(value,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildPaymentMethods() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Phương thức thanh toán',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ..._paymentMethods.map((method) {
              final isSelected = selectedPaymentMethod == method['id'];
              return Column(
                children: [
                  InkWell(
                    onTap: () => setState(
                        () => selectedPaymentMethod = method['id'] as String),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryYellow.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryYellow
                              : Colors.transparent,
                          width: isSelected ? 2 : 0,
                        ),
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
                            child: Icon(method['icon'] as IconData,
                                color: method['color'] as Color, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              method['name'] as String,
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.primaryYellow
                                    : Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: isSelected
                                ? AppColors.primaryYellow
                                : Colors.grey[600],
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              );
            }).toList(),
          ],
        ),
      );

  Widget _buildDiscountSection() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.discount, color: AppColors.primaryYellow, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Mã giảm giá',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      onChanged: (value) =>
                          setState(() => promoCode = value.trim()),
                      decoration: InputDecoration(
                        hintText: 'Nhập mã giảm giá',
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (promoCode?.isNotEmpty ?? false) {
                      _showSnackBar('Mã giảm giá "$promoCode" đã được áp dụng');
                    } else {
                      _showSnackBar('Vui lòng nhập mã giảm giá', isError: true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryYellow,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text(
                    'Áp dụng',
                    style: TextStyle(
                        color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildTicketInfo() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryPurple.withOpacity(0.3),
              AppColors.cardBackground
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primaryPurple.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[800],
                  ),
                  child:
                      const Icon(Icons.movie, color: Colors.white54, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.bookingInfo['name'] as String? ?? 'Tên phim',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.bookingInfo['label'] as String? ?? 'T13',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.grey),
            const SizedBox(height: 12),
            _buildTicketDetailRow('Rạp',
                widget.bookingInfo['preSelectedCinema'] as String? ?? 'N/A'),
            _buildTicketDetailRow(
              'Thời gian',
              '${widget.bookingInfo['preSelectedDate']} - ${widget.bookingInfo['preSelectedShowtime']}',
            ),
            _buildTicketDetailRow('Phòng chiếu',
                widget.bookingInfo['screeningRoom'] as String? ?? '01'),
            _buildTicketDetailRow('Ghế', seatDisplayNames),
            _buildTicketDetailRow(
              'Loại vé',
              selectedSeats.isNotEmpty ? '${selectedSeats.length} vé' : '0 vé',
            ),
            const SizedBox(height: 12),
            const Divider(color: Colors.grey),
            const SizedBox(height: 12),
            _buildPriceRow('Tạm tính', '${_formatCurrency(subtotal)} VND'),
            if (discount > 0)
              _buildPriceRow('Giảm giá', '-${_formatCurrency(discount)} VND',
                  color: Colors.green),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tổng cộng',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_formatCurrency(total)} VND',
                  style: const TextStyle(
                    color: AppColors.primaryYellow,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildTicketDetailRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(color: Colors.grey[400], fontSize: 13)),
            Flexible(
              child: Text(value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.right),
            ),
          ],
        ),
      );

  Widget _buildPriceRow(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    TextStyle(color: color ?? Colors.grey[400], fontSize: 14)),
            Text(value,
                style: TextStyle(
                  color: color ?? Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                )),
          ],
        ),
      );

  Widget _buildBottomBar() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.headerBackground,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tổng tiền',
                        style:
                            TextStyle(color: Colors.grey[400], fontSize: 12)),
                    Text('${_formatCurrency(total)} VND',
                        style: const TextStyle(
                          color: AppColors.primaryYellow,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        )),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _handlePayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryYellow,
                    disabledBackgroundColor: Colors.grey[700],
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
                            color: Colors.black,
                          ),
                        )
                      : const Text(
                          'THANH TOÁN',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
}
