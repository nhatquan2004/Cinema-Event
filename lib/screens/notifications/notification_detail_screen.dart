import 'package:flutter/material.dart';

import '../../utils/colors.dart';

class NotificationDetailScreen extends StatelessWidget {
  static const routeName = '/notification-detail';

  final Map<String, dynamic> notification;

  const NotificationDetailScreen({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    
    // ✅ Get thumbnail URL from notification or link_data
    String? thumbnailUrl = notification['thumbnailUrl'];
    
    // Debug log
    debugPrint('📸 Notification Detail - Looking for poster');
    debugPrint('   thumbnailUrl direct: $thumbnailUrl');
    debugPrint('   link_data exists: ${notification['link_data'] != null}');
    
    if ((thumbnailUrl == null || thumbnailUrl.isEmpty) && notification['link_data'] != null) {
      final linkData = notification['link_data'];
      debugPrint('   link_data type: ${linkData.runtimeType}');
      
      if (linkData is Map) {
        thumbnailUrl = linkData['thumbnail_url'];
        debugPrint('   thumbnail_url from link_data: $thumbnailUrl');
      }
    }
    
    debugPrint('   Final thumbnailUrl: $thumbnailUrl');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400.0,
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.background,
                padding: const EdgeInsets.only(top: kToolbarHeight, bottom: 20),
                alignment: Alignment.center,
                child: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                    ? Image.network(
                        thumbnailUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.image_not_supported_outlined,
                            size: 50,
                            color: Colors.white54,
                          );
                        },
                      )
                    : const Icon(
                        Icons.notifications_outlined,
                        size: 80,
                        color: Colors.white54,
                      ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification['title'] ?? 'Không có tiêu đề',
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: AppColors.textSecondary,
                        size: 18, // Tăng kích thước icon
                      ),
                      const SizedBox(width: 8),
                      Text(
                        notification['time'] ?? '',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16), // Tăng kích thước font
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Divider(color: AppColors.border.withOpacity(0.5)),
                  const SizedBox(height: 24),
                  Text(
                    notification['full_body'] ??
                        notification['body'] ??
                        'Không có nội dung.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary.withOpacity(0.9),
                      fontSize: 16,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
