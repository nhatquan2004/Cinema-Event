import 'package:flutter/material.dart';

import '../../utils/colors.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.headerBackground,
      padding: const EdgeInsets.only(top: 20, left: 14, right: 14, bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopRow(),
          const SizedBox(height: 14),
          _buildSearchBar(),
        ],
      ),
    );
  }

  Widget _buildTopRow() {
    return Row(
      children: [
        _buildLogo(),
        const SizedBox(width: 8),
        _buildAppTitle(),
        const Spacer(),
        _buildBookNowButton(),
        const SizedBox(width: 10),
        _buildLoginButton(),
      ],
    );
  }

  Widget _buildLogo() {
    return Image.network(
      "https://cinestar.com.vn/catalog/view/theme/default/images/cinestar-logo.png",
      height: 36,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const SizedBox(
        width: 36,
        height: 36,
        child: Icon(Icons.movie_creation_rounded, color: Colors.red, size: 28),
      ),
    );
  }

  Widget _buildAppTitle() {
    return Text(
      "QUÂN SÓI",
      style: TextStyle(
        color: Colors.red,
        fontWeight: FontWeight.bold,
        fontSize: 19,
        letterSpacing: 2.5,
        shadows: [
          Shadow(
            blurRadius: 4,
            color: Colors.black.withOpacity(.13),
            offset: const Offset(0.5, 1.2),
          ),
        ],
      ),
    );
  }

  Widget _buildBookNowButton() {
    return ElevatedButton.icon(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryYellow,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      icon: const Icon(Icons.event_seat, size: 18),
      label: const Text("ĐẶT VÉ NGAY"),
    );
  }

  Widget _buildLoginButton() {
    return IconButton(
      icon: const Icon(Icons.person_outline, color: Colors.white),
      tooltip: 'Đăng nhập',
      onPressed: () {},
    );
  }

  Widget _buildSearchBar() {
    return Center(
      child: Container(
        width: 450,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 18),
            Expanded(
              child: TextField(
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Tìm phim, rạp",
                  hintStyle: TextStyle(
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                  isDense: true,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.search, size: 22, color: Colors.white54),
              onPressed: () {},
              splashRadius: 20,
            ),
          ],
        ),
      ),
    );
  }
}
