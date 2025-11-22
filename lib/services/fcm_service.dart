import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cinemaapp/services/api_client.dart';
import 'package:cinemaapp/main.dart';
import 'package:cinemaapp/screens/notifications/notification_detail_screen.dart';
import 'package:cinemaapp/screens/tickets/ticket_detail_screen.dart';

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('📱 Background message received: ${message.notification?.title}');
}

class FCMService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final ApiClient _apiClient = ApiClient();

  /// Initialize FCM and local notifications
  static Future<void> initialize() async {
    try {
      // Initialize Firebase
      await Firebase.initializeApp();
      
      // Register background message handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Request notification permissions
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('📱 FCM Permission status: ${settings.authorizationStatus}');

      // Setup local notifications for foreground messages
      const AndroidInitializationSettings androidInit =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosInit = DarwinInitializationSettings();
      const InitializationSettings initSettings =
          InitializationSettings(android: androidInit, iOS: iosInit);

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create Android notification channels with MAX importance for heads-up display
      // Each channel must be created with high importance to show pop-up notifications
      final List<AndroidNotificationChannel> channels = [
        const AndroidNotificationChannel(
          'payment_alerts',
          'Thanh toán',
          description: 'Thông báo thanh toán vé',
          importance: Importance.max,  // MAX for heads-up
          playSound: true,
          enableVibration: true,
          showBadge: true,
        ),
        const AndroidNotificationChannel(
          'booking_alerts',
          'Đặt vé',
          description: 'Thông báo đặt vé',
          importance: Importance.max,  // MAX for heads-up
          playSound: true,
          enableVibration: true,
          showBadge: true,
        ),
        const AndroidNotificationChannel(
          'reminder_alerts',
          'Nhắc lịch',
          description: 'Nhắc lịch xem phim',
          importance: Importance.max,  // MAX for heads-up
          playSound: true,
          enableVibration: true,
          showBadge: true,
        ),
        const AndroidNotificationChannel(
          'high_priority_alerts',
          'Thông báo quan trọng',
          description: 'Thông báo quan trọng từ hệ thống',
          importance: Importance.max,  // MAX for heads-up
          playSound: true,
          enableVibration: true,
          showBadge: true,
        ),
      ];

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      
      if (androidPlugin != null) {
        for (final channel in channels) {
          await androidPlugin.createNotificationChannel(channel);
        }
      }

      // Get and send FCM token to backend
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        debugPrint('📱 FCM Token: ${token.substring(0, 20)}...');
        await _sendTokenToBackend(token);
      }

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen(_sendTokenToBackend);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification tap when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Check if app was opened from a notification
      RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }

      debugPrint('✅ FCM Service initialized successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing FCM: $e\n$stackTrace');
    }
  }

  /// Send FCM token to backend
  static Future<void> _sendTokenToBackend(String token) async {
    try {
      await _apiClient.post(
        '/auth/users/fcm-token',
        data: {'fcm_token': token},
      );
      debugPrint('✅ FCM token sent to backend');
    } catch (e) {
      debugPrint('❌ Error sending FCM token to backend: $e');
    }
  }

  /// Handle foreground messages (when app is open)
  static void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('📱 Foreground message: ${message.notification?.title}');

    // Show notification using local notifications
    _showLocalNotification(
      title: message.notification?.title ?? 'Thông báo',
      body: message.notification?.body ?? '',
      payload: message.data,
    );
  }

  /// Show local notification
  static Future<void> _showLocalNotification({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
  }) async {
    // Generate unique notification ID
    final int notificationId = DateTime.now().millisecondsSinceEpoch % 2147483647;
    final String bookingCode = payload['booking_code']?.toString() ?? 'notif_$notificationId';
    
    // Determine channel based on type
    String channelId = 'payment_alerts';
    String channelName = 'Thanh toán';
    
    final String? notifType = payload['type']?.toString();
    if (notifType == 'movie_reminder') {
      channelId = 'reminder_alerts';
      channelName = 'Nhắc lịch';
    } else if (notifType == 'booking_update') {
      channelId = 'booking_alerts';
      channelName = 'Đặt vé';
    }
    
    // Standard notification config - works on all devices
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
      channelShowBadge: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Use unique ID for each notification
    await _localNotifications.show(
      notificationId,
      title,
      body,
      notificationDetails,
      payload: jsonEncode(payload),
    );
    
    debugPrint('📱 Local notification shown - ID: $notificationId, Channel: $channelId, Tag: $bookingCode');
  }

  /// Handle notification tap
  static void _handleNotificationTap(RemoteMessage message) {
    debugPrint('📱 Notification tapped: ${message.data}');
    // Just open app - don't navigate anywhere
    // User can manually navigate to the content they want
    // This prevents "page not found" errors
    debugPrint('✅ App opened from notification tap');
  }

  /// Handle local notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    debugPrint('📱 Local notification tapped: ${response.payload}');

    if (response.payload != null && response.payload!.isNotEmpty) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.payload!);
        _handleNotificationTap(
          RemoteMessage(data: data),
        );
      } catch (e) {
        debugPrint('❌ Error parsing notification payload: $e');
      }
    }
  }

  /// Get current FCM token
  static Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      debugPrint('❌ Error getting FCM token: $e');
      return null;
    }
  }

  /// Delete FCM token (for logout)
  static Future<void> deleteToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      debugPrint('✅ FCM token deleted');
    } catch (e) {
      debugPrint('❌ Error deleting FCM token: $e');
    }
  }
}
