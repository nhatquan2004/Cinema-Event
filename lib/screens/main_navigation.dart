import 'package:flutter/material.dart';
import 'package:cinemaapp/screens/home/home_screen.dart';
import 'package:cinemaapp/screens/notifications/notification_screen.dart';
import 'package:cinemaapp/screens/tickets/tickets_screen.dart';
import 'package:cinemaapp/screens/more/more_screen.dart';
import 'package:cinemaapp/utils/colors.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final _notificationScreenKey = GlobalKey<NotificationScreenState>();
  
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      NotificationScreen(key: _notificationScreenKey),
      const TicketsScreen(),
      const MoreScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1d29),
              Color(0xFF151824),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  index: 0,
                ),
                _buildNavItem(
                  icon: Icons.notifications_rounded,
                  label: 'Thông báo',
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.confirmation_number_rounded,
                  label: 'Vé',
                  index: 2,
                ),
                _buildNavItem(
                  icon: Icons.more_horiz_rounded,
                  label: 'Thêm',
                  index: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
        
        // Trigger refresh when switching to notifications tab
        if (index == 1) {
          _notificationScreenKey.currentState?.refreshNotifications();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryYellow.withOpacity(0.2),
                    AppColors.primaryYellow.withOpacity(0.1),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(16),
          border: isSelected 
              ? Border.all(
                  color: AppColors.primaryYellow.withOpacity(0.3),
                  width: 1,
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                transform: Matrix4.identity()
                  ..scale(isSelected ? 1.1 : 1.0),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: isSelected
                      ? BoxDecoration(
                          color: AppColors.primaryYellow.withOpacity(0.15),
                          shape: BoxShape.circle,
                        )
                      : null,
                  child: Center(
                    child: Icon(
                      icon,
                      color: isSelected ? AppColors.primaryYellow : Colors.white60,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                color: isSelected ? AppColors.primaryYellow : Colors.white60,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                letterSpacing: 0.3,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
