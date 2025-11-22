import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cinemaapp/main.dart';
import 'package:cinemaapp/models/notification_model.dart';
import 'package:cinemaapp/models/notification_settings_model.dart';
import 'package:cinemaapp/screens/notifications/notification_detail_screen.dart';
import 'package:cinemaapp/services/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
void onDidReceiveNotificationResponse(NotificationResponse notificationResponse) {
  debugPrint('📬 Notification tapped with payload: ${notificationResponse.payload}');
  if (notificationResponse.payload != null &&
      notificationResponse.payload!.isNotEmpty) {
    try {
      final Map<String, dynamic> data = jsonDecode(notificationResponse.payload!);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (navigatorKey.currentState != null) {
          navigatorKey.currentState!.pushNamed(
            NotificationDetailScreen.routeName,
            arguments: data,
          );
        }
      });
    } catch (e) {
      debugPrint('Error decoding notification payload or navigating: $e');
    }
  }
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final ApiClient _apiClient = ApiClient();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'movie_reminder_channel',
    'Movie Reminders',
    description: 'Channel for movie reminder notifications.',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static Future<void> init() async {
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings();
      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
      );

      if (Platform.isAndroid) {
        final androidImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidImplementation?.createNotificationChannel(_channel);
      }

      if (Platform.isAndroid) {
        await Permission.notification.request();
        await Permission.scheduleExactAlarm.request();
      }

      final NotificationAppLaunchDetails? launchDetails =
          await _notificationsPlugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        if (launchDetails!.notificationResponse != null) {
          onDidReceiveNotificationResponse(launchDetails.notificationResponse!);
        }
      }

      debugPrint('✅ NotificationService initialized successfully.');
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing NotificationService: $e\n$stackTrace');
    }
  }

  static Future<void> scheduleMovieReminder({
    required int id,
    required String movieTitle,
    required DateTime showTime,
    required int reminderMinutes,
    String? payload,
  }) async {
    try {
      final scheduledTime = showTime.subtract(Duration(minutes: reminderMinutes));

      if (scheduledTime.isBefore(DateTime.now())) {
        debugPrint("⚠️ Scheduled time is in the past. Notification not scheduled.");
        return;
      }

      final tz.TZDateTime tzScheduledTime =
          tz.TZDateTime.from(scheduledTime, tz.local);

      final NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/ic_launcher',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        '🎬 Nhắc nhở xem phim',
        'Phim "$movieTitle" của bạn sẽ bắt đầu trong $reminderMinutes phút nữa!',
        tzScheduledTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );

      debugPrint('✅ Scheduled notification for "$movieTitle" at $tzScheduledTime');
    } catch (e, stackTrace) {
      debugPrint('❌ Error scheduling notification: $e\n$stackTrace');
    }
  }

  Future<Map<String, dynamic>> getNotifications(
      {int page = 1, int limit = 100}) async {  // ✅ Get all notifications (max limit)
    try {
      final response = await _apiClient.get(
        '/api/notifications',
        queryParameters: {'page': page, 'limit': limit},
      );
      return response.data;
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _apiClient.get('/api/notifications/unread-count');
      return response.data['unread_count'] as int;
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<NotificationSettings> getNotificationSettings() async {
    try {
      final response = await _apiClient.get('/api/users/me/notification-settings');
      return NotificationSettings.fromJson(response.data);
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<NotificationSettings> updateNotificationSettings(
      NotificationSettings settings) async {
    try {
      final response = await _apiClient.put(
        '/api/users/me/notification-settings',
        data: settings.toJson(),
      );
      return NotificationSettings.fromJson(response.data);
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _apiClient.post('/api/notifications/$notificationId/mark-as-read');
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiClient.post('/api/notifications/mark-all-as-read');
    } on DioException catch (e) {
      throw _apiClient.handleError(e);
    }
  }
}
