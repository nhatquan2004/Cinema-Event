import 'package:flutter/material.dart';

import '../../models/event_data.dart';
import '../../services/api_client.dart';
import '../../services/event_service.dart';
import '../../utils/colors.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  static const routeName = '/events';
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late EventService _eventService;
  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // ✅ API Data
  List<Map<String, dynamic>> _allEvents = [];
  List<Map<String, dynamic>> _displayedEvents = [];
  List<String> _categories = ['Tất cả'];
  bool _isLoadingEvents = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _eventService = EventService(apiClient: ApiClient());
    _loadEvents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// ✅ Load events từ API - Chi tiết từng bước
  Future<void> _loadEvents() async {
    setState(() {
      _isLoadingEvents = true;
      _errorMessage = null;
    });

    try {
      final result = await _eventService.getEvents(
        status: 'upcoming',
        skip: 0,
        limit: 50,
      );

      if (!mounted) return;

      // ✅ Check success
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>?;

        if (data != null) {
          final eventsData = data['events'] as List?;

          // ✅ Parse events if not empty
          if (eventsData != null && eventsData.isNotEmpty) {
            _allEvents = eventsData
                .map((e) => _parseEvent(e as Map<String, dynamic>))
                .toList();

            _displayedEvents = List<Map<String, dynamic>>.from(_allEvents);

            // ✅ Extract categories
            final Set<String> categorySet = {'Tất cả'};
            for (var event in _allEvents) {
              final category = event['category'] as String?;
              if (category != null && category.isNotEmpty) {
                categorySet.add(category);
              }
            }
            _categories = categorySet.toList();

            setState(() {
              _isLoadingEvents = false;
              _errorMessage = null;
            });

            debugPrint('✅ Loaded ${_allEvents.length} events successfully');
          } else {
            // No events from API
            _loadFallbackData();
            setState(() {
              _isLoadingEvents = false;
              _errorMessage = 'Không có sự kiện, hiển thị dữ liệu mẫu';
            });
            debugPrint('⚠️ Empty events list from API');
          }
        } else {
          _loadFallbackData();
          setState(() {
            _isLoadingEvents = false;
            _errorMessage = 'Lỗi cấu trúc API, hiển thị dữ liệu mẫu';
          });
          debugPrint('⚠️ Invalid API response structure');
        }
      } else {
        // API error
        final errorMsg = result['error'] as String? ?? 'Unknown error';
        _loadFallbackData();
        setState(() {
          _isLoadingEvents = false;
          _errorMessage = 'API Error: $errorMsg. Hiển thị dữ liệu mẫu';
        });
        debugPrint('❌ API Error: $errorMsg');
      }
    } catch (e, stackTrace) {
      if (mounted) {
        debugPrint('❌ Exception: $e\n$stackTrace');
        _loadFallbackData();
        setState(() {
          _isLoadingEvents = false;
          _errorMessage = 'Lỗi tải dữ liệu. Hiển thị dữ liệu mẫu';
        });
      }
    }
  }

  /// ✅ Load fallback data when API fails
  void _loadFallbackData() {
    _allEvents = EventData.eventDetails
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    _displayedEvents = List<Map<String, dynamic>>.from(_allEvents);
    _categories = EventData.getCategories();
  }

  /// ✅ Parse event from API - Handle multiple field names
  Map<String, dynamic> _parseEvent(Map<String, dynamic> eventData) {
    return {
      // ✅ CRITICAL: Parse event ID - with fallback
      'id': (eventData['id'] ?? eventData['event_id'] ?? '').toString(),
      'title': (eventData['title'] ?? 'Sự kiện').toString(),
      'image': (eventData['image'] ?? '').toString(),
      'description': (eventData['description'] ?? '').toString(),
      'category': (eventData['category'] ?? '').toString(),
      'venue': (eventData['venue'] ?? '').toString(),
      'address': (eventData['address'] ?? '').toString(),

      // ✅ Handle both snake_case and camelCase
      'eventDate':
          (eventData['event_date'] ?? eventData['eventDate'] ?? '').toString(),
      'endDate':
          (eventData['end_date'] ?? eventData['endDate'] ?? '').toString(),
      'eventTime':
          (eventData['event_time'] ?? eventData['eventTime'] ?? '').toString(),
      'artist': (eventData['artist'] ?? '').toString(),
      'duration': (eventData['duration'] ?? '').toString(),

      // ✅ Parse numeric fields safely
      'priceFrom': _parseInt(eventData['price_from'] ?? eventData['priceFrom']),
      'rating': _parseDouble(eventData['rating'] ?? 0.0),
      'isFeatured':
          (eventData['is_featured'] ?? eventData['isFeatured'] ?? false),
      'status': (eventData['status'] ?? 'upcoming').toString(),

      // ✅ Parse nested structures
      'ticketTypes': _parseTicketTypes(eventData['ticket_types']),
      'notes': _parseNotes(eventData['notes']),
    };
  }

  /// ✅ Parse numeric safely
  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// ✅ Parse double safely
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// ✅ Parse ticket types - Handle multiple API formats
  List<Map<String, dynamic>> _parseTicketTypes(dynamic ticketTypes) {
    if (ticketTypes == null || ticketTypes is! List) return [];

    return ticketTypes
        .whereType<Map<String, dynamic>>()
        .map((ticket) => {
              'id': (ticket['id'] ?? ticket['ticket_type_id'] ?? '').toString(),
              'name':
                  (ticket['ticket_name'] ?? ticket['name'] ?? 'Vé').toString(),
              'price': _parseInt(ticket['price']),
              'available': _parseInt(ticket['available_quantity'] ??
                  ticket['available'] ??
                  ticket['availableQuantity']),
            })
        .toList();
  }

  /// ✅ Parse notes
  List<String> _parseNotes(dynamic notes) {
    if (notes == null || notes is! List) return [];

    return notes
        .whereType<Map<String, dynamic>>()
        .map((note) =>
            (note['note_text'] ?? note['noteText'] ?? note).toString())
        .toList();
  }

  /// ✅ Filter events by category and search
  void _filterEvents() {
    setState(() {
      _displayedEvents = _allEvents.where((event) {
        // ✅ Category filter
        final categoryMatch = _selectedCategory == 'Tất cả' ||
            event['category'] == _selectedCategory;

        // ✅ Search filter - Check multiple fields
        final searchLower = _searchQuery.toLowerCase();
        final searchMatch = _searchQuery.isEmpty ||
            (event['title'] as String).toLowerCase().contains(searchLower) ||
            (event['venue'] as String).toLowerCase().contains(searchLower) ||
            (event['artist'] as String).toLowerCase().contains(searchLower) ||
            (event['category'] as String).toLowerCase().contains(searchLower);

        return categoryMatch && searchMatch;
      }).toList();
    });
  }

  /// ✅ Navigate to detail - Validate ID before navigate
  Future<void> _navigateToDetail(Map<String, dynamic> event) async {
    final eventId = event['id'] as String? ?? '';

    // ✅ CRITICAL: Validate event ID
    if (eventId.isEmpty) {
      _showErrorSnackBar('❌ Event ID không hợp lệ');
      debugPrint('⚠️ Cannot navigate: event ID is empty');
      return;
    }

    debugPrint('✅ Navigating to event detail: $eventId');

    // ✅ Navigate to EventDetailScreen
    // Let detail screen handle API fetching
    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventDetailScreen(
          eventData: Map<String, dynamic>.from(event),
        ),
      ),
    );
  }

  /// ✅ Show error snackbar
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFFF6B6B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          _buildFeaturedBanner(),
          _buildCategoryTabs(),

          // ✅ Show error message if any
          if (_errorMessage != null)
            SliverToBoxAdapter(
              child: Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFA726).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFA726)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Color(0xFFFFA726), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage ?? '',
                        style: const TextStyle(
                          color: Color(0xFFFFA726),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          _buildEventsList(),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.background,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Sự kiện',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
                _filterEvents();
              });
            },
            style: TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Tìm kiếm sự kiện...',
              hintStyle: TextStyle(color: AppColors.textSecondary),
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, color: AppColors.textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _filterEvents();
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.cardBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedBanner() {
    final featuredEvents =
        _allEvents.where((e) => e['isFeatured'] == true).take(5).toList();

    if (featuredEvents.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Container(
        height: 180,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: PageView.builder(
          itemCount: featuredEvents.length,
          itemBuilder: (context, index) {
            final event = featuredEvents[index];
            return _buildFeaturedCard(event);
          },
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(Map<String, dynamic> event) {
    return GestureDetector(
      onTap: () => _navigateToDetail(event),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: NetworkImage(event['image'] as String? ?? ''),
            fit: BoxFit.cover,
            onError: (_, __) {},
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.8),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'SỰ KIỆN NỔI BẬT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                event['title'] as String? ?? 'Sự kiện',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SliverToBoxAdapter(
      child: Container(
        height: 50,
        margin: const EdgeInsets.only(bottom: 16),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            final isSelected = category == _selectedCategory;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = category;
                  _filterEvents();
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.primary : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Center(
                  child: Text(
                    category,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEventsList() {
    // ✅ Loading state
    if (_isLoadingEvents) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Đang tải sự kiện...',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ Empty state
    if (_displayedEvents.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_busy,
                size: 80,
                color: AppColors.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Không tìm thấy sự kiện',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = 'Tất cả';
                    _searchController.clear();
                    _searchQuery = '';
                    _filterEvents();
                  });
                },
                child: Text(
                  'Đặt lại bộ lọc',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ Events list
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildEventCard(_displayedEvents[index]),
          childCount: _displayedEvents.length,
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    return GestureDetector(
      onTap: () => _navigateToDetail(event),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: Stack(
                children: [
                  Image.network(
                    event['image'] as String? ?? '',
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 180,
                      color: Colors.grey[800],
                      child: Icon(
                        Icons.event,
                        size: 60,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  // Category badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        event['category'] as String? ?? 'Event',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  // Rating badge
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            (event['rating'] ?? 0.0).toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event['title'] as String? ?? 'Sự kiện',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Artist
                  Row(
                    children: [
                      Icon(Icons.person_outline,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          event['artist'] as String? ?? 'N/A',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Venue
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          event['venue'] as String? ?? 'N/A',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Date & Time
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        '${EventData.formatDisplayDate(event['eventDate'] as String? ?? '')} • ${event['eventTime'] as String? ?? 'N/A'}',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Price & Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Giá từ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            EventData.formatPrice(
                              event['priceFrom'] as int? ?? 0,
                            ),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () => _navigateToDetail(event),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Mua vé',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
