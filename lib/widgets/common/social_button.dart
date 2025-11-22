import 'package:flutter/material.dart';

import '../../utils/colors.dart';

class SocialButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onPressed;
  final double height;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;

  const SocialButton({
    Key? key,
    required this.icon,
    required this.text,
    required this.onPressed,
    this.height = 50,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor ?? AppColors.textPrimary, size: 24),
              SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom icons for better social login appearance
class SocialIcons {
  static const IconData google = Icons.g_mobiledata;
  static const IconData facebook = Icons.facebook;
  static const IconData apple = Icons.apple;
  static const IconData twitter = Icons.alternate_email;
}
