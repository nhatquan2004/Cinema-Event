import 'package:cinemaapp/models/user_model.dart';
import 'package:cinemaapp/screens/more/change_password_screen.dart';
import 'package:cinemaapp/screens/more/edit_profile_screen.dart';
import 'package:cinemaapp/screens/more/profile_screen.dart';
import 'package:cinemaapp/screens/wallet/wallet_screen.dart';
import 'package:cinemaapp/services/notification_service.dart';
import 'package:cinemaapp/services/fcm_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'auth_wrapper.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/events/event_detail_screen.dart';
import 'screens/events/events_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/movies/movie_detail_screen.dart';
import 'screens/movies/movie_info_screen.dart';
import 'screens/notifications/notification_detail_screen.dart';
import 'screens/notifications/notification_screen.dart';
import 'screens/notifications/notification_settings_screen.dart';
import 'screens/promotions/promo_detail_screen.dart';
import 'screens/tickets/ticket_detail_screen.dart';
import 'themes/app_theme.dart';
import 'utils/strings.dart';

// ✅ Global navigator key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Khởi tạo Notification Service
  await NotificationService.init();
  
  // ✅ Khởi tạo Firebase Cloud Messaging
  await FCMService.initialize();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF191D2D),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const CinemaBookingApp());
}

class CinemaBookingApp extends StatelessWidget {
  const CinemaBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      onGenerateRoute: (settings) {
        debugPrint('🔄 Navigating to: ${settings.name}');
        debugPrint('📦 Arguments type: ${settings.arguments?.runtimeType}');

        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (context) => const AuthWrapper(),
            );

          case '/auth':
            return MaterialPageRoute(
              builder: (context) => const AuthScreen(),
            );

          case '/home':
            return MaterialPageRoute(
              builder: (context) => const MainNavigation(),
            );

          case MovieDetailScreen.routeName:
            return _buildMovieDetailRoute(settings);

          case MovieInfoScreen.routeName:
            return _buildMovieInfoRoute(settings);

          case PromoDetailScreen.routeName:
            return _buildPromoDetailRoute(settings);

          case EventsScreen.routeName:
            return MaterialPageRoute(
              builder: (context) => const EventsScreen(),
            );

          case EventDetailScreen.routeName:
            return _buildEventDetailRoute(settings);

          // ✅ Routes cho Notification
          case NotificationScreen.routeName:
            return MaterialPageRoute(
              builder: (context) => const NotificationScreen(),
            );

          case NotificationDetailScreen.routeName:
            return _buildNotificationDetailRoute(settings);

          case NotificationSettingsScreen.routeName:
            return MaterialPageRoute(
              builder: (context) => const NotificationSettingsScreen(),
            );

          // ✅ Routes cho Profile
          case ProfileScreen.routeName:
            return MaterialPageRoute(
              builder: (context) => const ProfileScreen(),
            );
          case EditProfileScreen.routeName:
            final user = settings.arguments as User;
            return MaterialPageRoute(
              builder: (context) => EditProfileScreen(user: user),
            );
          case ChangePasswordScreen.routeName:
            return MaterialPageRoute(
              builder: (context) => const ChangePasswordScreen(),
            );
          
          case WalletScreen.routeName:
            return MaterialPageRoute(
              builder: (context) => const WalletScreen(),
            );

          default:
            return _buildUnknownRoute();
        }
      },
      initialRoute: '/',
      navigatorKey: navigatorKey, // ✅ Gán navigatorKey
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaleFactor:
                MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.2),
          ),
          child: ErrorBoundary(child: child!),
        );
      },
    );
  }

  /// ✅ Safe route builder cho MovieDetailScreen
  MaterialPageRoute _buildMovieDetailRoute(RouteSettings settings) {
    try {
      final args = settings.arguments;

      if (args == null) {
        debugPrint('⚠️ No arguments provided for MovieDetailScreen');
        return _buildUnknownRoute();
      }

      Map<String, dynamic> movieData;

      if (args is Map<String, dynamic>) {
        movieData = args;
      } else if (args is Map) {
        movieData = Map<String, dynamic>.from(args);
      } else {
        debugPrint('❌ Invalid argument type: ${args.runtimeType}');
        debugPrint('Expected: Map<String, dynamic>, Got: ${args.runtimeType}');
        return _buildUnknownRoute();
      }

      return MaterialPageRoute(
        builder: (context) => MovieDetailScreen.fromMap(movieData),
        settings: settings,
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error building MovieDetailScreen route: $e');
      debugPrint('Stack trace: $stackTrace');
      return _buildUnknownRoute();
    }
  }

  /// ✅ Safe route builder cho MovieInfoScreen
  MaterialPageRoute _buildMovieInfoRoute(RouteSettings settings) {
    try {
      final args = settings.arguments;

      if (args == null) {
        debugPrint('⚠️ No arguments provided for MovieInfoScreen');
        return _buildUnknownRoute();
      }

      Map<String, dynamic> movieData;

      if (args is Map<String, dynamic>) {
        movieData = args;
      } else if (args is Map) {
        movieData = Map<String, dynamic>.from(args);
      } else {
        debugPrint('❌ Invalid argument type: ${args.runtimeType}');
        return _buildUnknownRoute();
      }

      return MaterialPageRoute(
        builder: (context) => MovieInfoScreen.fromMap(movieData),
        settings: settings,
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error building MovieInfoScreen route: $e');
      debugPrint('Stack trace: $stackTrace');
      return _buildUnknownRoute();
    }
  }

  /// ✅ Safe route builder cho PromoDetailScreen
  MaterialPageRoute _buildPromoDetailRoute(RouteSettings settings) {
    try {
      final args = settings.arguments;

      if (args == null) {
        debugPrint('⚠️ No arguments provided for PromoDetailScreen');
        return _buildUnknownRoute();
      }

      Map<String, dynamic> promoData;

      if (args is Map<String, dynamic>) {
        promoData = args;
      } else if (args is Map) {
        promoData = Map<String, dynamic>.from(args);
      } else {
        debugPrint(
            '❌ Invalid argument type for PromoDetailScreen: ${args.runtimeType}');
        return _buildUnknownRoute();
      }

      debugPrint(
          '✅ Building PromoDetailScreen with data: ${promoData['title']}');

      return MaterialPageRoute(
        builder: (context) => PromoDetailScreen(data: promoData),
        settings: settings,
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error building PromoDetailScreen route: $e');
      debugPrint('Stack trace: $stackTrace');
      return _buildUnknownRoute();
    }
  }

  /// ✅ Safe route builder cho EventDetailScreen
  MaterialPageRoute _buildEventDetailRoute(RouteSettings settings) {
    try {
      final args = settings.arguments;

      if (args == null) {
        debugPrint('⚠️ No arguments provided for EventDetailScreen');
        return _buildUnknownRoute();
      }

      Map<String, dynamic> eventData;

      if (args is Map<String, dynamic>) {
        eventData = args;
      } else if (args is Map) {
        eventData = Map<String, dynamic>.from(args);
      } else {
        debugPrint(
            '❌ Invalid argument type for EventDetailScreen: ${args.runtimeType}');
        return _buildUnknownRoute();
      }

      debugPrint(
          '✅ Building EventDetailScreen with data: ${eventData['title']}');

      return MaterialPageRoute(
        builder: (context) => EventDetailScreen(eventData: eventData),
        settings: settings,
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error building EventDetailScreen route: $e');
      debugPrint('Stack trace: $stackTrace');
      return _buildUnknownRoute();
    }
  }

  /// ✅ THÊM MỚI: Safe route builder cho NotificationDetailScreen
  MaterialPageRoute _buildNotificationDetailRoute(RouteSettings settings) {
    try {
      final args = settings.arguments;

      if (args == null) {
        debugPrint('⚠️ No arguments provided for NotificationDetailScreen');
        return _buildUnknownRoute();
      }

      Map<String, dynamic> notificationData;

      if (args is Map<String, dynamic>) {
        notificationData = args;
      } else if (args is Map) {
        notificationData = Map<String, dynamic>.from(args);
      } else {
        debugPrint(
            '❌ Invalid argument type for NotificationDetailScreen: ${args.runtimeType}');
        return _buildUnknownRoute();
      }

      debugPrint(
          '✅ Building NotificationDetailScreen with data: ${notificationData['title']}');

      return MaterialPageRoute(
        builder: (context) =>
            NotificationDetailScreen(notification: notificationData),
        settings: settings,
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error building NotificationDetailScreen route: $e');
      debugPrint('Stack trace: $stackTrace');
      return _buildUnknownRoute();
    }
  }

  /// Fallback route khi có lỗi
  MaterialPageRoute _buildUnknownRoute() {
    return MaterialPageRoute(
      builder: (context) => const ErrorScreen(
        title: 'Trang không tồn tại',
        message: 'Không thể tìm thấy trang bạn đang tìm kiếm.',
      ),
    );
  }
}

/// ✅ Error Boundary
class ErrorBoundary extends StatelessWidget {
  final Widget child;
  final String? errorMessage;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// ✅ Error Screen khi route không tồn tại
class ErrorScreen extends StatelessWidget {
  final String title;
  final String message;

  const ErrorScreen({
    super.key,
    required this.title,
    required this.message,
  });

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
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Error icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.red.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.error_outline_rounded,
                      size: 60,
                      color: Colors.red.shade400,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Message
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // Back button
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/home',
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.home_rounded),
                    label: const Text(
                      'Về trang chủ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B6B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
