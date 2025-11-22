// lib/auth_wrapper.dart

import 'package:flutter/material.dart';

import 'screens/auth/auth_screen.dart';
import 'screens/home/home_screen.dart';
import 'utils/colors.dart';
import 'utils/strings.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  /// ✅ Kiểm tra auth status khi app khởi động
  Future<void> _checkAuthStatus() async {
    try {
      // TODO: Sau khi có API, sẽ thay bằng:
      // final authService = AuthApiService();
      // final isLoggedIn = await authService.checkAuthStatus();

      // Giả lập check auth (tạm thời)
      await Future.delayed(const Duration(seconds: 1));

      // TODO: Đọc token từ secure storage
      // final token = await _storage.read(key: 'access_token');
      // _isAuthenticated = token != null;

      // Tạm thời set false (chưa đăng nhập)
      _isAuthenticated = false;
    } catch (e) {
      debugPrint('❌ Error checking auth status: $e');
      _isAuthenticated = false;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    // Kiểm tra đã đăng nhập chưa
    if (_isAuthenticated) {
      return const HomeScreen();
    } else {
      return const AuthScreen();
    }
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.backgroundGradient,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1500),
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: AppColors.primaryGradient,
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowPrimary,
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.local_movies,
                        color: AppColors.textPrimary,
                        size: 50,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                strokeWidth: 3,
              ),
              const SizedBox(height: 30),
              Text(
                AppStrings.appName,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Đang khởi tạo...',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 40),
              _buildLoadingDots(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingDots() {
    return StatefulBuilder(
      builder: (context, setState) {
        return TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
          onEnd: () {
            Future.delayed(const Duration(milliseconds: 300), () {
              if (context.mounted) {
                setState(() {});
              }
            });
          },
          builder: (context, double value, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                final delay = index * 0.3;
                final animValue = (value - delay).clamp(0.0, 1.0);
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(animValue),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }
}
