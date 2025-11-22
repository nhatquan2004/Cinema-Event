class AppStrings {
  // App Info
  static const String appName = 'CinemaBooking';
  static const String appTagline = 'Đặt vé xem phim nhanh chóng & tiện lợi';

  // Auth Screen
  static const String login = 'Đăng Nhập';
  static const String register = 'Đăng Ký';
  static const String forgotPassword = 'Quên mật khẩu?';
  static const String or = 'Hoặc';

  // Form Labels
  static const String email = 'Email';
  static const String password = 'Mật khẩu';
  static const String confirmPassword = 'Xác nhận mật khẩu';
  static const String fullName = 'Họ và tên';

  // Form Hints
  static const String emailHint = 'Nhập email của bạn';
  static const String passwordHint = 'Nhập mật khẩu';
  static const String confirmPasswordHint = 'Nhập lại mật khẩu';
  static const String createPasswordHint = 'Tạo mật khẩu mới';
  static const String fullNameHint = 'Nhập họ và tên';

  // Validation Messages
  static const String emailRequired = 'Vui lòng nhập email';
  static const String emailInvalid = 'Email không hợp lệ';
  static const String passwordRequired = 'Vui lòng nhập mật khẩu';
  static const String passwordMinLength = 'Mật khẩu phải có ít nhất 6 ký tự';
  static const String confirmPasswordRequired = 'Vui lòng xác nhận mật khẩu';
  static const String passwordMismatch = 'Mật khẩu xác nhận không khớp';
  static const String fullNameRequired = 'Vui lòng nhập họ và tên';
  static const String fullNameMinLength = 'Họ tên phải có ít nhất 2 ký tự';

  // Auth Messages
  static const String loginSuccess = 'Đăng nhập thành công!';
  static const String registerSuccess = 'Đăng ký thành công! Chào mừng bạn!';
  static const String loginFailed = 'Đăng nhập thất bại.';
  static const String userNotFound = 'Không tìm thấy email!';
  static const String wrongPassword = 'Mật khẩu không đúng!';
  static const String invalidEmail = 'Email không hợp lệ!';
  static const String userDisabled = 'Tài khoản đã bị vô hiệu hóa!';
  static const String emailAlreadyExists = 'Email đã được đăng ký!';
  static const String weakPassword = 'Mật khẩu quá yếu!';
  static const String operationNotAllowed =
      'Dịch vụ đăng ký tạm thời bị vô hiệu hóa!';

  // Social Login
  static const String loginWithGoogle = 'Google';
  static const String loginWithFacebook = 'Facebook';
  static const String googleLoginMessage = 'Đăng nhập Google';
  static const String facebookLoginMessage = 'Đăng nhập Facebook';

  // Terms & Conditions
  static const String termsText = 'Bằng cách đăng ký, bạn đồng ý với ';
  static const String termsOfService = 'Điều khoản dịch vụ';
  static const String and = ' và ';
  static const String privacyPolicy = 'Chính sách bảo mật';
  static const String ofOurs = ' của chúng tôi.';

  // Home Screen
  static const String welcome = 'Chào mừng đến với Cinema Booking!';
  static const String developingMessage =
      'Giao diện chính đang được phát triển...';
  static const String logout = 'Đăng xuất';

  // General
  static const String featureInDevelopment = 'Tính năng đang phát triển';
  static const String networkError = 'Kết nối mạng chậm, vui lòng thử lại!';
  static const String unknownError = 'Có lỗi xảy ra';
  static const String registerPartialSuccess =
      'Đăng ký thành công! Một số thông tin có thể chưa được lưu.';
  // Common
  static const String loading = 'Đang tải...';
  static const String retry = 'Thử lại';
  static const String cancel = 'Hủy';
  static const String confirm = 'Xác nhận';
  static const String success = 'Thành công';
  static const String error = 'Lỗi';
}

class BookingData {
  // Thêm các thuộc tính cần thiết
  final String? movieTitle;
  final String? showTime;
  final String? theater;

  BookingData({this.movieTitle, this.showTime, this.theater});
  // App Info
  static const String appName = 'Cinema Booking';
  static const String appVersion = '1.0.0';

  // Auth Related
  static const String login = 'Đăng Nhập';
  static const String register = 'Đăng Ký';
  static const String email = 'Email';
  static const String password = 'Mật khẩu';
  static const String confirmPassword = 'Xác nhận mật khẩu';
  static const String forgotPassword = 'Quên mật khẩu?';
  static const String dontHaveAccount = 'Chưa có tài khoản?';
  static const String alreadyHaveAccount = 'Đã có tài khoản?';
  static const String signUp = 'Tạo tài khoản';
  static const String signIn = 'Đăng nhập';
  static const String logout = 'Đăng xuất';

  // Navigation
  static const String home = 'Trang chủ';
  static const String booking = 'Đặt vé';
  static const String profile = 'Tài khoản';
  static const String movies = 'Phim';

  // Movie Related
  static const String nowShowing = 'PHIM ĐANG CHIẾU';
  static const String comingSoon = 'PHIM SẮP CHIẾU';
  static const String watchNow = 'Xem ngay';
  static const String bookTicket = 'Đặt vé';
  static const String rating = 'Đánh giá';

  // Booking Related
  static const String selectSeats = 'Chọn ghế';
  static const String selectTime = 'Chọn suất chiếu';
  static const String selectCinema = 'Chọn rạp';
  static const String payment = 'Thanh toán';
  static const String confirmBooking = 'Xác nhận đặt vé';

  // Common
  static const String loading = 'Đang tải...';
  static const String error = 'Lỗi';
  static const String success = 'Thành công';
  static const String cancel = 'Hủy';
  static const String confirm = 'Xác nhận';
  static const String retry = 'Thử lại';
  static const String ok = 'OK';

  // Messages
  static const String loginSuccess = 'Đăng nhập thành công';
  static const String loginFailed = 'Đăng nhập thất bại';
  static const String registerSuccess = 'Đăng ký thành công';
  static const String registerFailed = 'Đăng ký thất bại';
  static const String logoutConfirm = 'Bạn có chắc chắn muốn đăng xuất?';
}
