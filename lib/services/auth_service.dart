import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Đăng nhập với email và password
  /// POST /api/auth/login
  /// Dùng cho: AuthScreen (LoginForm)
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validation
      if (email.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'error': 'Email và password không được để trống',
        };
      }

      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'error': 'Email không hợp lệ',
        };
      }

      if (password.length < 6) {
        return {
          'success': false,
          'error': 'Password phải có ít nhất 6 ký tự',
        };
      }

      final response = await _apiClient.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        // Backend trả về: {success: bool, data: {user, token, refreshToken}, error: {...}}
        if (responseData['success'] == false) {
          return {
            'success': false,
            'error': responseData['error']?['message'] ?? 'Đăng nhập thất bại',
          };
        }

        final data = responseData['data'];
        final token = data['token'] as String?;
        final user = data['user'] as Map?;

        // ⚠️ CHECK EMAIL VERIFICATION
        if (user != null && user['emailVerified'] == false) {
          return {
            'success': false,
            'error':
                'Bạn chưa xác nhận email của mình. Vui lòng kiểm tra hộp thư.',
            'emailNotVerified': true,
            'userEmail': user['email'],
          };
        }

        // Lưu token vào secure storage
        if (token != null) {
          await _secureStorage.write(key: 'auth_token', value: token);
        }

        // Lưu user info vào shared preferences
        if (user != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userId', user['uid'] ?? '');
          await prefs.setString('userEmail', user['email'] ?? email);
          await prefs.setString('userName', user['displayName'] ?? '');
          await prefs.setString('userAvatar', user['photoURL'] ?? '');
          // ✅ FIX 1: Thêm dòng lưu số điện thoại
          await prefs.setString('userPhone', user['phone'] ?? 'Chưa cập nhật');
          await prefs.setBool('isLoggedIn', true);
        }

        // ✅ Gửi FCM token lên backend ngay sau khi login
        // Fire and forget - không await để không block login flow
        _sendFCMTokenToBackend().catchError((e) {
          print('⚠️ FCM token send failed (non-blocking): $e');
        });

        return {
          'success': true,
          'data': {
            'token': token,
            'user': user,
          },
        };
      } else {
        return {
          'success': false,
          'error': 'Đăng nhập thất bại',
        };
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return {
          'success': false,
          'error': 'Email hoặc password không chính xác',
        };
      } else if (e.response?.statusCode == 404) {
        return {
          'success': false,
          'error': 'Tài khoản không tồn tại',
        };
      }

      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Đăng ký tài khoản mới
  /// POST /auth/register
  /// Dùng cho: AuthScreen (RegisterForm)
  ///
  /// ⚠️ phoneNumber là REQUIRED (backend yêu cầu)
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phoneNumber, // ⚠️ Changed to required
  }) async {
    try {
      // Validation
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'error': 'Vui lòng điền đầy đủ thông tin',
        };
      }

      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'error': 'Email không hợp lệ',
        };
      }

      if (password.length < 6) {
        return {
          'success': false,
          'error': 'Password phải có ít nhất 6 ký tự',
        };
      }

      if (password != confirmPassword) {
        return {
          'success': false,
          'error': 'Password không khớp',
        };
      }

      if (name.length < 3) {
        return {
          'success': false,
          'error': 'Tên phải có ít nhất 3 ký tự',
        };
      }

      // Validate phone number (required)
      if (phoneNumber.isEmpty) {
        return {
          'success': false,
          'error': 'Số điện thoại không được để trống',
        };
      }

      if (phoneNumber.length < 10) {
        return {
          'success': false,
          'error': 'Số điện thoại phải có ít nhất 10 số',
        };
      }

      final response = await _apiClient.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'phone_number': phoneNumber,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        // Backend trả về: {success: bool, data: {user, token, refreshToken}, error: {...}}
        if (responseData['success'] == false) {
          return {
            'success': false,
            'error': responseData['error']?['message'] ?? 'Đăng ký thất bại',
          };
        }

        final data = responseData['data'];
        final token = data['token'] as String?;
        final user = data['user'] as Map?;

        // Lưu token
        if (token != null) {
          await _secureStorage.write(key: 'auth_token', value: token);
        }

        // Lưu user info
        if (user != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userId', user['uid'] ?? '');
          await prefs.setString('userEmail', user['email'] ?? email);
          await prefs.setString('userName', user['displayName'] ?? name);
          await prefs.setString('userAvatar', user['photoURL'] ?? '');
          // ✅ FIX 2: Thêm dòng lưu số điện thoại từ phoneNumber parameter
          await prefs.setString('userPhone', phoneNumber ?? 'Chưa cập nhật');
          await prefs.setBool('isLoggedIn', true);
        }

        // ✅ Gửi FCM token lên backend ngay sau khi register
        // Fire and forget - không await để không block register flow
        _sendFCMTokenToBackend().catchError((e) {
          print('⚠️ FCM token send failed (non-blocking): $e');
        });

        return {
          'success': true,
          'data': {
            'token': token,
            'user': user,
          },
        };
      } else {
        return {
          'success': false,
          'error': 'Đăng ký thất bại',
        };
      }
    } on DioException catch (e) {
      // Backend trả về success: false trong response body, không phải HTTP error
      if (e.response?.statusCode == 200) {
        final responseData = e.response?.data;
        if (responseData != null && responseData['success'] == false) {
          return {
            'success': false,
            'error': responseData['error']?['message'] ?? 'Đăng ký thất bại',
          };
        }
      }

      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Đổi password
  /// POST /api/auth/change-password
  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      if (oldPassword.isEmpty || newPassword.isEmpty) {
        return {
          'success': false,
          'error': 'Vui lòng điền đầy đủ thông tin',
        };
      }

      if (newPassword.length < 6) {
        return {
          'success': false,
          'error': 'Password mới phải có ít nhất 6 ký tự',
        };
      }

      if (newPassword != confirmPassword) {
        return {
          'success': false,
          'error': 'Password không khớp',
        };
      }

      if (oldPassword == newPassword) {
        return {
          'success': false,
          'error': 'Password mới phải khác password cũ',
        };
      }

      await _apiClient.post(
        '/auth/change-password',
        data: {
          'current_password': oldPassword,
          'new_password': newPassword,
        },
      );

      return {
        'success': true,
        'message': 'Đổi password thành công',
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return {
          'success': false,
          'error': 'Password cũ không chính xác',
        };
      }

      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Quên password - Gửi reset link
  /// POST /api/auth/forgot-password
  Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    try {
      if (email.isEmpty) {
        return {
          'success': false,
          'error': 'Email không được để trống',
        };
      }

      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'error': 'Email không hợp lệ',
        };
      }

      await _apiClient.post(
        '/auth/reset-password',
        data: {
          'email': email,
        },
      );

      return {
        'success': true,
        'message': 'Link reset password đã được gửi đến email của bạn',
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return {
          'success': false,
          'error': 'Email không tồn tại trong hệ thống',
        };
      }

      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Reset password
  /// POST /api/auth/reset-password
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      if (token.isEmpty || newPassword.isEmpty) {
        return {
          'success': false,
          'error': 'Vui lòng điền đầy đủ thông tin',
        };
      }

      if (newPassword.length < 6) {
        return {
          'success': false,
          'error': 'Password phải có ít nhất 6 ký tự',
        };
      }

      if (newPassword != confirmPassword) {
        return {
          'success': false,
          'error': 'Password không khớp',
        };
      }

      await _apiClient.post(
        '/api/auth/reset-password',
        data: {
          'token': token,
          'new_password': newPassword,
        },
      );

      return {
        'success': true,
        'message': 'Reset password thành công',
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        return {
          'success': false,
          'error': 'Token không hợp lệ hoặc đã hết hạn',
        };
      }

      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Đăng xuất
  /// POST /api/auth/logout
  Future<Map<String, dynamic>> logout() async {
    try {
      // Gọi API logout (optional - server có thể không cần)
      try {
        await _apiClient.post('/auth/logout', data: {});
      } catch (e) {
        // Nếu API logout fail, vẫn tiếp tục xóa local data
      }

      // Xóa token từ secure storage
      await _secureStorage.delete(key: 'auth_token');

      // Xóa user info từ shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userId');
      await prefs.remove('userEmail');
      await prefs.remove('userName');
      await prefs.remove('userAvatar');
      await prefs.remove('userPhone');
      await prefs.setBool('isLoggedIn', false);

      return {
        'success': true,
        'message': 'Đăng xuất thành công',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi khi đăng xuất: $e',
      };
    }
  }

  /// Kiểm tra xem có token không (đã đăng nhập)
  Future<bool> isAuthenticated() async {
    try {
      final token = await _secureStorage.read(key: 'auth_token');
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Lấy token từ secure storage
  Future<String?> getToken() async {
    try {
      return await _secureStorage.read(key: 'auth_token');
    } catch (e) {
      return null;
    }
  }

  /// Kiểm tra trạng thái login từ SharedPreferences
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('isLoggedIn') ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Lấy user info từ SharedPreferences
  Future<Map<String, dynamic>?> getUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId == null || userId.isEmpty) {
        return null;
      }

      return {
        'id': userId,
        'email': prefs.getString('userEmail') ?? '',
        'name': prefs.getString('userName') ?? '',
        'avatar': prefs.getString('userAvatar') ?? '',
        'phone': prefs.getString('userPhone') ?? '',
      };
    } catch (e) {
      return null;
    }
  }

  /// Làm mới token
  /// POST /api/auth/refresh-token
  Future<Map<String, dynamic>> refreshToken() async {
    try {
      final response = await _apiClient.post('/api/auth/refresh-token');
      final newToken = response.data['token'] as String?;

      if (newToken != null) {
        await _secureStorage.write(key: 'auth_token', value: newToken);
      }

      return {
        'success': true,
        'token': newToken,
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Token expired, cần login lại
        await logout();
        return {
          'success': false,
          'error': 'Token hết hạn, vui lòng login lại',
        };
      }

      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Helper: Kiểm tra email hợp lệ
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Helper: Gửi FCM token lên backend ngay sau login/register
  Future<void> _sendFCMTokenToBackend() async {
    try {
      print('🔄 Attempting to send FCM token to backend...');
      
      // Lấy FCM token từ Firebase
      final fcmToken = await FirebaseMessaging.instance.getToken();
      print('📱 Got FCM token: ${fcmToken?.substring(0, 20)}...');
      
      if (fcmToken != null && fcmToken.isNotEmpty) {
        // Gửi lên backend dưới dạng JSON
        await _apiClient.post(
          '/auth/users/fcm-token',
          data: {
            'fcm_token': fcmToken,
          },
        );
        print('✅ FCM token sent to backend after login/register');
      } else {
        print('⚠️ FCM token is null or empty');
      }
    } catch (e) {
      print('⚠️ Failed to send FCM token: $e');
      // Không throw error để không ảnh hưởng login/register flow
    }
  }

  /// Helper: Kiểm tra token còn hạn không
  Future<bool> isTokenValid() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        return false;
      }

      // Try to call an authenticated endpoint
      // If it returns 401, token is invalid
      try {
        await _apiClient.get('/api/auth/verify');
        return true;
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          return false;
        }

        return true;
      }
    } catch (e) {
      return false;
    }
  }

  /// Xóa toàn bộ dữ liệu auth khi cần reset
  Future<void> clearAllAuthData() async {
    try {
      await _secureStorage.delete(key: 'auth_token');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userId');
      await prefs.remove('userEmail');
      await prefs.remove('userName');
      await prefs.remove('userAvatar');
      await prefs.remove('userPhone');
      await prefs.remove('isLoggedIn');
    } catch (e) {
      // Silent fail
    }
  }

  /// Gửi email xác nhận
  /// POST /auth/send-email-verification
  /// Dùng sau khi đăng ký hoặc khi user muốn gửi lại email
  ///
  /// ⚠️ Requires authentication (token)
  Future<Map<String, dynamic>> sendEmailVerification() async {
    try {
      final response = await _apiClient.post('/auth/send-email-verification');

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          return {
            'success': true,
            'message': responseData['message'] ?? 'Email xác thực đã được gửi',
          };
        } else {
          return {
            'success': false,
            'error': responseData['message'] ?? 'Không thể gửi email',
          };
        }
      } else {
        return {
          'success': false,
          'error': 'Không thể gửi email xác thực',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Gửi email đặt lại mật khẩu
  /// POST /api/auth/reset-password
  Future<Map<String, dynamic>> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      // Validation
      if (email.isEmpty) {
        return {
          'success': false,
          'error': 'Email không được để trống',
        };
      }

      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'error': 'Email không hợp lệ',
        };
      }

      final response = await _apiClient.post(
        '/auth/reset-password',
        data: {
          'email': email,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          return {
            'success': true,
            'message': responseData['message'] ?? 'Email đã được gửi',
          };
        } else {
          return {
            'success': false,
            'error': responseData['error']?['message'] ?? 'Không thể gửi email',
          };
        }
      } else {
        return {
          'success': false,
          'error': 'Không thể gửi email đặt lại mật khẩu',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }

  /// Xác nhận đặt lại mật khẩu với token
  /// POST /api/auth/confirm-reset-password
  Future<Map<String, dynamic>> confirmResetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      // Validation
      if (token.isEmpty || newPassword.isEmpty) {
        return {
          'success': false,
          'error': 'Token và mật khẩu mới không được để trống',
        };
      }

      if (newPassword.length < 6) {
        return {
          'success': false,
          'error': 'Mật khẩu phải có ít nhất 6 ký tự',
        };
      }

      final response = await _apiClient.post(
        '/auth/confirm-reset-password',
        data: {
          'token': token,
          'new_password': newPassword,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          return {
            'success': true,
            'message': responseData['message'] ?? 'Mật khẩu đã được đặt lại',
          };
        } else {
          return {
            'success': false,
            'error': responseData['error']?['message'] ??
                'Không thể đặt lại mật khẩu',
          };
        }
      } else {
        return {
          'success': false,
          'error': 'Không thể đặt lại mật khẩu',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'error': _apiClient.handleError(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi không xác định: $e',
      };
    }
  }
}
