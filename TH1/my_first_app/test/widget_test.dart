import 'package:flutter_test/flutter_test.dart';

import 'package:my_first_app/main.dart';

void main() {
  testWidgets('Profile card displays student details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Huỳnh Trí Thành'), findsOneWidget);
    expect(find.text('Sinh viên Công nghệ thông tin'), findsOneWidget);
    expect(find.text('MSSV: 0024416583'), findsOneWidget);
    expect(find.text('0024416583@student.dthu.edu.vn'), findsOneWidget);
  });
}
