// ==========================================
// FILE 1: models/promo_data.dart (UPDATED)
// ==========================================

class PromoData {
  static const List<String> promoImages = [
    "https://drive.google.com/uc?export=view&id=1oW7-kn4hT2ID6vS8zEjxQgpF3cv7A8Qy",
    "https://drive.google.com/uc?export=view&id=1Mo86wfmzeqEyIJ8X68PP7nfD5_vpN8_W",
    "https://drive.google.com/uc?export=view&id=1M5Cs9xCPwp9wIhRKdKWNO8_v1zJwImGr",
    "https://drive.google.com/uc?export=view&id=17OgqdoKzhboE5eofaTArDqVSOMYHruTs",
  ];

  // Dữ liệu chi tiết cho từng promo
  static final List<Map<String, dynamic>> promoDetails = [
    {
      "id": "gschool_45k",
      "title":
          "G*SCHOOL | ƯU ĐÃI CHỈ VÉ TỪ 45K DÀNH RIÊNG CHO HSSV/U22/GIÁO VIÊN",
      "image":
          "https://drive.google.com/uc?export=view&id=1oW7-kn4hT2ID6vS8zEjxQgpF3cv7A8Qy",
      "description":
          "Ưu đãi giá vé chỉ từ 45K dành cho Học sinh Sinh viên, U22 và Giáo viên cả tuần",
      "conditions": [
        "Giá vé ưu đãi: 45.000đ/ vé 2D áp dụng vào: Thứ 2 và các suất chiếu trước 10h00;",
        "Giá vé ưu đãi: 49.000đ/ vé 2D áp dụng tất cả các suất chiếu còn lại;",
        "Giá vé ưu đãi: 55.000đ/ vé 3D áp dụng tất cả các suất chiếu trước 10h00 và sau 22h00;",
        "Giá vé ưu đãi: 95.000đ/ CME (giường nằm) áp dụng vào thứ 2 và các suất chiếu trước 10h00 (Thứ 3, 4, 5) tại Cinestar Quốc Thanh, Cinestar Hai Bà Trưng, Cinestar Satra Quận 6;",
        "Giá vé ưu đãi: 99.000đ/ CME (giường nằm) áp dụng vào thứ 3, 4, 5 tại Cinestar Quốc Thanh, Cinestar Hai Bà Trưng, Cinestar Satra Quận 6;"
      ],
      "notes": [
        "Khách hàng là Học sinh/ Sinh viên đang mặc đồng phục trường học hoặc xuất trình thẻ Học sinh Sinh viên / hình ảnh thẻ Học sinh Sinh viên chính chủ có thể xác minh;",
        "Khách hàng từ 22 tuổi trở xuống (có năm sinh từ 2003 trở lên) có thể xuất trình Căn cước/ VNeID / hình ảnh Căn cước chính chủ hoặc giấy tờ tùy thân có thể xác minh như Bằng lái xe ...;",
        "Khách hàng là giáo viên/ giảng viên xuất trình chứng chỉ sư phạm, hoặc thẻ giáo viên / hình ảnh thẻ giáo viên/giảng viên chính chủ có thể xác minh;",
        "Mỗi thẻ HSSV/U22/GV khách hàng chỉ mua được 01 vé trên 01 suất chiếu;",
        "Học sinh Sinh viên/ U22 có thể đặt xe với giá ưu đãi tại app Cinestar hoặc web cinestar.com.vn;",
        "Học sinh Sinh viên/ U22 có thể áp dụng giá vé ưu đãi đối với các suất chiếu sớm/ suất chiếu đặc biệt;"
      ],
      "validUntil": "31/12/2025",
      "terms": "Chương trình có thể thay đổi mà không cần báo trước"
    },
    {
      "id": "vip_discount",
      "title": "ƯU ĐÃI THÀNH VIÊN VIP",
      "image":
          "https://drive.google.com/uc?export=view&id=1Mo86wfmzeqEyIJ8X68PP7nfD5_vpN8_W",
      "description": "Giảm giá đặc biệt cho thành viên VIP",
      "conditions": [
        "Giảm 20% tất cả suất chiếu",
        "Tích điểm x2 cho mỗi giao dịch",
        "Ưu tiên đặt vé trước 24h",
      ],
      "notes": [
        "Chỉ áp dụng cho thành viên VIP",
        "Không áp dụng đồng thời với ưu đãi khác",
      ],
      "validUntil": "31/12/2025",
      "terms": "Điều khoản có thể thay đổi"
    },
    {
      "id": "weekend_special",
      "title": "ƯU ĐÃI CUỐI TUẦN",
      "image":
          "https://drive.google.com/uc?export=view&id=1M5Cs9xCPwp9wIhRKdKWNO8_v1zJwImGr",
      "description": "Giá vé ưu đãi cho suất chiếu cuối tuần",
      "conditions": [
        "Áp dụng thứ 7 và Chủ nhật",
        "Giảm 15% tất cả suất chiếu",
        "Combo bắp nước giảm 30%",
      ],
      "notes": [
        "Áp dụng cho tất cả khách hàng",
        "Không giới hạn số lượng vé",
      ],
      "validUntil": "31/12/2025",
      "terms": "Xem thêm tại website"
    },
    {
      "id": "family_package",
      "title": "GÓI GIA ĐÌNH",
      "image":
          "https://drive.google.com/uc?export=view&id=17OgqdoKzhboE5eofaTArDqVSOMYHruTs",
      "description": "Ưu đãi đặc biệt cho gia đình từ 4 người",
      "conditions": [
        "Mua từ 4 vé trở lên",
        "Giảm 25% tổng hóa đơn",
        "Tặng kèm 2 combo bắp nước",
      ],
      "notes": [
        "Áp dụng tất cả các ngày trong tuần",
        "Phải đặt vé cùng một lúc",
      ],
      "validUntil": "31/12/2025",
      "terms": "Điều khoản áp dụng"
    },
  ];

  // Lấy chi tiết promo theo index
  static Map<String, dynamic> getPromoByIndex(int index) {
    if (index >= 0 && index < promoDetails.length) {
      return promoDetails[index];
    }
    return promoDetails[0]; // Fallback
  }
}
