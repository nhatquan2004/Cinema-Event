// lib/widgets/auth/login_form.dart

import 'package:flutter/material.dart';

import '../../screens/auth/forgot_password_screen.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../utils/colors.dart';
import '../../utils/strings.dart';
import '../../utils/validators.dart';
import '../common/custom_text_field.dart';
import '../common/gradient_button.dart';
import '../common/social_button.dart';

typedef AuthSuccessCallback = void Function();

class LoginForm extends StatefulWidget {
  final AuthSuccessCallback onSuccess;
  final Function(String)? onError;

  const LoginForm({Key? key, required this.onSuccess, this.onError})
      : super(key: key);

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late AuthService _authService;
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(apiClient: ApiClient());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      if (result['success']) {
        _showSnackBar('✅ Đăng nhập thành công!');
        widget.onSuccess();
      } else {
        // Check if email not verified
        if (result['emailNotVerified'] == true) {
          final userEmail = result['userEmail'] ?? _emailController.text.trim();
          await _showEmailNotVerifiedDialog(userEmail);
        } else {
          final errorMessage = result['error'] ?? 'Đăng nhập thất bại';
          _showSnackBar(errorMessage);
          widget.onError?.call(errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        final errorMessage = 'Lỗi: ${e.toString()}';
        _showSnackBar(errorMessage);
        widget.onError?.call(errorMessage);
      }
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 30),
            CustomTextField(
              controller: _emailController,
              label: AppStrings.email,
              hint: AppStrings.emailHint,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.validateEmail,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              controller: _passwordController,
              label: AppStrings.password,
              hint: AppStrings.passwordHint,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              isPasswordVisible: _isPasswordVisible,
              onPasswordToggle: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
              validator: Validators.validatePassword,
            ),
            const SizedBox(height: 15),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ForgotPasswordScreen(),
                    ),
                  );
                },
                child: Text(
                  AppStrings.forgotPassword,
                  style: TextStyle(color: AppColors.primary, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 30),
            GradientButton(
              text: AppStrings.login,
              onPressed: _handleLogin,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(child: Divider(color: AppColors.border)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    AppStrings.or,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                Expanded(child: Divider(color: AppColors.border)),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: SocialButton(
                    icon: Icons.g_mobiledata,
                    text: AppStrings.loginWithGoogle,
                    onPressed: () =>
                        _showSnackBar(AppStrings.googleLoginMessage),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SocialButton(
                    icon: Icons.facebook,
                    text: AppStrings.loginWithFacebook,
                    onPressed: () =>
                        _showSnackBar(AppStrings.facebookLoginMessage),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.contains('✅')
            ? const Color(0xFF4CAF50)
            : const Color(0xFFFF6B6B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _showEmailNotVerifiedDialog(String email) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Email Chưa Xác Nhận',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tài khoản của bạn chưa được xác nhận.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Vui lòng kiểm tra email:',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                email,
                style: const TextStyle(
                  color: Color(0xFFE53E3E),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade300,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Click vào link trong email để xác nhận tài khoản',
                        style: TextStyle(
                          color: Colors.blue.shade300,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Đóng',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                // Resend verification email
                setState(() {
                  _isLoading = true;
                });
                try {
                  final result = await _authService.sendEmailVerification();
                  if (mounted) {
                    if (result['success']) {
                      _showSnackBar('✅ Email xác nhận đã được gửi lại');
                    } else {
                      _showSnackBar('❌ ${result['error']}');
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    _showSnackBar('❌ Không thể gửi email');
                  }
                } finally {
                  if (mounted) {
                    setState(() {
                      _isLoading = false;
                    });
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE53E3E), Color(0xFFDC2626)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Gửi lại Email',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
