import 'package:flutter_test/flutter_test.dart';

import 'package:bai9/apps/bai9_app.dart';

void main() {
  testWidgets('Shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const Bai9App());
    await tester.pump();

    expect(find.text('Màn hình đăng nhập'), findsOneWidget);
    expect(find.text('MSSV: 6451071054'), findsOneWidget);
  });
}
