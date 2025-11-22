// lib/models/booking_data.dart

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

class Cinema {
  final String id;
  final String name;
  final String address;
  final Map<String, List<String>> showtimesByDate;

  const Cinema({
    required this.id,
    required this.name,
    required this.address,
    required this.showtimesByDate,
  });

  List<String> get showtimes {
    if (showtimesByDate.isEmpty) return [];
    return showtimesByDate.values.first;
  }

  List<String> getShowtimesForDate(String date) {
    return showtimesByDate[date] ?? [];
  }
}

class BookingData {
  static const List<Cinema> cinemas = [
    Cinema(
      id: 'cinema-quoc-thanh',
      name: 'Cinema Quốc Thanh (TP.HCM)',
      address: '271 Nguyễn Trãi, Phường Nguyễn Cư Trinh, Quận 1, TP.HCM',
      showtimesByDate: {
        '03/10': [
          '08:00 - 2D',
          '12:30 - 2D Standard',
          '17:00 - 2D',
          '21:30 - 2D'
        ],
        '04/10': [
          '09:00 - 2D',
          '13:00 - 2D Standard',
          '18:00 - 2D',
          '22:00 - 2D'
        ],
        '05/10': [
          '10:00 - 2D',
          '14:00 - 2D',
          '19:00 - 2D Standard',
          '22:30 - 2D'
        ],
        '06/10': [
          '08:30 - 2D',
          '13:30 - 2D',
          '17:30 - 2D Standard',
          '21:00 - 2D'
        ],
        '07/10': [
          '09:30 - 2D',
          '14:30 - 2D Standard',
          '18:30 - 2D',
          '22:00 - 2D'
        ],
      },
    ),
    Cinema(
      id: 'cinema-hai-ba-trung',
      name: 'Cinema Hai Bà Trưng (TP.HCM)',
      address: '135 Hai Bà Trưng, Phường Bến Nghé, Quận 1, TP.HCM',
      showtimesByDate: {
        '03/10': ['08:00 - 2D', '13:30 - 3D IMAX', '16:45 - 2D', '20:00 - 3D'],
        '04/10': [
          '09:00 - 2D',
          '14:00 - 3D IMAX',
          '17:30 - 2D',
          '21:00 - 3D',
          '23:00 - 2D'
        ],
        '05/10': [
          '10:30 - 2D',
          '15:00 - 3D',
          '18:30 - 2D Standard',
          '22:00 - 2D'
        ],
        '06/10': ['08:30 - 2D', '13:00 - 3D IMAX', '16:30 - 2D', '20:30 - 3D'],
        '07/10': [
          '09:00 - 2D',
          '14:30 - 3D',
          '18:00 - 2D Standard',
          '21:30 - 2D'
        ],
      },
    ),
    Cinema(
      id: 'cinema-sinh-vien',
      name: 'Cinema Sinh Viên (TP.HCM)',
      address: '123 Võ Văn Tần, Phường 6, Quận 3, TP.HCM',
      showtimesByDate: {
        '03/10': [
          '09:00 - 2D',
          '14:15 - 2D Standard',
          '18:30 - 2D',
          '21:00 - 2D'
        ],
        '04/10': [
          '10:00 - 2D',
          '15:00 - 2D',
          '19:00 - 2D Standard',
          '22:00 - 2D'
        ],
        '05/10': [
          '11:00 - 2D',
          '16:00 - 2D Standard',
          '20:00 - 2D',
          '23:00 - 2D'
        ],
        '06/10': [
          '09:30 - 2D',
          '14:30 - 2D',
          '18:00 - 2D Standard',
          '21:30 - 2D'
        ],
        '07/10': [
          '10:30 - 2D',
          '15:30 - 2D Standard',
          '19:30 - 2D',
          '22:30 - 2D'
        ],
      },
    ),
    Cinema(
      id: 'cinema-da-lat',
      name: 'Cinema Đà Lạt (Lâm Đồng)',
      address: '7 Trần Phú, Phường 3, Thành phố Đà Lạt',
      showtimesByDate: {
        '03/10': ['11:00 - 2D', '16:00 - 2D', '20:30 - 2D Standard'],
        '04/10': ['12:00 - 2D', '17:00 - 2D Standard', '21:00 - 2D'],
        '05/10': ['13:00 - 2D', '18:00 - 2D', '22:00 - 2D Standard'],
        '06/10': ['11:30 - 2D', '16:30 - 2D', '20:00 - 2D'],
        '07/10': ['12:30 - 2D', '17:30 - 2D Standard', '21:30 - 2D'],
      },
    ),
    Cinema(
      id: 'cinema-lam-dong',
      name: 'Cinema Lâm Đồng (Đức Trọng)',
      address: 'Khu đô thị Đức Trọng, Lâm Đồng',
      showtimesByDate: {
        '03/10': [
          '09:30 - 2D',
          '14:00 - 2D',
          '18:45 - 2D Standard',
          '22:00 - 2D'
        ],
        '04/10': [
          '10:30 - 2D',
          '15:00 - 2D Standard',
          '19:30 - 2D',
          '23:00 - 2D'
        ],
        '05/10': ['11:30 - 2D', '16:00 - 2D', '20:30 - 2D', '22:30 - 2D'],
        '06/10': [
          '09:00 - 2D',
          '13:30 - 2D',
          '18:00 - 2D Standard',
          '21:30 - 2D'
        ],
        '07/10': [
          '10:00 - 2D',
          '14:30 - 2D',
          '19:00 - 2D Standard',
          '22:00 - 2D'
        ],
      },
    ),
    Cinema(
      id: 'cinema-my-tho',
      name: 'Cinema Mỹ Tho (Đồng Tháp)',
      address: '234 Nguyễn Trãi, Thành phố Mỹ Tho',
      showtimesByDate: {
        '03/10': [
          '08:30 - 2D',
          '13:00 - 2D',
          '17:30 - 2D Standard',
          '21:15 - 2D'
        ],
        '04/10': [
          '09:30 - 2D',
          '14:00 - 2D Standard',
          '18:30 - 2D',
          '22:00 - 2D'
        ],
        '05/10': ['10:30 - 2D', '15:00 - 2D', '19:30 - 2D', '23:00 - 2D'],
        '06/10': [
          '08:00 - 2D',
          '12:30 - 2D',
          '17:00 - 2D Standard',
          '20:30 - 2D'
        ],
        '07/10': [
          '09:00 - 2D',
          '13:30 - 2D',
          '18:00 - 2D Standard',
          '21:30 - 2D'
        ],
      },
    ),
    Cinema(
      id: 'cinema-soiiot',
      name: 'Cinema Soi Iot',
      address: '97 Man Thiện, Phường Hiệp Phú, Thủ Đức, TP.HCM',
      showtimesByDate: {
        '03/10': [
          '07:30 - 2D',
          '12:00 - 2D Standard',
          '17:20 - 2D',
          '21:30 - 2D'
        ],
        '04/10': [
          '08:30 - 2D',
          '13:00 - 2D',
          '18:00 - 2D Standard',
          '22:00 - 2D'
        ],
        '05/10': [
          '09:30 - 2D',
          '14:00 - 2D Standard',
          '19:00 - 2D',
          '23:00 - 2D'
        ],
        '06/10': [
          '07:00 - 2D',
          '11:30 - 2D',
          '16:30 - 2D Standard',
          '20:30 - 2D'
        ],
        '07/10': [
          '08:00 - 2D',
          '12:30 - 2D',
          '17:30 - 2D Standard',
          '21:30 - 2D'
        ],
      },
    ),
    Cinema(
      id: 'cinema-binh-duong',
      name: 'Cinema Bình Dương',
      address: 'AEON Mall Bình Dương Canary, Bình Dương',
      showtimesByDate: {
        '03/10': [
          '09:00 - 2D',
          '13:45 - 3D',
          '18:15 - 2D Standard',
          '21:45 - 2D'
        ],
        '04/10': ['10:00 - 2D', '14:30 - 3D', '19:00 - 2D', '22:30 - 2D'],
        '05/10': [
          '11:00 - 2D',
          '15:30 - 3D',
          '20:00 - 2D Standard',
          '23:00 - 2D'
        ],
        '06/10': ['09:30 - 2D', '14:00 - 3D', '18:30 - 2D', '21:30 - 2D'],
        '07/10': [
          '10:30 - 2D',
          '15:00 - 3D',
          '19:30 - 2D Standard',
          '22:00 - 2D'
        ],
      },
    ),
  ];

  static const List<ShowDate> dates = [
    ShowDate(date: '03/10', dayOfWeek: 'Thứ Sáu', isToday: true),
    ShowDate(date: '04/10', dayOfWeek: 'Thứ Bảy'),
    ShowDate(date: '05/10', dayOfWeek: 'Chủ Nhật'),
    ShowDate(date: '06/10', dayOfWeek: 'Thứ Hai'),
    ShowDate(date: '07/10', dayOfWeek: 'Thứ Ba'),
  ];

  // ĐÃ SỬA: Tên phim khớp với MovieData.nowShowingMovies
  static const List<String> movies = [
    "Thanh Gươm Diệt Quỷ: Vô Hạn Thành",
    "Shin Cậu Bé Bút Chì (LT): Nóng Bỏng Tay",
    "Mưa Đỏ",
    "Chị Đại Cuồng Sát",
    "Bảng Đảng Quái Kiệt",
    "Bẫy Hồi Sinh",
  ];

  static const Set<String> bookedSeats = {
    'D3',
    'D6',
    'E5',
    'E6',
    'F4',
    'F5',
    'F6',
    'G7',
  };

  static const List<String> seatRows = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I'
  ];

  static const int seatsPerRow = 9;

  // GETTERS
  static List<String> get cinemaList => cinemas.map((c) => c.name).toList();

  static List<String> get movieList => movies;

  static List<String> get dateList =>
      dates.map((d) => '${d.dayOfWeek}, ${d.date}').toList();

  static List<String> get slotList =>
      cinemas.isNotEmpty ? cinemas.first.showtimes : [];

  // HELPER METHODS
  static List<String> getShowtimesByCinemaNameAndDate(
    String cinemaName,
    String date,
  ) {
    try {
      final cinema = cinemas.firstWhere(
        (c) => c.name == cinemaName,
        orElse: () => cinemas.first,
      );
      return cinema.getShowtimesForDate(date);
    } catch (e) {
      return [];
    }
  }

  static List<String> getShowtimesByCinemaName(String cinemaName) {
    try {
      final cinema = cinemas.firstWhere(
        (c) => c.name == cinemaName,
        orElse: () => cinemas.first,
      );
      return cinema.showtimes;
    } catch (e) {
      return [];
    }
  }

  static Cinema? getCinemaByName(String name) {
    try {
      return cinemas.firstWhere((c) => c.name == name);
    } catch (e) {
      return null;
    }
  }

  static Cinema? getCinemaById(String id) {
    try {
      return cinemas.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
