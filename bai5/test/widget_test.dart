import 'package:flutter_test/flutter_test.dart';

import 'package:bai5/apps/offline_dictionary_app.dart';

void main() {
  testWidgets('shows student id on startup', (WidgetTester tester) async {
    await tester.pumpWidget(const OfflineDictionaryApp());
    await tester.pump();

    expect(find.text('MSSV: 6451071054'), findsOneWidget);
  });
}
