import 'package:flutter/material.dart';
import 'package:cinemaapp/utils/colors.dart';
import 'package:cinemaapp/models/ticket.dart';

class TicketCardCompact extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

  const TicketCardCompact({
    super.key,
    required this.ticket,
    this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: ticket.isExpired
                ? [
                    const Color(0xFF3A3A3A),
                    const Color(0xFF2A2A2A),
                  ]
                : [
                    const Color(0xFF2A2D3A),
                    const Color(0xFF1F2229),
                  ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ticket.isExpired
                ? Colors.grey.withOpacity(0.3)
                : AppColors.primaryYellow.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header: Icon + Title + Status
                Row(
                  children: [
                    // Movie/Event icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryYellow.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        ticket.type == 'movie'
                            ? Icons.movie_outlined
                            : Icons.event_outlined,
                        color: AppColors.primaryYellow,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title + Status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color:
                                  ticket.isExpired ? Colors.grey : Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor().withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              ticket.statusDisplay,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _getStatusColor(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Status indicator icon
                    Icon(
                      ticket.isExpired
                          ? Icons.access_time
                          : Icons.check_circle_outline,
                      color: ticket.isExpired
                          ? Colors.grey
                          : AppColors.primaryYellow,
                      size: 24,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Date and Time
                Row(
                  children: [
                    // Date
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: ticket.isExpired
                                ? Colors.grey
                                : AppColors.primaryYellow.withOpacity(0.8),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ticket.formattedDate,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color:
                                  ticket.isExpired ? Colors.grey : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Time
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: ticket.isExpired
                                ? Colors.grey
                                : AppColors.primaryYellow.withOpacity(0.8),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ticket.time ?? 'TBA',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color:
                                  ticket.isExpired ? Colors.grey : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Action buttons - always show for current tickets
                const SizedBox(height: 16),
                
                // Dashed divider
                SizedBox(
                  width: double.infinity,
                  height: 1,
                  child: CustomPaint(
                    painter: DashedLinePainter(),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    // View detail button - always show
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onTap,
                        icon: const Icon(
                          Icons.info_outline,
                          size: 18,
                        ),
                        label: const Text(
                          'Xem chi tiết',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue.shade400,
                          side: BorderSide(
                            color: Colors.blue.shade400.withOpacity(0.7),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    
                    // Cancel button - show if canCancel
                    if (onCancel != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onCancel,
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                          ),
                          label: const Text(
                            'Hủy vé',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: BorderSide(
                              color: Colors.red.withOpacity(0.7),
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (ticket.isExpired) return Colors.grey;

    switch (ticket.bookingStatus.toLowerCase()) {
      case 'confirmed':
        return Colors.green.shade400;
      case 'used':
        return Colors.blue.shade400;
      case 'cancelled':
        return Colors.red.shade400;
      default:
        return AppColors.primaryYellow;
    }
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
