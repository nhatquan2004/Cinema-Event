import 'package:cinemaapp/models/user_model.dart';
import 'package:cinemaapp/screens/more/edit_profile_screen.dart';
import 'package:cinemaapp/services/api_client.dart';
import 'package:cinemaapp/services/user_service.dart';
import 'package:cinemaapp/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:cinemaapp/screens/more/change_password_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  static const routeName = '/profile';

  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoggingOut = false;
  bool _isLoading = true;
  String? _errorMessage;
  User? _user;

  late final UserService _userService;

  @override
  void initState() {
    super.initState();
    _userService = UserService(apiClient: ApiClient());
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _userService.getUserProfile();
      if (!mounted) return;
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _navigateToEditProfile() async {
    if (_user == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: _user!),
      ),
    );

    if (result == true) {
      _loadUserProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tài Khoản Của Tôi'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          if (_user != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: _navigateToEditProfile,
              tooltip: 'Chỉnh sửa',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadUserProfile, child: const Text('Thử lại')),
          ],
        ),
      );
    }

    if (_user == null) {
      return const Center(child: Text('Không có dữ liệu người dùng.'));
    }

    return RefreshIndicator(
      onRefresh: _loadUserProfile,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildAvatar(),
            const SizedBox(height: 16),
            _buildUserInfo(),
            const SizedBox(height: 32),
            _buildSectionTitle('Thông tin cá nhân'),
            _buildInfoCard(),
            const SizedBox(height: 32),
            _buildSectionTitle('Cài đặt tài khoản'),
            _buildActionCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final photoUrl = _user!.photoURL;
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                ? NetworkImage(photoUrl)
                : null,
            backgroundColor: AppColors.cardBackground,
            child: (photoUrl == null || photoUrl.isEmpty)
                ? const Icon(Icons.person, size: 50, color: AppColors.textSecondary)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _navigateToEditProfile,
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  border: Border.all(width: 2, color: AppColors.background),
                ),
                child: const Icon(
                  Icons.edit,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    return Column(
      children: [
        Text(
          _user!.displayName ?? 'Chưa cập nhật',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _user!.email,
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: AppColors.primary.withOpacity(0.8),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 0,
      color: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          _buildInfoTile(Icons.person_outline, 'Họ và tên', _user!.displayName),
          _buildInfoTile(Icons.cake_outlined, 'Ngày sinh', _user!.dateOfBirth),
          _buildInfoTile(Icons.flag_outlined, 'Quốc tịch', _user!.nationality),
          _buildInfoTile(Icons.phone_outlined, 'Số điện thoại', _user!.phoneNumber),
          _buildInfoTile(Icons.credit_card_outlined, 'Số CCCD', _user!.citizenId),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String? value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
      subtitle: Text(
        value != null && value.isNotEmpty ? value : 'Chưa cập nhật',
        style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildActionCard() {
    return Card(
      elevation: 0,
      color: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
            title: const Text('Đổi mật khẩu',
                style: TextStyle(color: AppColors.textPrimary)),
            trailing: const Icon(Icons.arrow_forward_ios,
                size: 16, color: AppColors.textSecondary),
            onTap: () {
              Navigator.pushNamed(context, ChangePasswordScreen.routeName);
            },
          ),
          Divider(height: 1, color: AppColors.border.withOpacity(0.5)),
          ListTile(
            leading: _isLoggingOut 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.redAccent)) 
                : const Icon(Icons.logout, color: Colors.redAccent),
            title: Text(_isLoggingOut ? 'Đang đăng xuất...' : 'Đăng xuất', style: const TextStyle(color: Colors.redAccent)),
            onTap: _isLoggingOut ? null : () => _handleLogout(),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;

    print('🔴 Logout button tapped');

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Đăng xuất',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              print('🔴 Cancel button tapped');
              Navigator.pop(context, false);
            },
            child: Text(
              'Hủy',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ),
          TextButton(
            onPressed: () {
              print('🔴 Confirm logout tapped');
              Navigator.pop(context, true);
            },
            child: const Text(
              'Đăng xuất',
              style: TextStyle(color: Color(0xFFE53E3E)),
            ),
          ),
        ],
      ),
    ) ?? false;

    print('🔴 Dialog result: $shouldLogout');

    if (shouldLogout != true) return;

    setState(() => _isLoggingOut = true);

    try {
      print('🔴 Clearing auth data...');
      const storage = FlutterSecureStorage();
      await storage.delete(key: 'auth_token');
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      print('🔴 Navigating to /auth...');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/auth');
      }
    } catch (e) {
      print('🔴 Logout error: $e');
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }
}
