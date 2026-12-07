// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:firewatch/main.dart';

void main() {
  testWidgets('FireWatch starts on the access selection screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FireWatchApp());

    expect(find.text('Pilih akses Anda'), findsOneWidget);
    expect(find.text('Warga'), findsOneWidget);
    expect(find.text('Pemadam Kebakaran'), findsOneWidget);
    expect(find.text('Pemerintah Daerah'), findsOneWidget);
  });
}
