import 'dart:convert';
import 'package:cinemaapp/models/notification_model.dart';
import 'package:cinemaapp/screens/notifications/notification_detail_screen.dart';
import 'package:cinemaapp/screens/notifications/notification_settings_screen.dart';
import 'package:cinemaapp/services/notification_service.dart';
import 'package:cinemaapp/utils/colors.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationScreen extends StatefulWidget {
  static const routeName = '/notifications';

  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => NotificationScreenState();
}

class NotificationScreenState extends State<NotificationScreen> 
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  final NotificationService _notificationService = NotificationService();

  List<Notification> _allNotifications = [];
  List<Notification> _filteredNotifications = [];

  bool _isLoading = true;
  String? _errorMessage;
  bool _hasLoadedOnce = false;

  String _selectedCategory = 'Tất cả';
  final List<String> _categories = ['Tất cả', 'Nhắc nhở', 'Phim Mới', 'Ưu đãi'];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('vi', timeago.ViMessages());
    WidgetsBinding.instance.addObserver(this);
    _fetchNotifications();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh when app comes back to foreground
    if (state == AppLifecycleState.resumed && _hasLoadedOnce) {
      _fetchNotifications();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only refresh after first load (when switching tabs)
    if (_hasLoadedOnce && mounted) {
      _fetchNotifications();
    }
  }

  // Public method to trigger refresh from parent
  void refreshNotifications() {
    if (mounted && _hasLoadedOnce) {
      _fetchNotifications();
    }
  }

  Future<void> _fetchNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      print('🔄 Fetching notifications...');
      final response = await _notificationService.getNotifications();
      print('✅ Got response: ${response.keys}');
      
      final List<dynamic> notificationJson = response['notifications'];
      print('📦 Raw notifications count: ${notificationJson.length}');
      
      final List<Notification> notifications = notificationJson
          .map((json) {
            try {
              return Notification.fromJson(json);
            } catch (e) {
              print('❌ Error parsing notification: $e');
              print('   JSON: $json');
              rethrow;
            }
          })
          .toList();

      // DEBUG: Log notifications
      print('📊 Total parsed notifications: ${notifications.length}');
      final newReleaseCount = notifications.where((n) => n.type == 'NEW_RELEASE').length;
      print('🎬 NEW_RELEASE notifications: $newReleaseCount');
      if (newReleaseCount > 0) {
        final firstNew = notifications.firstWhere((n) => n.type == 'NEW_RELEASE');
        print('   First NEW_RELEASE: ${firstNew.title}');
        print('   Type: ${firstNew.type}');
      }

      // Restore mock notification logic
      await _checkAndLoadScheduledNotification(notifications);

      setState(() {
        _allNotifications = notifications;
        _isLoading = false;
        _hasLoadedOnce = true;
        _filterNotifications(_selectedCategory);
      });
      
      print('✅ Notifications loaded and filtered');
    } catch (e, stackTrace) {
      print('❌ Error fetching notifications: $e');
      print('Stack trace: $stackTrace');
      setState(() {
        _isLoading = false;
        _hasLoadedOnce = true;
        _errorMessage = "Không thể tải thông báo. Vui lòng thử lại.";
      });
    }
  }

  // Restored function to check for mock scheduled notification
  Future<void> _checkAndLoadScheduledNotification(List<Notification> apiNotifications) async {
    final prefs = await SharedPreferences.getInstance();
    final notificationJsonString = prefs.getString('scheduled_notification_data');
    final scheduledTimeString = prefs.getString('scheduled_notification_time');

    if (notificationJsonString != null && scheduledTimeString != null) {
      final scheduledTime = DateTime.parse(scheduledTimeString);
      if (DateTime.now().isAfter(scheduledTime)) {
        try {
          final mockNotification = Notification.fromJson(jsonDecode(notificationJsonString));
          // Avoid adding duplicates if user refreshes
          if (!apiNotifications.any((n) => n.id == mockNotification.id)) {
            apiNotifications.insert(0, mockNotification);
          }
          // Clean up prefs
          await prefs.remove('scheduled_notification_data');
          await prefs.remove('scheduled_notification_time');
        } catch(e) {
          // The stored JSON might be in an old, incompatible format. Ignore it.
          debugPrint("Could not parse mock notification from SharedPreferences: $e");
        }
      }
    }
  }

  void _filterNotifications(String category) {
    _selectedCategory = category;
    setState(() {
      if (category == 'Tất cả') {
        _filteredNotifications = List.from(_allNotifications);
      } else {
        _filteredNotifications = _allNotifications.where((n) {
          if (category == 'Nhắc nhở') return n.type == 'MOVIE_REMINDER';
          if (category == 'Phim Mới') return n.type == 'NEW_RELEASE';
          if (category == 'Ưu đãi') return n.type == 'PROMOTION';
          return false;
        }).toList();
      }
    });
  }

  Future<void> _markAsRead(Notification notification) async {
    final int index =
        _allNotifications.indexWhere((n) => n.id == notification.id);
    if (index != -1 && !_allNotifications[index].isRead) {
      // Update UI immediately
      setState(() {
        _allNotifications[index] = _allNotifications[index].copyWith(isRead: true);
        _filterNotifications(_selectedCategory);
      });
      
      // Call API to persist in database
      try {
        await _notificationService.markAsRead(notification.id);
      } catch (e) {
        debugPrint('❌ Error marking notification as read: $e');
        // Revert UI if API call fails
        if (mounted) {
          setState(() {
            _allNotifications[index] = _allNotifications[index].copyWith(isRead: false);
            _filterNotifications(_selectedCategory);
          });
        }
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _notificationService.markAllAsRead();
      await _fetchNotifications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã đánh dấu tất cả là đã đọc.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thao tác thất bại. Vui lòng thử lại.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  int _getUnreadCountForCategory(String category) {
    if (category == 'Tất cả') {
      return _allNotifications.where((n) => !n.isRead).length;
    }
    String type;
    switch (category) {
      case 'Nhắc nhở':
        type = 'MOVIE_REMINDER';
        break;
      case 'Phim Mới':
        type = 'NEW_RELEASE';
        break;
      case 'Ưu đãi':
        type = 'PROMOTION';
        break;
      default:
        return 0;
    }
    return _allNotifications
        .where((n) => n.type == type && !n.isRead)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Cài đặt',
            onPressed: () => _showSettingsMenu(context),
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchNotifications,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }
    
    if (_filteredNotifications.isEmpty) {
        return Center(
          child: Text(
            'Không có thông báo nào trong mục này.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
        );
    }

    return RefreshIndicator(
      onRefresh: _fetchNotifications,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _filteredNotifications.length,
        separatorBuilder: (context, index) => Divider(
          color: AppColors.border.withOpacity(0.2),
          height: 1,
          thickness: 1,
          indent: 88,
        ),
        itemBuilder: (context, index) {
          final notification = _filteredNotifications[index];
          return _buildNotificationItem(context, notification);
        },
      ),
    );
  }

  void _showSettingsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.mark_chat_read_outlined,
                    color: Colors.blueAccent),
                title: const Text('Đánh dấu đã đọc tất cả'),
                onTap: () {
                  Navigator.pop(context);
                  _markAllAsRead();
                },
              ),
              const Divider(),
              ListTile(
                leading:
                    const Icon(Icons.timer_outlined, color: Colors.greenAccent),
                title: const Text('Cài đặt thời gian nhắc'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(
                      context, NotificationSettingsScreen.routeName);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          final unreadCount = _getUnreadCountForCategory(category);

          return GestureDetector(
            onTap: () => _filterNotifications(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected
                    ? null
                    : AppColors.cardBackground.withOpacity(0.5),
                border: Border.all(
                  color: isSelected ? Colors.transparent : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        color:
                            isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (unreadCount > 0) const SizedBox(width: 8),
                    if (unreadCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.2)
                              : Colors.redAccent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationImage(Notification notification, bool isUnread) {
    // Get thumbnail URL from link_data
    String? thumbnailUrl;
    if (notification.linkData?.thumbnailUrl != null && notification.linkData!.thumbnailUrl!.isNotEmpty) {
      thumbnailUrl = notification.linkData!.thumbnailUrl;
    }

    if (thumbnailUrl != null && thumbnailUrl.isNotEmpty) {
      // Show movie poster
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          thumbnailUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to icon if image fails to load
            return _buildNotificationIcon(isUnread);
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildNotificationIcon(isUnread);
          },
        ),
      );
    } else {
      // Fallback to icon if no poster
      return _buildNotificationIcon(isUnread);
    }
  }

  Widget _buildNotificationIcon(bool isUnread) {
    return Container(
      decoration: BoxDecoration(
        color: isUnread 
            ? AppColors.primaryYellow.withOpacity(0.15)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: isUnread
            ? Border.all(
                color: AppColors.primaryYellow.withOpacity(0.3),
                width: 1,
              )
            : null,
      ),
      child: Icon(
        Icons.notifications_rounded,
        color: isUnread 
            ? AppColors.primaryYellow 
            : AppColors.textSecondary,
        size: 28,
      ),
    );
  }

  Widget _buildNotificationItem(
      BuildContext context, Notification notification) {
    final time = timeago.format(notification.receivedAt, locale: 'vi');
    final isUnread = !notification.isRead;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isUnread ? 1.0 : 0.6,
      child: ListTile(
        onTap: () {
          _markAsRead(notification);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NotificationDetailScreen(
                  notification: notification.toJson()),
            ),
          );
        },
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: SizedBox(
          width: 56,
          height: 56,
          child: _buildNotificationImage(notification, isUnread),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
            color: isUnread ? Colors.white : Colors.white70,
          ),
        ),
        subtitle: Text(
          notification.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isUnread ? Colors.white70 : Colors.white54,
          ),
        ),
        trailing: Text(
          time,
          style: TextStyle(
            color: isUnread 
                ? AppColors.primaryYellow.withOpacity(0.8)
                : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: isUnread ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
