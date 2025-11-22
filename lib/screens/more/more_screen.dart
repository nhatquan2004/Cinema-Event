import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinemaapp/utils/colors.dart';
import 'package:cinemaapp/services/api_client.dart';
import 'profile_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  String _userName = 'User';
  String _userEmail = 'user@example.com';
  String? _userAvatar;
  double _userBalance = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    debugPrint('💰 Loading user info...');
    setState(() {
      _isLoading = true;
    });
    
    try {
      // ✅ Load from API instead of SharedPreferences
      final apiClient = ApiClient();
      debugPrint('💰 Calling /auth/users/me API...');
      final response = await apiClient.get('/auth/users/me');
      
      debugPrint('💰 Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        // Response data is directly the user object, not wrapped in 'user' key
        final userData = response.data;
        debugPrint('💰 User data: $userData');
        debugPrint('💰 Balance from API: ${userData['balance']}');
        
        setState(() {
          _userName = userData['displayName'] ?? userData['email'] ?? 'User';
          _userEmail = userData['email'] ?? 'user@example.com';
          _userAvatar = userData['photoURL'];
          // Convert balance to double safely
          final balanceValue = userData['balance'];
          if (balanceValue != null) {
            _userBalance = (balanceValue is int) 
                ? balanceValue.toDouble() 
                : (balanceValue as num).toDouble();
          } else {
            _userBalance = 0.0;
          }
          debugPrint('💰 Final balance: $_userBalance');
          _isLoading = false;
        });
      } else {
        debugPrint('💰 API failed with status: ${response.statusCode}');
        // Fallback to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        setState(() {
          _userName = prefs.getString('userName') ?? 'User';
          _userEmail = prefs.getString('userEmail') ?? 'user@example.com';
          _userBalance = 0.0;
          _isLoading = false;
        });
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error loading user info: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      // Fallback to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userName = prefs.getString('userName') ?? 'User';
        _userEmail = prefs.getString('userEmail') ?? 'user@example.com';
        _userBalance = 0.0;
        _isLoading = false;
      });
    }
  }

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
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Text(
                        'Thêm',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          // TODO: Navigate to settings
                        },
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),

                // User Profile Card
                _buildProfileCard(context),

                const SizedBox(height: 24),

                // Menu Items
                _buildMenuSection(
                  title: 'Tài khoản',
                  items: [
                    _MenuItem(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Ví của tôi',
                      subtitle: 'Nạp tiền, lịch sử giao dịch',
                      onTap: () {
                        Navigator.pushNamed(context, '/wallet');
                      },
                    ),
                    _MenuItem(
                      icon: Icons.card_giftcard_outlined,
                      title: 'Ưu đãi của tôi',
                      subtitle: 'Voucher, mã giảm giá',
                      onTap: () {
                        // TODO: Navigate to vouchers
                      },
                    ),
                    _MenuItem(
                      icon: Icons.loyalty_outlined,
                      title: 'Điểm thưởng',
                      subtitle: 'Tích điểm, đổi quà',
                      onTap: () {
                        // TODO: Navigate to rewards
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _buildMenuSection(
                  title: 'Dịch vụ',
                  items: [
                    _MenuItem(
                      icon: Icons.history_outlined,
                      title: 'Lịch sử đặt vé',
                      subtitle: 'Xem lại các vé đã đặt',
                      onTap: () {
                        // TODO: Navigate to booking history
                      },
                    ),
                    _MenuItem(
                      icon: Icons.favorite_outline,
                      title: 'Yêu thích',
                      subtitle: 'Phim, rạp yêu thích',
                      onTap: () {
                        // TODO: Navigate to favorites
                      },
                    ),
                    _MenuItem(
                      icon: Icons.notifications_outlined,
                      title: 'Thông báo',
                      subtitle: 'Cài đặt thông báo',
                      onTap: () {
                        // TODO: Navigate to notifications
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _buildMenuSection(
                  title: 'Hỗ trợ',
                  items: [
                    _MenuItem(
                      icon: Icons.help_outline,
                      title: 'Trợ giúp',
                      subtitle: 'Câu hỏi thường gặp',
                      onTap: () {
                        // TODO: Navigate to help
                      },
                    ),
                    _MenuItem(
                      icon: Icons.info_outline,
                      title: 'Về chúng tôi',
                      subtitle: 'Thông tin ứng dụng',
                      onTap: () {
                        // TODO: Navigate to about
                      },
                    ),
                    _MenuItem(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Chính sách & Điều khoản',
                      subtitle: 'Bảo mật và quyền riêng tư',
                      onTap: () {
                        // TODO: Navigate to privacy policy
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Logout Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildLogoutButton(context),
                ),

                const SizedBox(height: 32),

                // App Version
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProfileScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE53E3E),
                Color(0xFFDC2626),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE53E3E).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: _userAvatar != null && _userAvatar!.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          _userAvatar!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 32,
                            );
                          },
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 32,
                      ),
              ),
              const SizedBox(width: 16),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _userEmail,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Balance
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 80,
                              height: 20,
                              child: Center(
                                child: SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${_userBalance.toStringAsFixed(0)}đ',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),

              // Arrow Icon
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withOpacity(0.7),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSection({
    required String title,
    required List<_MenuItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.6),
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;

              return Column(
                children: [
                  _buildMenuItem(item),
                  if (!isLast)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: Colors.white.withOpacity(0.05),
                      indent: 68,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(_MenuItem item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryYellow.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                item.icon,
                color: AppColors.primaryYellow,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.3),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return InkWell(
      onTap: () async {
        // Show confirmation dialog
        final confirm = await showDialog<bool>(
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
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Hủy',
                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Đăng xuất',
                  style: TextStyle(color: Color(0xFFE53E3E)),
                ),
              ),
            ],
          ),
        );

        if (confirm == true && mounted) {
          // TODO: Call logout API
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();
          
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/auth');
          }
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE53E3E).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.logout,
              color: Color(0xFFE53E3E),
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'Đăng xuất',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFFE53E3E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}
