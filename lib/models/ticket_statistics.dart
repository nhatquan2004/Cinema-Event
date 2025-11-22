class TicketStatistics {
  final int totalSpent;
  final int totalBookings;
  final int totalTickets;
  final String period;
  final int? month;
  final int? year;
  final String periodDisplay;

  TicketStatistics({
    required this.totalSpent,
    required this.totalBookings,
    required this.totalTickets,
    required this.period,
    this.month,
    this.year,
    required this.periodDisplay,
  });

  factory TicketStatistics.fromJson(Map<String, dynamic> json) {
    return TicketStatistics(
      totalSpent: json['total_spent'],
      totalBookings: json['total_bookings'],
      totalTickets: json['total_tickets'],
      period: json['period'],
      month: json['month'],
      year: json['year'],
      periodDisplay: json['period_display'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_spent': totalSpent,
      'total_bookings': totalBookings,
      'total_tickets': totalTickets,
      'period': period,
      'month': month,
      'year': year,
      'period_display': periodDisplay,
    };
  }

  String get formattedTotalSpent {
    return '${totalSpent.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} VNĐ';
  }
}
