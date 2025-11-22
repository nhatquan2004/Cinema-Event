import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinemaapp/utils/colors.dart';
import '../../models/ticket.dart';
import '../../models/ticket_statistics.dart';
import '../../services/ticket_service.dart';
import '../../services/api_client.dart';
import '../../widgets/tickets/ticket_card.dart';
import '../../widgets/tickets/ticket_card_compact.dart';
import 'ticket_detail_screen.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late TicketService _ticketService;
  
  int _currentTabIndex = 0;
  int _selectedFilterIndex = 0; // 0: Tuần này, 1: Tháng, 2: Năm
  bool _monthDropdownActivated = false; // Đã chuyển sang dropdown style chưa
  bool _monthDropdownOpen = false; // Menu có đang mở không
  bool _yearDropdownActivated = false; // Đã chuyển sang dropdown style chưa
  bool _yearDropdownOpen = false; // Menu có đang mở không
  
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  // Data states
  List<Ticket> _currentTickets = [];
  List<Ticket> _pastTickets = [];
  TicketStatistics? _statistics;
  bool _isLoadingTickets = false;
  bool _isLoadingStats = false;

  @override
  void initState() {
    super.initState();
    _ticketService = TicketService(apiClient: ApiClient());
    _tabController = TabController(length: 2, vsync: this);
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-1.0, 0.0),
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
    
    // Load initial data
    _loadCurrentTickets();
    _loadStatistics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // Load current tickets
  Future<void> _loadCurrentTickets() async {
    setState(() => _isLoadingTickets = true);
    
    try {
      final tickets = await _ticketService.getCurrentTickets();
      if (mounted) {
        setState(() {
          // Filter out expired tickets (those that have passed showtime)
          _currentTickets = tickets.where((ticket) => !ticket.isExpired).toList();
          _isLoadingTickets = false;
        });
      }
    } catch (e) {
      if (mounted) {
        // Check for 401/403 errors (session expired)
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('401') || errorStr.contains('403') || 
            errorStr.contains('unauthorized') || errorStr.contains('forbidden')) {
          _showSessionExpiredDialog();
        }
        
        setState(() {
          _currentTickets = []; // Set empty list instead of showing error
          _isLoadingTickets = false;
        });
        print('❌ Error loading current tickets: $e');
      }
    }
  }

  // Load statistics based on current filter
  Future<void> _loadStatistics() async {
    setState(() => _isLoadingStats = true);
    
    try {
      TicketStatistics stats;
      List<Ticket> pastTickets;
      
      if (_selectedFilterIndex == 0) {
        stats = await _ticketService.getTicketStatistics(period: 'week');
        pastTickets = await _ticketService.getPastTickets(period: 'week');
      } else if (_selectedFilterIndex == 1) {
        stats = await _ticketService.getTicketStatistics(
          month: _selectedMonth,
          year: _selectedYear,
        );
        pastTickets = await _ticketService.getPastTickets(
          month: _selectedMonth,
          year: _selectedYear,
        );
      } else {
        stats = await _ticketService.getTicketStatistics(year: _selectedYear);
        pastTickets = await _ticketService.getPastTickets(year: _selectedYear);
      }
      
      if (mounted) {
        setState(() {
          _statistics = stats;
          _pastTickets = pastTickets;
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      if (mounted) {
        // Check for 401/403 errors (session expired)
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('401') || errorStr.contains('403') || 
            errorStr.contains('unauthorized') || errorStr.contains('forbidden')) {
          _showSessionExpiredDialog();
        }
        
        setState(() {
          _statistics = null; // Set null instead of showing error
          _pastTickets = []; // Set empty list
          _isLoadingStats = false;
        });
        print('❌ Error loading statistics: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1d29),
              Color(0xFF151824),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primaryYellow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.confirmation_number_rounded,
                        color: Colors.black,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Vé của tôi',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Tab Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2D3A),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(child: _buildTabButton('Vé hiện tại', 0)),
                    Expanded(child: _buildTabButton('Thống kê', 1)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Content
              Expanded(
                child: Stack(
                  children: [
                    SlideTransition(
                      position: _slideAnimation,
                      child: _buildCurrentTicketsTab(),
                    ),
                    SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: _slideController,
                        curve: Curves.easeInOut,
                      )),
                      child: _buildStatisticsTab(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTicketsTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: _isLoadingTickets
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryYellow),
            )
          : RefreshIndicator(
              color: AppColors.primaryYellow,
              onRefresh: _loadCurrentTickets,
              child: _currentTickets.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: _buildEmptyState('Chưa có vé nào', 'Vé đã đặt sẽ hiển thị tại đây'),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _currentTickets.length,
                      itemBuilder: (context, index) {
                        final ticket = _currentTickets[index];
                        return TicketCardCompact(
                          ticket: ticket,
                          onTap: () => _navigateToDetail(ticket),
                          onCancel: ticket.canCancel
                              ? () => _handleCancelTicket(ticket)
                              : null,
                        );
                      },
                    ),
            ),
    );
  }

  Widget _buildStatisticsTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        children: [
          Column(
            children: [
              // Filter buttons
              Row(
                children: [
                  _buildFilterButton('Tuần này', 0),
                  const SizedBox(width: 8),
                  _buildMonthDropdown(),
                  const SizedBox(width: 8),
                  _buildYearDropdown(),
                ],
              ),
              
              const SizedBox(height: 20),

          // Statistics card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2A2D3A), Color(0xFF1F2229)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primaryYellow.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.analytics_rounded, color: AppColors.primaryYellow, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      _isLoadingStats ? 'Đang tải...' : 'Thống kê ${_statistics?.periodDisplay ?? ""}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatItem('Tổng số vé', '${_statistics?.totalTickets ?? 0}'),
                    _buildStatItem('Tổng chi tiêu', _statistics?.formattedTotalSpent ?? '0 VNĐ'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Past tickets list
          Expanded(
            child: _isLoadingStats
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryYellow))
                : _pastTickets.isEmpty
                    ? _buildEmptyState('Chưa có dữ liệu', 'Lịch sử vé sẽ hiển thị tại đây')
                    : RefreshIndicator(
                        color: AppColors.primaryYellow,
                        onRefresh: _loadStatistics,
                        child: ListView.builder(
                          itemCount: _pastTickets.length,
                          itemBuilder: (context, index) {
                            return TicketCard(ticket: _pastTickets[index], onCancel: null);
                          },
                        ),
                      ),
          ),
        ],
      ),
      
      // Overlay dropdowns
      if (_monthDropdownOpen)
        Positioned(
          top: 50,
          left: 80,
          right: 80,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF2A2D3A),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2D3A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: List.generate(12, (index) {
                    final month = index + 1;
                    final isSelected = month == _selectedMonth;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedMonth = month;
                          _selectedFilterIndex = 1;
                          _monthDropdownOpen = false;
                        });
                        _loadStatistics();
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryYellow.withValues(alpha: 0.1) : null,
                        ),
                        child: Text(
                          'Tháng $month',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected ? AppColors.primaryYellow : Colors.white70,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      
      if (_yearDropdownOpen)
        Positioned(
          top: 50,
          right: 0,
          left: 160,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF2A2D3A),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2D3A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: List.generate(5, (index) {
                    final year = DateTime.now().year - index;
                    final isSelected = year == _selectedYear;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedYear = year;
                          _selectedFilterIndex = 2;
                          _yearDropdownOpen = false;
                        });
                        _loadStatistics();
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryYellow.withValues(alpha: 0.1) : null,
                        ),
                        child: Text(
                          'Năm $year',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected ? AppColors.primaryYellow : Colors.white70,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    );
  }

  Widget _buildTabButton(String text, int index) {
    final isSelected = _currentTabIndex == index;
    return GestureDetector(
      onTap: () {
        if (_currentTabIndex != index) {
          setState(() => _currentTabIndex = index);
          index == 1 ? _slideController.forward() : _slideController.reverse();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.black : Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryYellow)),
      ],
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primaryYellow.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryYellow.withValues(alpha: 0.3), width: 2),
            ),
            child: Icon(Icons.confirmation_number_outlined, size: 50, color: AppColors.primaryYellow),
          ),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
        ],
      ),
    );
  }

  Future<void> _navigateToDetail(Ticket ticket) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TicketDetailScreen(ticket: ticket)),
    );
    if (result == true) {
      _loadCurrentTickets();
      _loadStatistics();
    }
  }

  Future<void> _handleCancelTicket(Ticket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2D3A),
        title: const Text('Hủy vé', style: TextStyle(color: Colors.white)),
        content: Text(
          'Bạn có chắc chắn muốn hủy vé "${ticket.title}"?\n\nSố tiền sẽ được hoàn lại vào tài khoản của bạn.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hủy vé', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.primaryYellow)),
        );

        await _ticketService.cancelTicket(ticket.id, ticket.type);

        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã hủy vé thành công'), backgroundColor: Colors.green),
        );
        _loadCurrentTickets();
        _loadStatistics();
      } catch (e) {
        if (!mounted) return;
        Navigator.pop(context);
        _showError('Lỗi khi hủy vé: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Widget _buildFilterButton(String text, int index) {
    final isSelected = _selectedFilterIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilterIndex = index;
            // Reset dropdown states
            _monthDropdownActivated = false;
            _monthDropdownOpen = false;
            _yearDropdownActivated = false;
            _yearDropdownOpen = false;
          });
          _loadStatistics();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected 
                ? AppColors.primaryYellow 
                : const Color(0xFF2A2D3A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected 
                  ? AppColors.primaryYellow 
                  : Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.black : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthDropdown() {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            if (!_monthDropdownActivated) {
              // Lần đầu click: Chuyển sang "Tháng này" (không mở dropdown)
              _monthDropdownActivated = true;
              _selectedFilterIndex = 1;
              _selectedMonth = DateTime.now().month;
              // Reset year dropdown
              _yearDropdownActivated = false;
              _yearDropdownOpen = false;
              // Load statistics
              _loadStatistics();
            } else if (!_monthDropdownOpen) {
              // Lần thứ 2 click: Mở dropdown menu
              _monthDropdownOpen = true;
              _yearDropdownOpen = false;
            } else {
              // Lần thứ 3 click: Đóng dropdown
              _monthDropdownOpen = false;
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: (_selectedFilterIndex == 1) 
                ? AppColors.primaryYellow 
                : const Color(0xFF2A2D3A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: (_selectedFilterIndex == 1) 
                  ? AppColors.primaryYellow 
                  : Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  !_monthDropdownActivated 
                      ? 'Tháng'
                      : (_selectedMonth == DateTime.now().month 
                          ? 'Tháng này' 
                          : 'Tháng $_selectedMonth'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: (_selectedFilterIndex == 1) ? Colors.black : Colors.white70,
                  ),
                ),
              ),
              if (_monthDropdownActivated) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: (_selectedFilterIndex == 1) ? Colors.black : Colors.white70,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYearDropdown() {
    final currentYear = DateTime.now().year;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            if (!_yearDropdownActivated) {
              // Lần đầu click: Chuyển sang "Năm nay" (không mở dropdown)
              _yearDropdownActivated = true;
              _selectedFilterIndex = 2;
              _selectedYear = currentYear;
              // Reset month dropdown
              _monthDropdownActivated = false;
              _monthDropdownOpen = false;
              // Load statistics
              _loadStatistics();
            } else if (!_yearDropdownOpen) {
              // Lần thứ 2 click: Mở dropdown menu
              _yearDropdownOpen = true;
              _monthDropdownOpen = false;
            } else {
              // Lần thứ 3 click: Đóng dropdown
              _yearDropdownOpen = false;
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: (_selectedFilterIndex == 2) 
                ? AppColors.primaryYellow 
                : const Color(0xFF2A2D3A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: (_selectedFilterIndex == 2) 
                  ? AppColors.primaryYellow 
                  : Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  _yearDropdownActivated 
                      ? (_selectedYear == currentYear ? 'Năm nay' : '$_selectedYear')
                      : 'Năm',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: (_selectedFilterIndex == 2) ? Colors.black : Colors.white70,
                  ),
                ),
              ),
              if (_yearDropdownActivated) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: (_selectedFilterIndex == 2) ? Colors.black : Colors.white70,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showSessionExpiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2D3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.access_time, color: Colors.orange, size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              'Phiên đăng nhập hết hạn',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          'Vui lòng đăng nhập lại để tiếp tục',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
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
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryYellow,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Đăng nhập lại',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
