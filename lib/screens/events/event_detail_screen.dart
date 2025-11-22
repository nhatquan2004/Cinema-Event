import 'package:flutter/material.dart';

import '../../models/event_data.dart';
import '../../services/api_client.dart';
import '../../services/event_service.dart';
import '../../utils/colors.dart';
import 'event_checkout_screen.dart';

class EventDetailScreen extends StatefulWidget {
  static const routeName = '/event-detail';
  final Map<String, dynamic> eventData;

  const EventDetailScreen({
    super.key,
    required this.eventData,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late EventService _eventService;
  final Map<String, int> _ticketCounts = {};

  Map<String, dynamic>? _detailData;
  bool _isLoadingDetail = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _eventService = EventService(apiClient: ApiClient());

    // ✅ Always load event detail from API
    _loadEventDetail();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadEventDetail() async {
    final eventId = widget.eventData['id'] as String? ?? '';

    debugPrint('\n🔍 EVENT DETAIL DEBUG:');
    debugPrint('📌 Event ID from widget: $eventId');
    debugPrint('📦 Full eventData: ${widget.eventData}');

    if (eventId.isEmpty) {
      setState(() {
        _errorMessage = 'Event ID không hợp lệ';
        _isLoadingDetail = false;
      });
      return;
    }

    setState(() {
      _isLoadingDetail = true;
      _errorMessage = null;
    });

    try {
      debugPrint('🔄 Calling API: /api/events/$eventId');
      final result = await _eventService.getEventDetail(eventId);

      debugPrint('📥 API Response: $result');

      if (!mounted) return;

      if (result['success']) {
        final data = result['data'] as Map<String, dynamic>;
        debugPrint('✅ API Success - Data: $data');

        // ✅ Parse ticket types properly - FIX HERE
        List<Map<String, dynamic>> ticketTypes = [];
        final rawTicketTypes = data['ticketTypes'];

        debugPrint('🎫 Raw ticket types: $rawTicketTypes');
        debugPrint('🎫 Raw ticket types type: ${rawTicketTypes.runtimeType}');

        if (rawTicketTypes != null && rawTicketTypes is List) {
          for (var ticket in rawTicketTypes) {
            debugPrint('🎫 Processing ticket: $ticket');

            if (ticket is Map) {
              final parsedTicket = {
                'id': (ticket['id'] ?? '').toString(),
                'name': (ticket['name'] ?? ticket['ticket_name'] ?? 'Vé')
                    .toString(),
                'price': _parseInt(ticket['price']),
                'quantity': _parseInt(ticket['quantity'] ??
                    ticket['available_quantity'] ??
                    ticket['available'] ??
                    ticket['availableQuantity'] ??
                    0),
              };

              debugPrint('✅ Parsed ticket: $parsedTicket');

              if (parsedTicket['id'].toString().isNotEmpty) {
                ticketTypes.add(parsedTicket);
              }
            }
          }
        }

        debugPrint('✅ Total parsed tickets: ${ticketTypes.length}');

        // ✅ If no tickets, show error
        if (ticketTypes.isEmpty) {
          setState(() {
            _errorMessage = 'Sự kiện chưa mở bán vé. Vui lòng quay lại sau.';
            _isLoadingDetail = false;
          });
          return;
        }

        // ✅ Initialize ticket counts for all ticket types
        for (var ticket in ticketTypes) {
          final ticketId = ticket['id'] as String? ?? '';
          if (ticketId.isNotEmpty) {
            _ticketCounts[ticketId] = 0;
          }
        }

        // ✅ Update detail data with parsed ticket types
        data['ticketTypes'] = ticketTypes;

        setState(() {
          _detailData = data;
          _isLoadingDetail = false;
        });

        debugPrint(
            '✅ Event detail loaded successfully with ${ticketTypes.length} tickets');
      } else {
        final errorMsg = result['error'] ?? 'Không thể tải dữ liệu';
        debugPrint('❌ API Error: $errorMsg');
        setState(() {
          _errorMessage = errorMsg;
          _isLoadingDetail = false;
        });
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Exception loading event detail: $e');
      debugPrint('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _errorMessage = 'Lỗi: $e';
          _isLoadingDetail = false;
        });
      }
    }
  }

  // ✅ Helper to parse int safely
  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // ✅ Get data from _detailData (from BE) or fallback to widget.eventData
  String get _title =>
      (_detailData?['title'] ?? widget.eventData['title'] ?? 'Không rõ tên')
          .toString();
  String get _image =>
      (_detailData?['image'] ?? widget.eventData['image'] ?? '').toString();
  String get _category =>
      (_detailData?['category'] ?? widget.eventData['category'] ?? '')
          .toString();
  String get _venue =>
      (_detailData?['venue'] ?? widget.eventData['venue'] ?? '').toString();
  String get _address =>
      (_detailData?['address'] ?? widget.eventData['address'] ?? '').toString();
  String get _eventDate =>
      (_detailData?['eventDate'] ?? widget.eventData['eventDate'] ?? '')
          .toString();
  String get _eventTime =>
      (_detailData?['eventTime'] ?? widget.eventData['eventTime'] ?? '')
          .toString();
  String get _description => (_detailData?['description'] ??
          widget.eventData['description'] ??
          'Chưa có mô tả')
      .toString();
  String get _artist =>
      (_detailData?['artist'] ?? widget.eventData['artist'] ?? '').toString();
  String get _duration =>
      (_detailData?['duration'] ?? widget.eventData['duration'] ?? '')
          .toString();

  double get _rating {
    final r = _detailData?['rating'] ?? widget.eventData['rating'] ?? 0.0;
    if (r is num) return r.toDouble();
    return 0.0;
  }

  // ✅ Get ticket types from BE
  List<Map<String, dynamic>> get _ticketTypesList =>
      (_detailData?['ticketTypes'] as List?)?.cast<Map<String, dynamic>>() ??
      [];

  List get _notes => (_detailData?['notes'] as List?) ?? [];

  int get _totalTickets {
    return _ticketCounts.values.fold(0, (sum, count) => sum + count);
  }

  int get _totalPrice {
    int total = 0;
    _ticketCounts.forEach((ticketId, count) {
      final ticket = _ticketTypesList.firstWhere(
        (t) => t['id'] == ticketId,
        orElse: () => {'price': 0},
      );
      total += (ticket['price'] as int? ?? 0) * count;
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoadingDetail
          ? _buildLoadingState()
          : _errorMessage != null && _detailData == null
              ? _buildErrorState()
              : _buildContent(),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Đang tải thông tin sự kiện...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Text(
                  'Lỗi tải dữ liệu',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ?? 'Không rõ lỗi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              _loadEventDetail();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Thử lại'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[700],
              foregroundColor: Colors.white,
            ),
            child: const Text('Quay lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(),
        SliverList(
          delegate: SliverChildListDelegate([
            _buildEventHeader(),
            _buildInfoRow(),
            const SizedBox(height: 12),
            _buildTabSection(),
            _buildTicketSection(),
            _buildBookingButton(),
            const SizedBox(height: 20),
          ]),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200.0,
      floating: false,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: Image.network(
                _image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey[800],
                  child: const Icon(
                    Icons.event,
                    size: 80,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.background.withOpacity(0.7),
                    AppColors.background,
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_category.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _category,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Text(
              _title,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (_rating > 0) ...[
                const Icon(Icons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text(
                  _rating.toStringAsFixed(1),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 16),
              ],
              if (_duration.isNotEmpty) ...[
                Icon(Icons.access_time,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _duration,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          if (_artist.isNotEmpty) ...[
            _buildInfoItem(Icons.person_outline, 'Nghệ sĩ', _artist),
            const Divider(height: 24),
          ],
          if (_venue.isNotEmpty) ...[
            _buildInfoItem(
              Icons.location_on_outlined,
              'Địa điểm',
              _address.isNotEmpty ? '$_venue\n$_address' : _venue,
            ),
            const Divider(height: 24),
          ],
          if (_eventDate.isNotEmpty)
            _buildInfoItem(
              Icons.calendar_today_outlined,
              'Thời gian',
              _eventTime.isNotEmpty
                  ? '${EventData.formatDisplayDate(_eventDate)}\n$_eventTime'
                  : EventData.formatDisplayDate(_eventDate),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: const [Tab(text: "Mô tả"), Tab(text: "Lưu ý")],
          ),
          SizedBox(
            height: 150,
            child: TabBarView(
              controller: _tabController,
              children: [_buildDescriptionTab(), _buildNotesTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Text(
          _description,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildNotesTab() {
    if (_notes.isEmpty) {
      return Center(
        child: Text(
          "Không có lưu ý đặc biệt",
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _notes.map((note) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      note.toString(),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTicketSection() {
    if (_ticketTypesList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Không có vé',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "CHỌN LOẠI VÉ",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: _ticketTypesList.asMap().entries.map((entry) {
                final index = entry.key;
                final ticket = entry.value;
                final ticketId = ticket['id'] as String? ?? '';
                final name = ticket['name'] as String? ?? 'Vé';
                final price = ticket['price'] as int? ?? 0;
                final available = ticket['quantity'] as int? ?? 100;
                final count = _ticketCounts[ticketId] ?? 0;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < _ticketTypesList.length - 1 ? 12 : 0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: count > 0
                            ? AppColors.primary
                            : AppColors.border.withOpacity(0.5),
                        width: count > 0 ? 2 : 1,
                      ),
                      boxShadow: count > 0
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                EventData.formatPrice(price),
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Còn lại: $available vé',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.border.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: count > 0
                                    ? () {
                                        setState(() {
                                          _ticketCounts[ticketId] = count - 1;
                                        });
                                      }
                                    : null,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: Icon(
                                    Icons.remove,
                                    size: 18,
                                    color: count > 0
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary
                                            .withOpacity(0.5),
                                  ),
                                ),
                              ),
                              Container(
                                constraints: const BoxConstraints(minWidth: 40),
                                alignment: Alignment.center,
                                child: Text(
                                  count.toString(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: count < available
                                    ? () {
                                        setState(() {
                                          _ticketCounts[ticketId] = count + 1;
                                        });
                                      }
                                    : null,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 18,
                                    color: count < available
                                        ? AppColors.primary
                                        : AppColors.textSecondary
                                            .withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingButton() {
    final hasSelection = _totalTickets > 0;

    return Container(
      margin: const EdgeInsets.all(20),
      child: ElevatedButton(
        onPressed: hasSelection ? _handleBooking : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[700],
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.confirmation_number_outlined, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hasSelection
                    ? "Đặt vé ngay ($_totalTickets vé - ${EventData.formatPrice(_totalPrice)})"
                    : "Chọn vé để tiếp tục",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleBooking() {
    // ✅ Build ticket details with REAL IDs
    List<Map<String, dynamic>> ticketDetails = [];

    _ticketCounts.forEach((ticketId, count) {
      if (count > 0) {
        final ticket = _ticketTypesList.firstWhere(
          (t) => t['id'] == ticketId,
          orElse: () => {},
        );

        if (ticket.isNotEmpty) {
          ticketDetails.add({
            'ticket_type_id': ticketId,
            'name': ticket['name'],
            'count': count,
            'quantity': count,
            'price': ticket['price'],
            'total': (ticket['price'] as int) * count,
          });
        }
      }
    });

    if (ticketDetails.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn vé')),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.confirmation_number_outlined,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Xác nhận đặt vé",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Sự kiện: $_title",
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_venue.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _venue,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_eventDate.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.schedule_outlined,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            _eventTime.isNotEmpty
                                ? '${EventData.formatDisplayDate(_eventDate)} • $_eventTime'
                                : EventData.formatDisplayDate(_eventDate),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              Text(
                "Chi tiết vé:",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...ticketDetails.map((detail) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${detail['count']}x ${detail['name']}',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        EventData.formatPrice(detail['total'] as int),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Tổng tiền:",
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    EventData.formatPrice(_totalPrice),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Hủy",
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate đến màn hình thanh toán
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EventCheckoutScreen(
                    eventData: Map<String, dynamic>.from(widget.eventData),
                    ticketDetails: ticketDetails,
                    totalPrice: _totalPrice,
                    totalTickets: _totalTickets,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
            ),
            child: const Text(
              "Tiếp tục thanh toán",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
