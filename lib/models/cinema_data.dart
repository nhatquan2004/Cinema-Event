class Cinema {
  final String id;
  final String name;
  final String address;
  final List<String> showtimes;
  final String type; // Standard, IMAX, 4DX, etc.

  const Cinema({
    required this.id,
    required this.name,
    required this.address,
    required this.showtimes,
    this.type = 'Standard',
  });
}

class ShowDate {
  final String date;
  final String dayOfWeek;
  final bool isToday;

  const ShowDate({
    required this.date,
    required this.dayOfWeek,
    this.isToday = false,
  });
}

class CinemaData {
  static List<ShowDate> getShowDates() {
    return const [
      ShowDate(date: '03/10', dayOfWeek: 'Thứ Sáu', isToday: true),
      ShowDate(date: '04/10', dayOfWeek: 'Thứ Bảy'),
      ShowDate(date: '05/10', dayOfWeek: 'Chủ Nhật'),
      ShowDate(date: '06/10', dayOfWeek: 'Thứ Hai'),
      ShowDate(date: '07/10', dayOfWeek: 'Thứ Ba'),
      ShowDate(date: '08/10', dayOfWeek: 'Thứ Tư'),
      ShowDate(date: '09/10', dayOfWeek: 'Thứ Năm'),
    ];
  }

  static List<Cinema> getCinemasForMovie(String movieName) {
    // Data mẫu - trong thực tế sẽ lấy từ API
    return const [
      Cinema(
        id: 'cinestar-satra',
        name: 'Cinestar Satra Quận 6 (TP.HCM)',
        address:
            'Tầng 6, TTTM Satra Võ Văn Kiệt, 1466 Võ Văn Kiệt, Phường 1, Quận 6, TP.HCM',
        showtimes: ['14:30', '16:30', '18:30', '20:30', '22:30'],
        type: 'Standard',
      ),
      Cinema(
        id: 'cinestar-quoc-thanh',
        name: 'Cinestar Quốc Thanh (TP.HCM)',
        address: '271 Nguyễn Trãi, Phường Nguyễn Cư Trinh, Quận 1, TP.HCM',
        showtimes: ['13:00', '15:15', '17:30', '19:45', '22:00'],
        type: 'Standard',
      ),
      Cinema(
        id: 'cinestar-hai-ba-trung',
        name: 'Cinestar Hai Bà Trưng (TP.HCM)',
        address: '135 Hai Bà Trưng, Phường Bến Nghé, Quận 1, TP.HCM',
        showtimes: ['14:00', '16:15', '18:30', '20:45', '23:00'],
        type: 'Standard',
      ),
    ];
  }
}

class SeatData {
  static const int rows = 9; // A-I
  static const int seatsPerRow = 9; // 1-9

  static List<String> getRowLabels() {
    return ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I'];
  }

  static String getSeatId(String row, int seatNumber) {
    return '$row$seatNumber';
  }

  // Ghế đã được đặt (mẫu)
  static Set<String> getBookedSeats() {
    return {
      'A3',
      'A4',
      'A7',
      'B2',
      'B5',
      'B8',
      'C1',
      'C6',
      'C9',
      'D3',
      'D4',
      'D5',
      'D6',
      'E7',
      'E8',
      'F2',
      'F3',
      'G5',
      'G6',
      'H1',
      'H9',
      'I4',
      'I5',
      'I6',
    };
  }

  // Ghế VIP (hàng D, E - giá đắt hơn)
  static Set<String> getVipSeats() {
    final vipSeats = <String>{};
    for (final row in ['D', 'E']) {
      for (int i = 1; i <= seatsPerRow; i++) {
        vipSeats.add('$row$i');
      }
    }
    return vipSeats;
  }

  static double getSeatPrice(String seatId) {
    if (getVipSeats().contains(seatId)) {
      return 120000; // VIP seat
    }
    return 85000; // Standard seat
  }
}
