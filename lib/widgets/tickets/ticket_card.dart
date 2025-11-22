import 'package:flutter/material.dart';
import 'package:cinemaapp/utils/colors.dart';
import 'package:cinemaapp/models/ticket.dart';

class TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

  const TicketCard({
    super.key,
    required this.ticket,
    this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: ticket.isExpired ? [
            const Color(0xFF3A3A3A),
            const Color(0xFF2A2A2A),
          ] : [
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
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Movie/Event icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryYellow.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      ticket.type == 'movie' ? Icons.movie_outlined : Icons.event_outlined,
                      color: AppColors.primaryYellow,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ticket.isExpired ? Colors.grey : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getStatusColor().withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            ticket.statusDisplay,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _getStatusColor(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status indicator
                  Icon(
                    ticket.isExpired ? Icons.access_time : Icons.check_circle_outline,
                    color: ticket.isExpired ? Colors.grey : AppColors.primaryYellow,
                    size: 20,
                  ),
                ],
              ),
            ),
            
            // Ticket details
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(Icons.calendar_today, ticket.formattedDate),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.1),
                  ),
                  Expanded(
                    child: _buildDetailItem(Icons.access_time, ticket.time ?? 'TBA'),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(Icons.event_seat, ticket.seatsDisplay.isEmpty ? 'General' : ticket.seatsDisplay),
                  ),
                  Expanded(
                    child: _buildDetailItem(Icons.attach_money, ticket.formattedAmount),
                  ),
                ],
              ),
            ),
            
            // Venue info
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildDetailItem(Icons.location_on, ticket.venue),
            ),
            
            // Action button or status
            const SizedBox(height: 16),
            
            // Dashed divider
            Container(
              width: double.infinity,
              height: 1,
              child: CustomPaint(
                painter: DashedLinePainter(),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: (!ticket.isExpired && ticket.canCancel && onCancel != null)
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onCancel,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.red.withOpacity(0.7),
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              'Hủy vé',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Text(
                      ticket.statusDisplay,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ticket.isExpired ? Colors.grey : AppColors.primaryYellow,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: ticket.isExpired 
              ? Colors.grey 
              : AppColors.primaryYellow.withOpacity(0.8),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: ticket.isExpired 
                  ? Colors.grey 
                  : Colors.white,
            ),
          ),
        ),
      ],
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
