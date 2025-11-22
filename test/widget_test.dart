import 'package:cinemaapp/widgets/booking/quick_booking_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuickBookingWidget Tests', () {
    testWidgets('renders dropdowns and button correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: QuickBookingWidget())),
      );

      // 4 dropdowns + button
      expect(find.text('Chọn Rạp'), findsOneWidget);
      expect(find.text('Chọn Phim'), findsOneWidget);
      expect(find.text('Chọn Ngày'), findsOneWidget);
      expect(find.text('Chọn Suất'), findsOneWidget);
      expect(find.text('ĐẶT NGAY'), findsOneWidget);
    });

    testWidgets('dropdown selection updates state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: QuickBookingWidget())),
      );

      // Tap vào dropdown chọn rạp
      await tester.tap(find.byKey(const Key('cinemaDropdown')));
      await tester.pumpAndSettle();

      // Chọn phần tử đầu tiên - "Cinestar Quốc Thanh (TP.HCM)"
      await tester.tap(find.text("Cinestar Quốc Thanh (TP.HCM)").last);
      await tester.pumpAndSettle();

      // Sau khi chọn, text hiển thị phải là tên rạp đầu tiên
      expect(find.text("Cinestar Quốc Thanh (TP.HCM)"), findsWidgets);
    });

    testWidgets('button only enabled when all dropdowns selected', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: QuickBookingWidget())),
      );

      final button = find.text('ĐẶT NGAY');
      ElevatedButton buttonWidget = tester.widget(button);
      expect(
        buttonWidget.onPressed,
        isNull,
        reason: 'Button phải disable ban đầu',
      );

      // Chọn rạp
      await tester.tap(find.byKey(const Key('cinemaDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Cinestar Quốc Thanh (TP.HCM)").last);
      await tester.pumpAndSettle();

      // Chọn phim
      await tester.tap(find.byKey(const Key('movieDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Mùa Đỏ (T13)").last);
      await tester.pumpAndSettle();

      // Chọn ngày
      await tester.tap(find.byKey(const Key('dateDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Thứ Sáu, 05/09").last);
      await tester.pumpAndSettle();

      // Chọn suất
      await tester.tap(find.byKey(const Key('slotDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("07:30 - 2D").last);
      await tester.pumpAndSettle();

      // Lúc này button phải enable
      buttonWidget = tester.widget(button);
      expect(buttonWidget.onPressed, isNotNull);
    });

    testWidgets('snackbar shows after booking', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: QuickBookingWidget())),
      );

      // Chọn rạp
      await tester.tap(find.byKey(const Key('cinemaDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Cinestar Quốc Thanh (TP.HCM)").last);
      await tester.pumpAndSettle();

      // Chọn phim
      await tester.tap(find.byKey(const Key('movieDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Mùa Dó (T13)").last);
      await tester.pumpAndSettle();

      // Chọn ngày
      await tester.tap(find.byKey(const Key('dateDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Thứ Sáu, 05/09").last);
      await tester.pumpAndSettle();

      // Chọn suất
      await tester.tap(find.byKey(const Key('slotDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text("07:30 - 2D").last);
      await tester.pumpAndSettle();

      // Nhấn button
      await tester.tap(find.text('ĐẶT NGAY'));
      await tester.pumpAndSettle();

      // Kiểm tra snackbar hiển thị
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Đặt vé:'), findsOneWidget);
    });
  });
}
