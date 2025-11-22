import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF14162C),
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 8),
      child: Column(
        children: [
          const Divider(color: Color(0xFF22245A), thickness: 2),
          const SizedBox(height: 8),
          _buildCopyrightInfo(),
          const SizedBox(height: 5),
          _buildContactInfo(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildCopyrightInfo() {
    return Row(
      children: [
        const Icon(Icons.info_outline, color: Colors.amberAccent, size: 18),
        const SizedBox(width: 7),
        Text(
          '© ${DateTime.now().year} App Quân Sói • cinema booking ticket',
          style: const TextStyle(color: Colors.white60),
        ),
      ],
    );
  }

  Widget _buildContactInfo() {
    return const Text(
      "Tổng đài hỗ trợ: 1900 6017 "
      "• Địa chỉ: ptit, Số 97 man thiện, Thủ Đức, TP.HCM",
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.white38),
    );
  }
}
