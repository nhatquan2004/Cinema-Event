import 'package:flutter/material.dart';
import 'package:cinemaapp/utils/colors.dart';
import 'package:cinemaapp/models/ticket.dart';
import 'package:cinemaapp/services/ticket_service.dart';
import 'package:cinemaapp/services/api_client.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketDetailScreen extends StatefulWidget {
  final Ticket ticket;

  const TicketDetailScreen({
    super.key,
    required this.ticket,
  });

  static const String routeName = '/ticket-detail';

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  late TicketService _ticketService;

  @override
  void initState() {
    super.initState();
    _ticketService = TicketService(apiClient: ApiClient());
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    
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
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Chi tiết vé',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ticket card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF2A2D3A),
                              Color(0xFF1F2229),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryYellow.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              ticket.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            
                            // Booking code
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryYellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Mã đặt: ${ticket.bookingCode}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryYellow,
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Details
                            _buildDetailRow(Icons.calendar_today, 'Ngày', ticket.formattedDate),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.access_time, 'Giờ', ticket.time ?? 'TBA'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.location_on, 'Rạp', ticket.venue),
                            if (ticket.address != null && ticket.address!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.only(left: 32),
                                child: Text(
                                  ticket.address!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.event_seat, 'Ghế', ticket.seatsDisplay.isEmpty ? 'General' : ticket.seatsDisplay),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.confirmation_number, 'Số vé', '${ticket.totalTickets}'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.attach_money, 'Tổng tiền', ticket.formattedAmount),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // QR Code
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            // Real QR Code
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              child: QrImageView(
                                data: ticket.bookingCode,
                                version: QrVersions.auto,
                                size: 200,
                                backgroundColor: Colors.white,
                                errorCorrectionLevel: QrErrorCorrectLevel.H,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              ticket.bookingCode,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Quét mã này tại cổng vào',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Status
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getStatusColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getStatusColor().withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _getStatusIcon(),
                              color: _getStatusColor(),
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              ticket.statusDisplay,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _getStatusColor(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Cancel button
                      if (ticket.canCancel && !ticket.isExpired) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showCancelDialog(context),
                            icon: const Icon(Icons.close, size: 20),
                            label: const Text(
                              'Hủy vé',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red, width: 2),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.primaryYellow.withOpacity(0.8),
        ),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    if (widget.ticket.isExpired) return Colors.grey;
    
    switch (widget.ticket.bookingStatus.toLowerCase()) {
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

  IconData _getStatusIcon() {
    if (widget.ticket.isExpired) return Icons.access_time;
    
    switch (widget.ticket.bookingStatus.toLowerCase()) {
      case 'confirmed':
        return Icons.check_circle;
      case 'used':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  Future<void> _showCancelDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2D3A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Hủy vé',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Bạn có chắc chắn muốn hủy vé "${widget.ticket.title}"?\n\nSố tiền sẽ được hoàn lại vào tài khoản của bạn.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Không',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hủy vé',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _handleCancelTicket();
    }
  }

  Future<void> _handleCancelTicket() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryYellow),
        ),
      );

      await _ticketService.cancelTicket(widget.ticket.id, widget.ticket.type);

      if (!mounted) return;
      
      Navigator.pop(context); // Close loading dialog
      Navigator.pop(context, true); // Return to tickets screen with success
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã hủy vé thành công'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      Navigator.pop(context); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi hủy vé: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
