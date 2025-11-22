class Ticket {
  final String id;
  final String type; // "movie" or "event"
  final String bookingCode;
  final String title;
  final String? posterUrl;
  final String venue;
  final String? address;
  final String date; // ISO format: "2024-01-15"
  final String? time; // "19:30"
  final List<String> seats;
  final int totalTickets;
  final int totalAmount;
  final String bookingStatus;
  final String paymentStatus;
  final String bookedAt; // ISO format
  final bool canCancel;

  Ticket({
    required this.id,
    required this.type,
    required this.bookingCode,
    required this.title,
    this.posterUrl,
    required this.venue,
    this.address,
    required this.date,
    this.time,
    required this.seats,
    required this.totalTickets,
    required this.totalAmount,
    required this.bookingStatus,
    required this.paymentStatus,
    required this.bookedAt,
    required this.canCancel,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      type: json['type'],
      bookingCode: json['booking_code'],
      title: json['title'],
      posterUrl: json['poster_url'],
      venue: json['venue'],
      address: json['address'],
      date: json['date'],
      time: json['time'],
      seats: List<String>.from(json['seats'] ?? []),
      totalTickets: json['total_tickets'],
      totalAmount: json['total_amount'],
      bookingStatus: json['booking_status'],
      paymentStatus: json['payment_status'],
      bookedAt: json['booked_at'],
      canCancel: json['can_cancel'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'booking_code': bookingCode,
      'title': title,
      'poster_url': posterUrl,
      'venue': venue,
      'address': address,
      'date': date,
      'time': time,
      'seats': seats,
      'total_tickets': totalTickets,
      'total_amount': totalAmount,
      'booking_status': bookingStatus,
      'payment_status': paymentStatus,
      'booked_at': bookedAt,
      'can_cancel': canCancel,
    };
  }

  // Helper methods
  DateTime get dateTime {
    return DateTime.parse(date);
  }

  String get formattedDate {
    final dt = dateTime;
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String get formattedAmount {
    return '${totalAmount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} VNĐ';
  }

  String get seatsDisplay {
    if (seats.isEmpty) return '';
    return seats.join(', ');
  }

  String get statusDisplay {
    switch (bookingStatus) {
      case 'confirmed':
        return 'Đã xác nhận';
      case 'used':
        return 'Đã sử dụng';
      case 'cancelled':
        return 'Đã hủy';
      case 'pending_payment':
        return 'Chờ thanh toán';
      default:
        return bookingStatus;
    }
  }

  bool get isExpired {
    final now = DateTime.now();
    
    // If we have time, check exact datetime
    if (time != null && time!.isNotEmpty) {
      try {
        // Parse time (format: "HH:MM")
        final timeParts = time!.split(':');
        final hour = int.parse(timeParts[0]);
        final minute = timeParts.length > 1 ? int.parse(timeParts[1]) : 0;
        
        // Combine date and time
        final ticketDateTime = DateTime(
          dateTime.year,
          dateTime.month,
          dateTime.day,
          hour,
          minute,
        );
        
        return ticketDateTime.isBefore(now);
      } catch (e) {
        // If time parsing fails, fall back to date-only check
        return dateTime.isBefore(DateTime(now.year, now.month, now.day));
      }
    }
    
    // If no time, check if date is before today
    return dateTime.isBefore(DateTime(now.year, now.month, now.day));
  }
}
