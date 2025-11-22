import 'dart:convert';

import 'package:cinemaapp/services/notification_service.dart';
import 'package:cinemaapp/models/notification_settings_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  static const routeName = '/notification-settings';
  static const String reminderTimeKey = 'reminder_time';

  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  int _selectedTime = 30;
  final TextEditingController _customTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _customTimeController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedTime =
          prefs.getInt(NotificationSettingsScreen.reminderTimeKey) ?? 30;
    });
  }

  // HÀM LƯU VÀ TỰ ĐỘNG LÊN LỊCH
  Future<void> _saveAndScheduleSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        NotificationSettingsScreen.reminderTimeKey, _selectedTime);

    // ✅ NEW: Update backend settings
    try {
      final notificationService = NotificationService();
      await notificationService.updateNotificationSettings(
        NotificationSettings(
          movieReminderMinutes: _selectedTime,
          enableNewReleases: true,
          enablePromotions: true,
          enableEventReminders: true,
        ),
      );
      print('✅ Updated backend notification settings: $_selectedTime minutes');
    } catch (e) {
      print('❌ Failed to update backend settings: $e');
      // Continue anyway - local settings still saved
    }

    // Giả lập phim sắp chiếu để demo
    final showTime = DateTime(2025, 11, 14, 11, 00);
    const movieTitle = 'Lật Mặt 7';

    // Tự động lên lịch thông báo
    await NotificationService.scheduleMovieReminder(
      id: 1, // ID cho phim Lật Mặt 7
      movieTitle: movieTitle,
      showTime: showTime,
      reminderMinutes: _selectedTime,
    );

    // *** BẮT ĐẦU THÊM MỚI: LƯU DỮ LIỆU ĐỂ HIỂN THỊ TRONG APP ***
    final scheduledTime = showTime.subtract(Duration(minutes: _selectedTime));
    final notificationData = {
      'type': 'MOVIE_REMINDER',
      'title': 'Nhắc nhở xem phim',
      'body':
          'Phim \'$movieTitle\' của bạn sẽ bắt đầu trong $_selectedTime phút nữa tại rạp BHD Star.',
      'full_body':
          'Phim \'$movieTitle\' của bạn sẽ bắt đầu trong $_selectedTime phút nữa tại rạp BHD Star. Hãy chuẩn bị sẵn sàng cho những giây phút giải trí tuyệt vời!',
      'time': 'bây giờ', // Sẽ được cập nhật khi hiển thị
      'isRead': false,
      'thumbnailUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRyllhRnAiUECqKv2gc43caNoBeyibLwHkHAQ&s'
    };

    await prefs.setString(
        'scheduled_notification_data', jsonEncode(notificationData));
    await prefs.setString(
        'scheduled_notification_time', scheduledTime.toIso8601String());
    // *** KẾT THÚC THÊM MỚI ***

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Đã lưu và tự động lên lịch nhắc trước ${_selectedTime} phút.'),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _onTimeChanged(int? newValue) {
    if (newValue != null) {
      setState(() {
        _selectedTime = newValue;
      });
      _saveAndScheduleSettings(); // GỌI HÀM MỚI
    }
  }

  Future<void> _showCustomTimeDialog() async {
    _customTimeController.text = _selectedTime.toString();
    final int? customTime = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Tùy chỉnh thời gian',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: _customTimeController,
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Số phút',
            labelStyle: TextStyle(color: Colors.white70),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              final time = int.tryParse(_customTimeController.text);
              if (time != null && time > 0) {
                Navigator.of(context).pop(time);
              }
            },
            child: const Text('OK', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (customTime != null) {
      _onTimeChanged(customTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt thông báo'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Nhắc trước giờ chiếu phim',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _buildTimeOption(15, '15 phút trước'),
          _buildTimeOption(30, '30 phút trước'),
          _buildTimeOption(60, '1 giờ trước'),
          _buildTimeOption(120, '2 giờ trước'),
          ListTile(
            title: Text('Tùy chỉnh...',
                style: TextStyle(color: AppColors.textPrimary)),
            trailing: Icon(Icons.edit_outlined,
                color: AppColors.textSecondary, size: 20),
            onTap: _showCustomTimeDialog,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeOption(int value, String title) {
    return RadioListTile<int>(
      title: Text(title, style: TextStyle(color: AppColors.textPrimary)),
      value: value,
      groupValue: _selectedTime,
      onChanged: _onTimeChanged,
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
    );
  }
}
