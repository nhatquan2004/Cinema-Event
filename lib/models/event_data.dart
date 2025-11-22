// lib/models/event_data.dart
// Dữ liệu sự kiện mở rộng - 10 events

class EventData {
  // Danh sách hình ảnh sự kiện
  static const List<String> eventImages = [
    "https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?w=800",
    "https://images.unsplash.com/photo-1540039155733-5bb30b53aa14?w=800",
    "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800",
    "https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=800",
    "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800",
    "https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800",
    "https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800",
    "https://images.unsplash.com/photo-1429962714451-bb934ecdc4ec?w=800",
    "https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=800",
    "https://images.unsplash.com/photo-1506157786151-b8491531f063?w=800",
  ];

  // Dữ liệu chi tiết cho từng sự kiện
  static final List<Map<String, dynamic>> eventDetails = [
    {
      "id": "event_001",
      "title": "LULULOLA SHOW VŨ CÁT TƯỜNG | NGÀY NÀY, NGƯỜI CON GÁI NÀY",
      "image":
          "https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?w=800",
      "category": "Nhạc sống",
      "venue": "Lululola",
      "address":
          "Đậu đeo Prenn, Số 32/2 Đường 3/4, Phường 3, TP. Đà Lạt, Lâm Đồng",
      "eventDate": "18-10-2025",
      "eventTime": "17:30 - 19:30",
      "priceFrom": 560000,
      "description":
          "Show diễn âm nhạc đặc biệt của Vũ Cát Tường với những ca khúc hit và bản ballad tình cảm. Một đêm nhạc đầy cảm xúc tại Đà Lạt thơ mộng.",
      "artist": "Vũ Cát Tường",
      "duration": "2 giờ",
      "ticketTypes": [
        {"name": "VÉ THƯỜNG", "price": 560000, "available": 150},
        {"name": "VÉ VIP", "price": 850000, "available": 50},
        {"name": "VÉ SVIP", "price": 1200000, "available": 20},
      ],
      "notes": [
        "Vé đã bao gồm 1 nước uống",
        "Không hoàn tiền sau khi đã mua",
        "Vui lòng đến trước 30 phút",
      ],
      "isFeatured": true,
      "rating": 4.8,
    },
    {
      "id": "event_002",
      "title": "SOOBIN HOÀNG SƠN CONCERT 2025 - BLACKOUT",
      "image":
          "https://images.unsplash.com/photo-1540039155733-5bb30b53aa14?w=800",
      "category": "Concert",
      "venue": "Cung Văn Hóa Lao Động",
      "address": "186 Trần Phú, Phường 4, Quận 5, TP.HCM",
      "eventDate": "25-10-2025",
      "eventTime": "20:00 - 22:30",
      "priceFrom": 800000,
      "description":
          "Concert hoành tráng của Soobin Hoàng Sơn với hệ thống âm thanh ánh sáng đỉnh cao. Trải nghiệm những ca khúc hit đình đám và màn trình diễn bùng nổ.",
      "artist": "Soobin Hoàng Sơn",
      "duration": "2.5 giờ",
      "ticketTypes": [
        {"name": "VÉ THƯỜNG", "price": 800000, "available": 300},
        {"name": "VÉ VIP", "price": 1500000, "available": 100},
        {"name": "VÉ SVIP", "price": 2500000, "available": 30},
      ],
      "notes": [
        "Sự kiện dành cho người từ 12 tuổi trở lên",
        "Có bãi giữ xe miễn phí",
        "Không mang đồ uống có cồn vào venue",
      ],
      "isFeatured": true,
      "rating": 4.9,
    },
    {
      "id": "event_003",
      "title": "HÔN & HÀ RAP HAI - UNDERGROUND CYPHER",
      "image":
          "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800",
      "category": "Nhạc sống",
      "venue": "Nhà hát Lớn Hà Nội",
      "address": "Số 7 Tràng Tiền, Hoàn Kiếm, Hà Nội",
      "eventDate": "25-08-2025",
      "eventTime": "19:30 - 21:30",
      "priceFrom": 200000,
      "description":
          "Đêm nhạc rap với sự góp mặt của các rapper hàng đầu Việt Nam. Underground atmosphere với những bản rap đầy năng lượng và thông điệp ý nghĩa.",
      "artist": "Various Artists",
      "duration": "2 giờ",
      "ticketTypes": [
        {"name": "VÉ THƯỜNG", "price": 200000, "available": 300},
        {"name": "VÉ VIP", "price": 400000, "available": 100},
      ],
      "notes": [
        "Sự kiện 18+",
        "Không mang đồ uống từ bên ngoài vào",
        "Dress code: Streetwear style",
      ],
      "isFeatured": false,
      "rating": 4.5,
    },
    {
      "id": "event_004",
      "title": "TRẤN THÀNH - HÀI KỊCH ĐỘC THOẠI 2025",
      "image":
          "https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=800",
      "category": "Hài kịch",
      "venue": "Nhà hát Hòa Bình",
      "address": "240 Đường 3/2, Quận 10, TP.HCM",
      "eventDate": "05-11-2025",
      "eventTime": "20:00 - 22:00",
      "priceFrom": 500000,
      "description":
          "Đêm hài độc thoại đầy cảm xúc của Trấn Thành. Từ những câu chuyện đời thường đến những trải nghiệm nghệ thuật, tất cả được kể một cách chân thành và hài hước.",
      "artist": "Trấn Thành",
      "duration": "2 giờ",
      "ticketTypes": [
        {"name": "VÉ THƯỜNG", "price": 500000, "available": 200},
        {"name": "VÉ VIP", "price": 900000, "available": 80},
        {"name": "VÉ SVIP", "price": 1500000, "available": 20},
      ],
      "notes": [
        "Phù hợp cho người từ 16 tuổi trở lên",
        "Không quay phim, chụp ảnh trong suốt show",
        "Có phụ đề tiếng Anh",
      ],
      "isFeatured": true,
      "rating": 4.9,
    },
    {
      "id": "event_005",
      "title": "MỪNG HỘI ZANG - TRUNG TÂM TRIỂN LÃM GIẢNG VÕ",
      "image":
          "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800",
      "category": "Festival",
      "venue": "Trung tâm Triển lãm Giảng Võ",
      "address": "Đống Đa, Hà Nội",
      "eventDate": "17-10-2025",
      "eventTime": "09:00 - 18:00",
      "priceFrom": 150000,
      "description":
          "Lễ hội văn hóa - ẩm thực - âm nhạc quy mô lớn với hơn 100 gian hàng và nhiều hoạt động giải trí đa dạng cho cả gia đình.",
      "artist": "Ban tổ chức Zang Festival",
      "duration": "Cả ngày",
      "ticketTypes": [
        {"name": "VÉ ĐƠN", "price": 150000, "available": 1000},
        {"name": "VÉ GIA ĐÌNH (4 người)", "price": 500000, "available": 200},
        {"name": "VÉ VIP - ALL ACCESS", "price": 300000, "available": 100},
      ],
      "notes": [
        "Phù hợp cho cả gia đình",
        "Có khu vui chơi cho trẻ em",
        "Food court với hơn 50 món ăn",
      ],
      "isFeatured": false,
      "rating": 4.3,
    },
    {
      "id": "event_006",
      "title": "NHẠC KỊCH CÔ BÉ LỌ LEM - CINDERELLA THE MUSICAL",
      "image":
          "https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800",
      "category": "Nhạc kịch",
      "venue": "Nhà hát Thành Phố",
      "address": "7 Công Trường Lam Sơn, Quận 1, TP.HCM",
      "eventDate": "30-10-2025",
      "eventTime": "19:00 - 21:00",
      "priceFrom": 350000,
      "description":
          "Nhạc kịch cổ tích kinh điển Cô Bé Lọ Lem được dàn dựng hoành tráng với sân khấu 3D, trang phục lộng lẫy và dàn diễn viên tài năng.",
      "artist": "Đoàn Nghệ thuật Nhạc kịch HCM",
      "duration": "2 giờ",
      "ticketTypes": [
        {"name": "VÉ THƯỜNG", "price": 350000, "available": 250},
        {"name": "VÉ VIP", "price": 600000, "available": 100},
        {"name": "VÉ PLATINUM", "price": 900000, "available": 50},
      ],
      "notes": [
        "Phù hợp cho trẻ em từ 5 tuổi",
        "Có phụ đề song ngữ Việt - Anh",
        "Thời gian giữa giải lao: 15 phút",
      ],
      "isFeatured": true,
      "rating": 4.7,
    },
    {
      "id": "event_007",
      "title": "CHUNG KẾT VOLLEYBALL QUỐC GIA 2025",
      "image":
          "https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800",
      "category": "Thể thao",
      "venue": "Nhà thi đấu Phú Thọ",
      "address": "01 Lữ Gia, Phường 15, Quận 11, TP.HCM",
      "eventDate": "15-11-2025",
      "eventTime": "18:00 - 21:00",
      "priceFrom": 100000,
      "description":
          "Trận chung kết giải bóng chuyền quốc gia hấp dẫn. Đội tuyển Hà Nội vs TP.HCM - Cuộc đối đầu kinh điển của hai thế lực bóng chuyền Việt Nam.",
      "artist": "Liên đoàn Bóng chuyền VN",
      "duration": "3 giờ",
      "ticketTypes": [
        {"name": "VÉ THƯỜNG", "price": 100000, "available": 800},
        {"name": "VÉ VIP", "price": 200000, "available": 200},
        {"name": "VÉ HẠNG A", "price": 300000, "available": 50},
      ],
      "notes": [
        "Trẻ em dưới 1m miễn phí vé (không có ghế riêng)",
        "Có bán đồ ăn nhẹ tại venue",
        "Cổ vũ văn minh, không đốt pháo sáng",
      ],
      "isFeatured": false,
      "rating": 4.4,
    },
    {
      "id": "event_008",
      "title": "WORKSHOP NHIẾP ẢNH CHUYÊN NGHIỆP VỚI JIMMY TRAN",
      "image":
          "https://images.unsplash.com/photo-1429962714451-bb934ecdc4ec?w=800",
      "category": "Workshop",
      "venue": "The Coffee House Signature",
      "address": "350-352 Võ Văn Tần, Quận 3, TP.HCM",
      "eventDate": "28-10-2025",
      "eventTime": "14:00 - 17:00",
      "priceFrom": 450000,
      "description":
          "Workshop nhiếp ảnh chân dung và phong cảnh chuyên nghiệp. Học cách sử dụng ánh sáng tự nhiên, composition và post-processing từ nhiếp ảnh gia nổi tiếng Jimmy Tran.",
      "artist": "Jimmy Tran",
      "duration": "3 giờ",
      "ticketTypes": [
        {"name": "VÉ EARLY BIRD", "price": 450000, "available": 30},
        {"name": "VÉ REGULAR", "price": 550000, "available": 20},
      ],
      "notes": [
        "Mang theo máy ảnh của bạn",
        "Bao gồm coffee break",
        "Tặng tài liệu khóa học PDF",
        "Giới hạn 50 học viên",
      ],
      "isFeatured": false,
      "rating": 4.8,
    },
    {
      "id": "event_009",
      "title": "ĐÊM NHẠC JAZZ & BLUES - SMOOTH EVENING",
      "image":
          "https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=800",
      "category": "Nhạc sống",
      "venue": "Sax N Art Jazz Club",
      "address": "28 Lê Lợi, Quận 1, TP.HCM",
      "eventDate": "22-10-2025",
      "eventTime": "20:30 - 23:00",
      "priceFrom": 400000,
      "description":
          "Một đêm nhạc jazz và blues đầy mê hoặc với những giai điệu êm dịu và không khí lãng mạn. Thưởng thức cocktail đặc biệt trong không gian sang trọng.",
      "artist": "Trần Mạnh Tuấn Quartet",
      "duration": "2.5 giờ",
      "ticketTypes": [
        {"name": "VÉ BÀN ĐƠN", "price": 400000, "available": 40},
        {"name": "VÉ BÀN ĐÔI", "price": 750000, "available": 15},
        {"name": "VÉ BÀN VIP (4 người)", "price": 1400000, "available": 8},
      ],
      "notes": [
        "Dress code: Smart casual",
        "Chỉ phục vụ người trên 18 tuổi",
        "Vé đã bao gồm 1 welcome drink",
        "Đặt bàn trước để có vị trí đẹp",
      ],
      "isFeatured": true,
      "rating": 4.9,
    },
    {
      "id": "event_010",
      "title": "HOA HẬU HOÀN VŨ VIỆT NAM 2025 - CHUNG KẾT",
      "image":
          "https://images.unsplash.com/photo-1506157786151-b8491531f063?w=800",
      "category": "Sự kiện đặc biệt",
      "venue": "Cung Thể thao Quần Ngựa",
      "address": "Võ Văn Tần, Quận 3, TP.HCM",
      "eventDate": "08-12-2025",
      "eventTime": "19:30 - 23:00",
      "priceFrom": 1000000,
      "description":
          "Đêm chung kết hoành tráng của cuộc thi Hoa hậu Hoàn vũ Việt Nam 2025. Chứng kiến khoảnh khắc đăng quang của tân Hoa hậu cùng những màn trình diễn đỉnh cao.",
      "artist": "Ban tổ chức Miss Universe Vietnam",
      "duration": "3.5 giờ",
      "ticketTypes": [
        {"name": "VÉ THƯỜNG", "price": 1000000, "available": 500},
        {"name": "VÉ VIP", "price": 2000000, "available": 200},
        {"name": "VÉ SVIP", "price": 3500000, "available": 50},
        {"name": "VÉ DIAMOND", "price": 5000000, "available": 20},
      ],
      "notes": [
        "Dress code: Formal/Semi-formal",
        "Không mang túi xách lớn",
        "Check-in mở cửa từ 17:30",
        "Nghiêm cấm quay lén, chụp ảnh trái phép",
      ],
      "isFeatured": true,
      "rating": 4.7,
    },
  ];

  // Lấy chi tiết sự kiện theo index
  static Map<String, dynamic> getEventByIndex(int index) {
    if (index >= 0 && index < eventDetails.length) {
      return eventDetails[index];
    }
    return eventDetails[0]; // Fallback
  }

  // Lấy sự kiện theo ID
  static Map<String, dynamic>? getEventById(String id) {
    try {
      return eventDetails.firstWhere((event) => event['id'] == id);
    } catch (e) {
      return null;
    }
  }

  // Lấy sự kiện nổi bật
  static List<Map<String, dynamic>> getFeaturedEvents() {
    return eventDetails.where((event) => event['isFeatured'] == true).toList();
  }

  // Lọc sự kiện theo thể loại
  static List<Map<String, dynamic>> getEventsByCategory(String category) {
    if (category == 'Tất cả') {
      return eventDetails;
    }
    return eventDetails
        .where((event) => event['category'] == category)
        .toList();
  }

  // Tìm kiếm sự kiện
  static List<Map<String, dynamic>> searchEvents(String query) {
    if (query.isEmpty) return eventDetails;

    final lowerQuery = query.toLowerCase();
    return eventDetails.where((event) {
      final title = (event['title'] as String).toLowerCase();
      final venue = (event['venue'] as String).toLowerCase();
      final artist = (event['artist'] as String).toLowerCase();

      return title.contains(lowerQuery) ||
          venue.contains(lowerQuery) ||
          artist.contains(lowerQuery);
    }).toList();
  }

  // Danh sách thể loại
  static List<String> getCategories() {
    return [
      'Tất cả',
      'Nhạc sống',
      'Concert',
      'Nhạc kịch',
      'Hài kịch',
      'Thể thao',
      'Workshop',
      'Festival',
      'Sự kiện đặc biệt',
    ];
  }

  // Format giá tiền
  static String formatPrice(int price) {
    return '${price.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )} đ';
  }

  // Parse ngày từ string "18-10-2025" sang DateTime
  static DateTime? parseDate(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]), // year
          int.parse(parts[1]), // month
          int.parse(parts[0]), // day
        );
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  // Format ngày hiển thị "18 Tháng 10, 2025"
  static String formatDisplayDate(String dateStr) {
    final date = parseDate(dateStr);
    if (date == null) return dateStr;

    const months = [
      '',
      'Tháng 1',
      'Tháng 2',
      'Tháng 3',
      'Tháng 4',
      'Tháng 5',
      'Tháng 6',
      'Tháng 7',
      'Tháng 8',
      'Tháng 9',
      'Tháng 10',
      'Tháng 11',
      'Tháng 12'
    ];

    return '${date.day} ${months[date.month]}, ${date.year}';
  }

  // Lấy sự kiện sắp diễn ra (sorted by date)
  static List<Map<String, dynamic>> getUpcomingEvents() {
    final now = DateTime.now();
    final upcoming = eventDetails.where((event) {
      final eventDate = parseDate(event['eventDate']);
      return eventDate != null && eventDate.isAfter(now);
    }).toList();

    upcoming.sort((a, b) {
      final dateA = parseDate(a['eventDate']);
      final dateB = parseDate(b['eventDate']);
      if (dateA == null || dateB == null) return 0;
      return dateA.compareTo(dateB);
    });

    return upcoming;
  }

  // Lấy sự kiện theo tháng
  static List<Map<String, dynamic>> getEventsByMonth(int month, int year) {
    return eventDetails.where((event) {
      final eventDate = parseDate(event['eventDate']);
      return eventDate != null &&
          eventDate.month == month &&
          eventDate.year == year;
    }).toList();
  }

  // Kiểm tra vé còn không
  static bool hasAvailableTickets(Map<String, dynamic> event) {
    final ticketTypes = event['ticketTypes'] as List;
    return ticketTypes.any((ticket) => (ticket['available'] as int) > 0);
  }

  // Tính tổng số vé còn lại
  static int getTotalAvailableTickets(Map<String, dynamic> event) {
    final ticketTypes = event['ticketTypes'] as List;
    return ticketTypes.fold(
        0, (sum, ticket) => sum + (ticket['available'] as int));
  }
}
